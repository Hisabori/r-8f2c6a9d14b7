#import "OCORTSession.h"
#include <onnxruntime/onnxruntime_cxx_api.h>
#include <cstring>
#include <cmath>
#include <memory>
#include <mutex>
#include <stdexcept>
#include <vector>

namespace {
constexpr size_t maxElements = 4 * 1024 * 1024;
struct Runtime {
  Ort::Env env{ORT_LOGGING_LEVEL_ERROR, "OnCare"};
  Ort::SessionOptions options;
  std::unique_ptr<Ort::Session> session;
  std::mutex mutex;
  Runtime(const char *path, int threads) {
    options.SetIntraOpNumThreads(threads);
    session = std::make_unique<Ort::Session>(env, path, options);
  }
};
void fail(NSError **error) {
  if (error) *error = [NSError errorWithDomain:@"OnCareORT" code:1
    userInfo:@{NSLocalizedDescriptionKey:@"ONNX 모델 또는 입력 형식을 확인하세요."}];
}
}

@implementation OCORTSession {
  std::unique_ptr<Runtime> runtime;
}
- (instancetype)initWithModelPath:(NSString *)path threads:(NSInteger)threads error:(NSError **)error {
  self = [super init];
  if (self) {
    try {
      if (threads != 1 || path.length == 0) throw std::invalid_argument("options");
      if (strcmp(OrtGetApiBase()->GetVersionString(), "1.20.0") != 0) throw std::invalid_argument("version");
      runtime = std::make_unique<Runtime>(path.fileSystemRepresentation, 1);
    } catch (...) { fail(error); return nil; }
  }
  return self;
}
- (NSString *)runtimeVersion { return [NSString stringWithUTF8String:OrtGetApiBase()->GetVersionString()]; }
- (NSData *)runFloatTensor:(NSData *)data shape:(NSArray<NSNumber *> *)shape
                 inputName:(NSString *)inputName outputName:(NSString *)outputName error:(NSError **)error {
  try {
    if (!runtime || shape.count == 0 || shape.count > 8 || inputName.length == 0 || inputName.length > 128 || outputName.length == 0 || outputName.length > 128)
      throw std::invalid_argument("input");
    std::vector<int64_t> dimensions;
    size_t count = 1;
    for (NSNumber *value in shape) {
      if (![value isKindOfClass:[NSNumber class]]) throw std::invalid_argument("shape");
      const double raw = value.doubleValue;
      if (!std::isfinite(raw) || raw <= 0 || raw > maxElements) throw std::invalid_argument("shape");
      const int64_t dimension = value.longLongValue;
      if (CFGetTypeID((__bridge CFTypeRef)value) == CFBooleanGetTypeID() || dimension <= 0 || raw != (double)dimension || (uint64_t)dimension > maxElements / count)
        throw std::invalid_argument("shape");
      count *= (size_t)dimension;
      dimensions.push_back(dimension);
    }
    if (data.length != count * sizeof(float)) throw std::invalid_argument("size");
    std::vector<float> values(count);
    memcpy(values.data(), data.bytes, data.length);
    auto memory = Ort::MemoryInfo::CreateCpu(OrtArenaAllocator, OrtMemTypeDefault);
    auto tensor = Ort::Value::CreateTensor<float>(memory, values.data(), values.size(), dimensions.data(), dimensions.size());
    const char *input = inputName.UTF8String, *output = outputName.UTF8String;
    std::lock_guard<std::mutex> lock(runtime->mutex);
    auto result = runtime->session->Run(Ort::RunOptions{nullptr}, &input, &tensor, 1, &output, 1);
    if (result.size() != 1 || !result[0].IsTensor()) throw std::invalid_argument("output");
    auto type = result[0].GetTensorTypeAndShapeInfo();
    size_t size = type.GetElementCount();
    if (type.GetElementType() != ONNX_TENSOR_ELEMENT_DATA_TYPE_FLOAT || size > maxElements)
      throw std::invalid_argument("output");
    return [NSData dataWithBytes:result[0].GetTensorData<float>() length:size*sizeof(float)];
  } catch (...) { fail(error); return nil; }
}
@end
