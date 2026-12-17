//
//  LabLogCenter.h
//  iOSInterviewLab
//
//  Demo 日志中心：统一输出到 Xcode 控制台，并分发给日志详情页。
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@class LabLogCenter;

@protocol LabLogCenterObserver <NSObject>

/// 在产生日志的线程回调，观察者需要自行切回主线程更新 UI。
- (void)logCenter:(LabLogCenter *)logCenter
    didReceiveMessage:(NSString *)message
           sourceFile:(NSString *)sourceFile;

@end

@interface LabLogCenter : NSObject

+ (instancetype)sharedCenter NS_SWIFT_NAME(shared());

- (void)addObserver:(id<LabLogCenterObserver>)observer;
- (void)removeObserver:(id<LabLogCenterObserver>)observer;

/// 输出到控制台并通知观察者。Demo 代码应使用 LabLog 宏，而不是直接调用这个方法。
- (void)logWithSourceFile:(const char *)sourceFile
                   format:(NSString *)format, ... NS_FORMAT_FUNCTION(2, 3);

/// 供 Swift 或已经格式化好的日志使用。
- (void)logMessage:(NSString *)message sourceFile:(NSString *)sourceFile;

@end

/// Demo 统一日志入口：Xcode 控制台和日志详情页都能看到。
#define LabLog(fmt, ...) \
    [[LabLogCenter sharedCenter] logWithSourceFile:__FILE__ format:fmt, ##__VA_ARGS__]

NS_ASSUME_NONNULL_END
