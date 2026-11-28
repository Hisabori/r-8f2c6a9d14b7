Pod::Spec.new do |s|
  s.name = 'OnCareORT'
  s.version = '1.20.0'
  s.summary = 'Bounded native float-tensor bridge to official ONNX Runtime 1.20.0'
  s.homepage = 'https://github.com/Hisabori/r-8f2c6a9d14b7'
  s.author = 'OnCare'
  s.license = { :type => 'MIT', :file => 'LICENSE' }
  s.source = { :git => 'https://github.com/Hisabori/r-8f2c6a9d14b7.git' }
  s.platform = :ios, '16.0'
  s.source_files = 'Sources/*.{h,mm}'
  s.public_header_files = 'Sources/OCORTSession.h'
  s.vendored_frameworks = 'onnxruntime.xcframework'
  s.static_framework = true
  s.requires_arc = true
  s.resource_bundles = { 'OnCareORTLicenses' => ['LICENSE', 'ThirdPartyNotices.txt'] }
  s.libraries = 'c++'
  s.frameworks = 'Foundation', 'Accelerate'
  s.weak_frameworks = 'CoreML'
  s.pod_target_xcconfig = { 'CLANG_CXX_LANGUAGE_STANDARD' => 'c++17' }
end
