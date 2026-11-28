#import <Foundation/Foundation.h>
NS_ASSUME_NONNULL_BEGIN
/// Narrow, bounded adapter; no files are written and no network operations exist.
@interface OCORTSession : NSObject
@property(nonatomic, readonly) NSString *runtimeVersion;
- (nullable instancetype)initWithModelPath:(NSString *)path
                                 threads:(NSInteger)threads
                                   error:(NSError * _Nullable * _Nullable)error;
- (nullable NSData *)runFloatTensor:(NSData *)data
                             shape:(NSArray<NSNumber *> *)shape
                         inputName:(NSString *)inputName
                        outputName:(NSString *)outputName
                             error:(NSError * _Nullable * _Nullable)error;
- (instancetype)init NS_UNAVAILABLE;
@end
NS_ASSUME_NONNULL_END
