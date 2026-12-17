//
//  LabDemo.h
//  iOSInterviewLab
//
//  所有实验类统一实现的协议，由首页负责展示和执行。
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@protocol LabDemo <NSObject>

/// 首页单元格标题。
+ (NSString *)demoTitle NS_SWIFT_NAME(demoTitle());

/// 首页单元格副标题，用一句话说明这个 Demo 要验证什么。
+ (NSString *)demoSummary NS_SWIFT_NAME(demoSummary());

/// 执行实验。实现中请使用 LabLog 输出，日志会同时进入控制台和日志详情页。
+ (void)runDemo NS_SWIFT_NAME(runDemo());

@end

NS_ASSUME_NONNULL_END
