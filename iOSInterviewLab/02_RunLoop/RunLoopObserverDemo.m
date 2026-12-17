//
//  RunLoopObserverDemo.m
//  iOSInterviewLab
//
//  RunLoop 是什么：
//  - RunLoop 是一个“事件处理循环”，不断循环等待事件、处理事件、休眠、再被唤醒。
//  - 它让线程在没有任务时休眠，在有 Source / Timer / 主队列任务时被唤醒，
//    从而避免线程空转占 CPU，也避免线程处理完任务就退出。
//  - 主线程的 RunLoop 由 UIApplicationMain 创建并启动，所以主线程不会退出。
//  - 子线程的 RunLoop 默认不会自动运行，需要自己获取 currentRunLoop 并调用
//    run / runMode:beforeDate: 才会进入事件循环。
//
//  RunLoop 的组成：
//  - Source0：需要手动 wakeup，例如触摸事件、Selector 投递、房间消息等；
//  - Source1：基于 mach port 等系统事件，可以唤醒 RunLoop；
//  - Timer：定时器触发源；
//  - Observer：观察 RunLoop 状态变化，不参与事件处理。
//
//  Mode：
//  - 一个 RunLoop 可以切换多个 Mode，每次只运行一个 Mode；
//  - 常见的是 NSDefaultRunLoopMode 和 UITrackingRunLoopMode；
//  - NSRunLoopCommonModes 是一个“模式集合”，加入它的 Source/Timer 可以在所有
//    被标记为 common 的模式中运行；
//  - RunLoop 只在指定的 Mode 中处理该 Mode 下的 Source / Timer / Observer。
//
//  本 Demo 观察主线程 RunLoop 的状态回调，1.2 秒后自动移除 Observer，
//  避免滚动或点击时一直刷日志。
//

#import "RunLoopObserverDemo.h"
#import "../00_Support/LabLogCenter.h"
#import <CoreFoundation/CoreFoundation.h>

/// 把 CFRunLoopActivity 转成可读字符串。
static NSString *RunLoopActivityName(CFRunLoopActivity activity) {
    switch (activity) {
        case kCFRunLoopEntry:
            return @"Entry（进入 RunLoop）";
        case kCFRunLoopBeforeTimers:
            return @"BeforeTimers（即将处理 Timer）";
        case kCFRunLoopBeforeSources:
            return @"BeforeSources（即将处理 Source）";
        case kCFRunLoopBeforeWaiting:
            return @"BeforeWaiting（即将进入休眠）";
        case kCFRunLoopAfterWaiting:
            return @"AfterWaiting（被唤醒，刚离开休眠）";
        case kCFRunLoopExit:
            return @"Exit（退出 RunLoop）";
        default:
            return @"Unknown";
    }
}


@implementation RunLoopObserverDemo

+ (NSString *)demoTitle {
    return @"RunLoopObserver";
}

+ (NSString *)demoSummary {
    return @"BeforeSources / BeforeWaiting / Exit 等状态与主线程休眠唤醒";
}

+ (void)runDemo {
    LabLog(@"\n================ RunLoopObserverDemo 开始 ================");

    if (![NSThread isMainThread]) {
        LabLog(@"    Observer Demo 必须在主线程执行");
        return;
    }

    CFRunLoopRef mainRunLoop = CFRunLoopGetMain();

    // 这里只观察几个关键状态：
    // - Entry / Exit：RunLoop 开始和退出；
    // - BeforeTimers：即将处理 Timer；
    // - BeforeSources：即将处理 Source；
    // - BeforeWaiting：处理完一轮事件，准备休眠；
    // - AfterWaiting：被新事件唤醒。
    //
    // 主线程的 RunLoop 一般不会 Exit，所以 Exit 日志基本不会出现。
    CFOptionFlags activities =
        kCFRunLoopEntry |
        kCFRunLoopBeforeTimers |
        kCFRunLoopBeforeSources |
        kCFRunLoopBeforeWaiting |
        kCFRunLoopAfterWaiting |
        kCFRunLoopExit;

    // CFRunLoopObserverRef 是 CoreFoundation 对象，ARC 不会自动管理它。
    // 这里用 __block 保存引用，后续在 dispatch_after 中移除并 CFRelease。
    __block CFRunLoopObserverRef observer = NULL;

    observer = CFRunLoopObserverCreateWithHandler(
        kCFAllocatorDefault,
        activities,
        YES,
        0,
        ^(CFRunLoopObserverRef observer, CFRunLoopActivity activity) {
            // Observer 回调在它被加入的 RunLoop 所在线程执行。
            // 这里是主线程 RunLoop，所以回调也发生在主线程。
            LabLog(@"[RunLoopObserver] %@", RunLoopActivityName(activity));
        }
    );

    if (observer == NULL) {
        LabLog(@"    CFRunLoopObserverCreateWithHandler 创建失败");
        return;
    }

    CFRunLoopAddObserver(mainRunLoop, observer, kCFRunLoopCommonModes);
    LabLog(@"\n[1] 已把 Observer 加入主线程 RunLoop 的 Common Modes");
    LabLog(@"    接下来 1.2 秒内观察状态；滚动页面、点击或等待主队列任务都会触发回调");
    LabLog(@"    注意：BeforeWaiting 表示主线程即将休眠，不是线程结束");

    // 0.4 秒后投递一个主队列任务，制造一次“休眠 -> 被唤醒”的过程，
    // 这样更容易看到 AfterWaiting。
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.4 * NSEC_PER_SEC)),
                   dispatch_get_main_queue(), ^{
        LabLog(@"[RunLoopObserver] 主队列任务执行：RunLoop 会被唤醒");
    });

    // 1.2 秒后移除 Observer，并释放 CoreFoundation 对象。
    // 顺序很重要：
    // 1. 先从 RunLoop 移除；
    // 2. invalidate；
    // 3. CFRelease 平衡 Create 的 +1。
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.2 * NSEC_PER_SEC)),
                   dispatch_get_main_queue(), ^{
        CFRunLoopRemoveObserver(mainRunLoop, observer, kCFRunLoopCommonModes);
        CFRunLoopObserverInvalidate(observer);
        CFRelease(observer);
        observer = NULL;

        LabLog(@"\n[2] Observer 已移除并释放");
        LabLog(@"    观察到的典型顺序：BeforeSources -> BeforeWaiting -> AfterWaiting");
        LabLog(@"    主线程 RunLoop 在无事件时休眠，有事件时被唤醒，所以线程不会退出");
        LabLog(@"================ RunLoopObserverDemo 结束 ================\n");
    });
}

@end
