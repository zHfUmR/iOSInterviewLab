//
//  ViewControllerLifecycle.m
//  iOSInterviewLab
//
//  UIViewController 的典型生命周期顺序：
//  1. init / initWithNibName:bundle:：初始化控制器对象；
//  2. loadView：创建或加载根 view，此时 view 可能还没有创建完成；
//  3. viewDidLoad：view 已加载完成，适合做一次性初始化；
//     viewDidLoad 可能被调用多次（例如 view 被释放后再次加载），不要在这里做依赖每次展示的工作；
//  4. viewWillAppear:：view 即将加入视图层级，适合准备即将展示的数据；
//  5. viewWillLayoutSubviews：view 即将布局子视图；
//  6. viewDidLayoutSubviews：view 已经完成布局；
//  7. viewDidAppear:：view 已经显示在屏幕上，适合启动动画或埋点；
//  8. viewWillDisappear:：view 即将从屏幕移除；
//  9. viewDidDisappear:：view 已经从屏幕移除；
// 10. dealloc：控制器销毁。
//
//  常见面试题：
//  - viewDidLoad 和 viewWillAppear 的区别：
//    viewDidLoad 关注“view 加载完成”，viewWillAppear 关注“即将显示”；
//  - 为什么 viewDidLayoutSubviews 可能调用多次：
//    因为约束变化、旋转、键盘、子视图增删都可能触发重新布局；
//  - 为什么不要在 viewDidLoad 里写死 view 的最终 frame：
//    此时 Auto Layout 还没有完成布局，应该使用约束；
//  - present / push 的时机：
//    不要在 viewWillAppear 中重复 present/push，容易导致多次触发或动画冲突；
//  - 页面释放：
//    push 后返回、dismiss 后，如果没有循环引用或被强持有，控制器会 dealloc。
//
//  本 Demo 会真实 present 一个探针控制器，2.5 秒后自动 dismiss，
//  并把生命周期回调输出到 Xcode 控制台。
//

#import "ViewControllerLifecycle.h"
#import <UIKit/UIKit.h>

#pragma mark - Lifecycle Probe View Controller

@interface LifecycleProbeViewController : UIViewController
@end

@implementation LifecycleProbeViewController

- (void)loadView {
    NSLog(@"[Lifecycle] 1. loadView：即将创建或加载 view");
    [super loadView];
}

- (void)viewDidLoad {
    [super viewDidLoad];

    NSLog(@"[Lifecycle] 2. viewDidLoad：view 已加载完成");

    self.view.backgroundColor = [UIColor systemBackgroundColor];

    UILabel *label = [[UILabel alloc] init];
    label.text = @"生命周期探针\n2.5 秒后自动关闭";
    label.numberOfLines = 0;
    label.textAlignment = NSTextAlignmentCenter;
    label.font = [UIFont preferredFontForTextStyle:UIFontTextStyleTitle2];
    label.textColor = [UIColor labelColor];
    label.translatesAutoresizingMaskIntoConstraints = NO;

    [self.view addSubview:label];

    [NSLayoutConstraint activateConstraints:@[
        [label.centerXAnchor constraintEqualToAnchor:self.view.centerXAnchor],
        [label.centerYAnchor constraintEqualToAnchor:self.view.centerYAnchor],
        [label.leadingAnchor constraintGreaterThanOrEqualToAnchor:self.view.leadingAnchor
                                                        constant:20.0],
        [label.trailingAnchor constraintLessThanOrEqualToAnchor:self.view.trailingAnchor
                                                      constant:-20.0],
    ]];

    NSLog(@"[Lifecycle]    viewDidLoad 中已添加子视图");
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    NSLog(@"[Lifecycle] 3. viewWillAppear:：view 即将显示");
}

- (void)viewWillLayoutSubviews {
    [super viewWillLayoutSubviews];
    NSLog(@"[Lifecycle] 4. viewWillLayoutSubviews：即将布局");
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    NSLog(@"[Lifecycle] 5. viewDidLayoutSubviews：布局完成");
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    NSLog(@"[Lifecycle] 6. viewDidAppear:：view 已经显示");
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    NSLog(@"[Lifecycle] 7. viewWillDisappear:：view 即将消失");
}

- (void)viewDidDisappear:(BOOL)animated {
    [super viewDidDisappear:animated];
    NSLog(@"[Lifecycle] 8. viewDidDisappear:：view 已经消失");
}

- (void)dealloc {
    NSLog(@"[Lifecycle] 9. dealloc：控制器已销毁");
}

@end

#pragma mark - Demo

@implementation ViewControllerLifecycle

+ (NSString *)demoTitle {
    return @"UIViewController 生命周期";
}

+ (NSString *)demoSummary {
    return @"loadView / viewDidLoad / viewWillAppear / 布局 / viewDidDisappear / dealloc";
}

+ (BOOL)demoPresentsOwnUI {
    // 这个 Demo 会自己 present/dismiss 探针控制器。
    // 首页看到这个标记后，不再弹出“Demo 已执行”的 UIAlertController，
    // 避免两个 present 操作同时发生。
    return YES;
}

+ (void)runDemo {
    NSLog(@"\n================ ViewControllerLifecycle 开始 ================");

    if (![NSThread isMainThread]) {
        NSLog(@"    生命周期 Demo 必须在主线程执行");
        return;
    }

    UIViewController *presenter = [self topViewController];
    if (presenter == nil) {
        NSLog(@"    找不到可用于 present 的控制器");
        return;
    }

    LifecycleProbeViewController *probe = [[LifecycleProbeViewController alloc] init];
    probe.title = @"生命周期探针";

    UINavigationController *navigationController =
        [[UINavigationController alloc] initWithRootViewController:probe];
    navigationController.modalPresentationStyle = UIModalPresentationPageSheet;

    // 用 weak 持有导航控制器，避免 dispatch_after 的 block 不必要地延长它的生命周期。
    // 实际持有关系：presenter -> navigationController -> probe。
    __weak UINavigationController *weakNavigationController = navigationController;

    NSLog(@"[Lifecycle] 即将 present 探针控制器");
    [presenter presentViewController:navigationController
                             animated:YES
                           completion:^{
        NSLog(@"[Lifecycle] present 动画完成");
    }];

    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2.5 * NSEC_PER_SEC)),
                   dispatch_get_main_queue(), ^{
        UINavigationController *strongNavigationController = weakNavigationController;
        if (strongNavigationController == nil) {
            NSLog(@"[Lifecycle] 导航控制器已经不存在，跳过自动 dismiss");
            return;
        }

        NSLog(@"[Lifecycle] 2.5 秒后自动 dismiss 探针控制器");
        [strongNavigationController dismissViewControllerAnimated:YES
                                                      completion:^{
            NSLog(@"[Lifecycle] dismiss 动画完成");
            NSLog(@"================ ViewControllerLifecycle 结束 ================\n");
        }];
    });
}

#pragma mark - Helper

/// 从当前前台 UIWindowScene 的 keyWindow 开始，找到最上层正在展示的控制器。
+ (nullable UIViewController *)topViewController {
    for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) {
        if (scene.activationState != UISceneActivationStateForegroundActive) {
            continue;
        }

        if (![scene isKindOfClass:[UIWindowScene class]]) {
            continue;
        }

        UIWindowScene *windowScene = (UIWindowScene *)scene;

        for (UIWindow *window in windowScene.windows) {
            if (!window.isKeyWindow) {
                continue;
            }

            UIViewController *controller = window.rootViewController;
            while (controller.presentedViewController != nil) {
                controller = controller.presentedViewController;
            }

            return controller;
        }
    }

    return nil;
}

@end
