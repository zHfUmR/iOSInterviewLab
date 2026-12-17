//
//  LabTabBarController.m
//  iOSInterviewLab
//
//  四个 Tab：
//  1. 基础：现有内存管理、Runtime、RunLoop、多线程实验；
//  2. 进阶：底层机制、性能稳定性、网络与架构的题库索引；
//  3. UI：生命周期、视图渲染、事件、布局和主线程；
//  4. Swift：Swift 语言、并发、SwiftUI 和 Objective-C 混编。
//

#import "LabTabBarController.h"

#import "ViewController.h"
#import "06_Advanced/AdvancedHomeViewController.h"
#import "05_UIAndLifecycle/UIHomeViewController.h"
#import "07_Swift/SwiftHomeViewController.h"

@implementation LabTabBarController

- (void)viewDidLoad {
    [super viewDidLoad];

    self.view.backgroundColor = [UIColor systemGroupedBackgroundColor];
    self.tabBar.tintColor = [UIColor systemBlueColor];

    UINavigationController *basic =
        [self navigationControllerWithRoot:[[ViewController alloc] init]
                                     title:@"基础"
                                 imageName:@"book.closed.fill"];
    UINavigationController *advanced =
        [self navigationControllerWithRoot:[[AdvancedHomeViewController alloc] init]
                                     title:@"进阶"
                                 imageName:@"bolt.fill"];
    UINavigationController *ui =
        [self navigationControllerWithRoot:[[UIHomeViewController alloc] init]
                                     title:@"UI"
                                 imageName:@"rectangle.3.group"];
    UINavigationController *swift =
        [self navigationControllerWithRoot:[[SwiftHomeViewController alloc] init]
                                     title:@"Swift"
                                 imageName:@"swift"];

    self.viewControllers = @[basic, advanced, ui, swift];
    self.selectedIndex = 0;
}

- (UINavigationController *)navigationControllerWithRoot:(UIViewController *)rootViewController
                                                   title:(NSString *)title
                                               imageName:(NSString *)imageName {
    UINavigationController *navigationController =
        [[UINavigationController alloc] initWithRootViewController:rootViewController];
    navigationController.tabBarItem = [self tabBarItemWithTitle:title imageName:imageName];
    [navigationController setNavigationBarHidden:YES animated:NO];
    return navigationController;
}

- (UITabBarItem *)tabBarItemWithTitle:(NSString *)title
                            imageName:(NSString *)imageName {
    UIImage *image = [UIImage systemImageNamed:imageName];
    return [[UITabBarItem alloc] initWithTitle:title image:image selectedImage:image];
}

@end
