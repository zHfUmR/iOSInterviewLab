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
+ (NSString *)demoTitle;

/// 首页单元格副标题，用一句话说明这个 Demo 要验证什么。
+ (NSString *)demoSummary;

/// 执行实验，结果优先输出到 Xcode 控制台。
+ (void)runDemo;

@optional

/// 如果 Demo 自己负责展示界面，首页不再弹出“Demo 已执行”的完成提示。
/// 例如 UIViewController 生命周期 Demo 会自己 present 一个子控制器。
+ (BOOL)demoPresentsOwnUI;

@end

NS_ASSUME_NONNULL_END
