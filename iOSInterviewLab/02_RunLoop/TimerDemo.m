//
//  TimerDemo.m
//  iOSInterviewLab
//
//  NSTimer 不是“独立线程定时器”，它依赖 RunLoop：
//  1. Timer 必须被加入某个 RunLoop 的某个 Mode；
//  2. 只有 RunLoop 运行在该 Mode 时，Timer 才会触发；
//  3. 主线程拖动 UIScrollView / UITableView 时，RunLoop 会切换到
//     UITrackingRunLoopMode，默认只加入 NSDefaultRunLoopMode 的 Timer 会暂停；
//  4. 把 Timer 加入 NSRunLoopCommonModes，可以同时在 Default 和 Tracking 等
//     common 模式中触发。
//
//  其他注意点：
//  - scheduledTimerWithTimeInterval: 会自动把 Timer 加入当前 RunLoop 的
//    default mode，所以主线程创建时通常能直接运行；
//  - timerWithTimeInterval: 只创建 Timer，必须自己 addTimer:forMode:；
//  - Timer 会强持有 target，重复 Timer 不 invalidate 容易造成循环引用；
//  - block 版本 Timer 会强持有 block，block 里直接用 self 也可能形成环；
//  - 子线程使用 Timer 时，子线程必须自己运行 RunLoop，否则 Timer 不会触发；
//  - timer.tolerance 可以给系统合并定时器的空间，降低功耗，但会牺牲精度。
//
//  本 Demo 为了在控制台中稳定观察模式差异，手动让主线程 RunLoop 在
//  UITrackingRunLoopMode 中运行 0.8 秒，模拟用户拖动滚动视图时的场景。
//

#import "TimerDemo.h"
#import "../00_Support/LabLogCenter.h"
#import <UIKit/UIKit.h>

@implementation TimerDemo

+ (NSString *)demoTitle {
    return @"Timer 与 RunLoop Mode";
}

+ (NSString *)demoSummary {
    return @"Default / Tracking 模式差异，以及滑动时 Timer 为什么不触发";
}

+ (void)runDemo {
    LabLog(@"\n================ TimerDemo 开始 ================");

    if (![NSThread isMainThread]) {
        LabLog(@"    Timer Demo 必须在主线程执行");
        return;
    }

    [self demoDefaultModeTimer];
    [self demoCommonModesTimer];

    LabLog(@"\n[3] 结论");
    LabLog(@"    只在 Default 模式的 Timer，在当前 RunLoop 切到 Tracking 时不会触发；");
    LabLog(@"    加入 Common Modes 后，Tracking 模式也能触发。");
    LabLog(@"    所以滑动表格/列表时如果 Timer 停了，先检查它加入的是哪个 Mode。");
    LabLog(@"================ TimerDemo 结束 ================\n");
}

#pragma mark - 1. Default Mode

+ (void)demoDefaultModeTimer {
    LabLog(@"\n[1] Timer 只加入 NSDefaultRunLoopMode");

    __block NSInteger fireCount = 0;

    NSTimer *timer = [NSTimer timerWithTimeInterval:0.15
                                            repeats:YES
                                              block:^(NSTimer * _Nonnull timer) {
        fireCount += 1;
        LabLog(@"    [Default timer] 第 %ld 次触发", (long)fireCount);
    }];

    // 只加入 Default Mode。RunLoop 运行 Tracking 模式时，这个 Timer 不在
    // Tracking Mode 的定时器列表里，所以不会被处理。
    [[NSRunLoop currentRunLoop] addTimer:timer forMode:NSDefaultRunLoopMode];

    LabLog(@"    已加入 Default Mode，下面手动运行 Tracking Mode 0.8 秒");
    [self runTrackingModeForDuration:0.8];

    LabLog(@"    Tracking 模式运行结束，Default timer 触发次数 = %ld", (long)fireCount);
    LabLog(@"    如果触发次数是 0，说明 Timer 的 Mode 与 RunLoop 当前 Mode 不匹配");

    // 重复 Timer 必须 invalidate，否则会一直被 RunLoop 持有。
    [timer invalidate];
    timer = nil;
}

#pragma mark - 2. Common Modes

+ (void)demoCommonModesTimer {
    LabLog(@"\n[2] Timer 加入 NSRunLoopCommonModes");

    __block NSInteger fireCount = 0;

    NSTimer *timer = [NSTimer timerWithTimeInterval:0.15
                                            repeats:YES
                                              block:^(NSTimer * _Nonnull timer) {
        fireCount += 1;
        LabLog(@"    [Common timer] 第 %ld 次触发", (long)fireCount);
    }];

    // NSRunLoopCommonModes 不是某一个具体 Mode，而是一组 common modes 的集合。
    // 加入这里的 Timer 会在所有 common 模式中生效。
    // iOS 上 UITrackingRunLoopMode 通常属于 common modes，所以拖动时也能触发。
    [[NSRunLoop currentRunLoop] addTimer:timer forMode:NSRunLoopCommonModes];

    LabLog(@"    已加入 Common Modes，下面手动运行 Tracking Mode 0.8 秒");
    [self runTrackingModeForDuration:0.8];

    LabLog(@"    Tracking 模式运行结束，Common timer 触发次数 = %ld", (long)fireCount);
    LabLog(@"    这次应该能看到触发日志，说明 Common Modes 同时覆盖了 Tracking Mode");

    [timer invalidate];
    timer = nil;
}

#pragma mark - Helper

/// 在当前线程的 RunLoop 上手动以 UITrackingRunLoopMode 运行一段时间。
///
/// 为什么不能直接调用 [runLoop runMode:UITrackingRunLoopMode beforeDate:] 一次？
/// 因为如果这个 Mode 下暂时没有 Source/Timer，runMode 可能立刻返回。
/// 为了让 RunLoop 真正在该 Mode 下等待，我们加入一个 NSPort 作为 Source。
///
/// 这相当于模拟用户拖动 UIScrollView 时，主线程 RunLoop 正在 Tracking Mode。
+ (void)runTrackingModeForDuration:(NSTimeInterval)duration {
    NSRunLoop *runLoop = [NSRunLoop currentRunLoop];

    // 正常情况下，UIKit 会把 UITrackingRunLoopMode 注册为 common mode。
    // 命令行环境或某些初始化时机下，这个注册可能还没发生；
    // 这里显式注册一次，确保下面的 Common Modes Timer 对比是稳定的。
    // 该操作是幂等的：Tracking 已经是 common mode 时不会重复添加。
    CFRunLoopAddCommonMode(CFRunLoopGetCurrent(),
                           (__bridge CFStringRef)UITrackingRunLoopMode);

    NSPort *trackingPort = [NSPort port];
    [runLoop addPort:trackingPort forMode:UITrackingRunLoopMode];

    NSDate *endDate = [NSDate dateWithTimeIntervalSinceNow:duration];

    while (endDate.timeIntervalSinceNow > 0) {
        @autoreleasepool {
            [runLoop runMode:UITrackingRunLoopMode beforeDate:endDate];
        }
    }

    [runLoop removePort:trackingPort forMode:UITrackingRunLoopMode];
}

@end
