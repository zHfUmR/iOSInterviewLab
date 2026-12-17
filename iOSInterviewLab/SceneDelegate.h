//
//  SceneDelegate.h
//  iOSInterviewLab
//
//  Created by zhaihongfei on 2026/12/17.
//

#import <UIKit/UIKit.h>

@interface SceneDelegate : UIResponder <UIWindowSceneDelegate>
/***
 main.m
   └─ UIApplicationMain 指定 AppDelegate
         └─ AppDelegate 返回 UISceneConfiguration
               └─ Info.plist 指定 SceneDelegate + Main.storyboard
                     └─ SceneDelegate 的 window 自动挂载 Main.storyboard 的 initialViewController
                           └─ ViewController
 ***/
@property (strong, nonatomic) UIWindow * window;

@end

