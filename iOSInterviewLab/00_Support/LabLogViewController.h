//
//  LabLogViewController.h
//  iOSInterviewLab
//
//  点击 Demo 单元格后进入的日志详情页：自动执行 Demo，并实时展示日志。
//

#import <UIKit/UIKit.h>

@class LabDemoItem;

NS_ASSUME_NONNULL_BEGIN

@interface LabLogViewController : UIViewController

- (instancetype)initWithItem:(LabDemoItem *)item NS_DESIGNATED_INITIALIZER;

- (instancetype)init NS_UNAVAILABLE;
- (instancetype)initWithNibName:(nullable NSString *)nibNameOrNil
                         bundle:(nullable NSBundle *)nibBundleOrNil NS_UNAVAILABLE;
- (instancetype)initWithCoder:(NSCoder *)coder NS_UNAVAILABLE;

@end

NS_ASSUME_NONNULL_END
