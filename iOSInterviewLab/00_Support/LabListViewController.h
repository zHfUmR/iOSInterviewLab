//
//  LabListViewController.h
//  iOSInterviewLab
//
//  四个 Tab 的公共列表页：负责标题、分组表格，点击后进入 Demo 日志详情页。
//  子类只需要提供 pageTitle / pageSubtitle / makeSections。
//

#import <UIKit/UIKit.h>
#import "LabSection.h"

NS_ASSUME_NONNULL_BEGIN

@interface LabListViewController : UIViewController

/// 页面大标题，例如“iOS 底层原理实验室”“进阶”“UI”“Swift”。
- (NSString *)pageTitle;

/// 页面副标题，用一句话说明当前 Tab 的范围。
- (NSString *)pageSubtitle;

/// 子类返回自己的模块分组。
- (NSArray<LabSection *> *)makeSections;

@end

NS_ASSUME_NONNULL_END
