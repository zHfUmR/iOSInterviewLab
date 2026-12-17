//
//  ThreadKeepAliveDemo.m
//  iOSInterviewLab
//
//  子线程 RunLoop 与主线程的区别：
//  - 主线程的 RunLoop 由 UIApplicationMain 自动创建并启动；
//  - 子线程的 RunLoop 是通过 [NSRunLoop currentRunLoop] 懒加载创建的，
//    但创建之后不会自动运行，需要调用 run / runMode:beforeDate:。
//
//  子线程如何保活：
//  1. 进入子线程入口函数；
//  2. 获取 [NSRunLoop currentRunLoop]；
//  3. 加入至少一个 Source 或 Timer，例如 NSPort、NSTimer、dispatch_source；
//  4. 调用 run / runMode:beforeDate:，让线程在 RunLoop 中等待事件。
//
//  为什么需要 Source / Timer？
//  - 如果 RunLoop 中没有任何 Source、Timer 或 Observer，runMode 会立即返回；
//  - 线程入口函数执行完，线程就退出了；
//  - 加入 NSPort 后，RunLoop 有输入源可以等待，线程就会常驻。
//
//  如何退出：
//  - 设置一个线程安全的退出标志；
//  - 用一个 Source 或 performSelector:onThread: 唤醒 RunLoop；
//  - 退出循环后移除 Source，线程入口函数返回，线程结束。
//
//  注意：
//  - 常驻线程会一直占用栈/线程资源，不要为了“保活”而无限制创建；
//  - 能用 GCD 队列解决的任务，优先使用 GCD；
//  - 本 Demo 的线程只在 2 秒内保活，然后自动退出，避免留下常驻线程。
//

#import "ThreadKeepAliveDemo.h"
#import "../00_Support/LabLogCenter.h"

#pragma mark - Helper

/// 一个只在一次 Demo 中存活的保活线程。
@interface KeepAliveWorker : NSObject

/// 原子属性，保证主线程写、子线程读时不会出现数据竞争。
@property (atomic, assign, getter=isStopRequested) BOOL stopRequested;

- (void)start;
- (void)stop;

@end

@implementation KeepAliveWorker

- (void)start {
    // detachNewThreadSelector 会创建并立即启动一个子线程。
    // 这里不保存 NSThread 对象，因为线程入口函数自己会获取 RunLoop。
    [NSThread detachNewThreadSelector:@selector(threadMain)
                             toTarget:self
                           withObject:nil];
}

- (void)stop {
    // 只设置标志。线程内部的 runMode 每 0.25 秒会返回一次，
    // 下一次循环检查到 stopRequested 就会退出。
    self.stopRequested = YES;
}

- (void)threadMain {
    @autoreleasepool {
        LabLog(@"\n[子线程] 启动：isMainThread=%s，thread=%@",
              [NSThread isMainThread] ? "YES" : "NO",
              [NSThread currentThread]);

        NSRunLoop *runLoop = [NSRunLoop currentRunLoop];
        LabLog(@"[子线程] 已获取 RunLoop：%@", runLoop);

        // NSPort 作为 Source 加入 RunLoop，给 RunLoop 一个可以等待的输入源。
        // 如果没有这个 Source，RunLoop 没有可等待的事件，runMode 会立即返回。
        NSPort *port = [NSPort port];
        [runLoop addPort:port forMode:NSDefaultRunLoopMode];

        LabLog(@"[子线程] 已加入 NSPort 作为 Source，进入 runMode 循环保活");

        NSInteger loopCount = 0;

        while (!self.isStopRequested) {
            @autoreleasepool {
                // runMode:beforeDate: 会在 Default Mode 下等待事件。
                // 当前没有事件时，它会休眠到 0.25 秒后的 beforeDate，然后返回。
                // 这里用循环 + beforeDate 是为了让线程能周期性检查退出标志。
                NSDate *limitDate = [NSDate dateWithTimeIntervalSinceNow:0.25];
                BOOL processedSource = [runLoop runMode:NSDefaultRunLoopMode
                                             beforeDate:limitDate];
                loopCount += 1;

                LabLog(@"[子线程] runMode 返回：processedSource=%s，loop=%ld，线程仍然存活",
                      processedSource ? "YES" : "NO",
                      (long)loopCount);
            }
        }

        LabLog(@"[子线程] 收到 stopRequested=YES，准备退出");

        // 退出前移除 Source，避免 RunLoop 继续持有它。
        [runLoop removePort:port forMode:NSDefaultRunLoopMode];

        LabLog(@"[子线程] 已移除 NSPort，线程入口函数即将返回");
    }
}

@end


@implementation ThreadKeepAliveDemo

+ (NSString *)demoTitle {
    return @"子线程保活";
}

+ (NSString *)demoSummary {
    return @"给子线程 RunLoop 添加 Source，理解常驻线程与退出方式";
}

+ (void)runDemo {
    LabLog(@"\n================ ThreadKeepAliveDemo 开始 ================");

    KeepAliveWorker *worker = [[KeepAliveWorker alloc] init];

    // 启动子线程。dispatch_after 的 block 会强持有 worker，
    // 直到 2 秒后请求退出，保证这段演示期间 worker 不会被提前释放。
    [worker start];

    LabLog(@"\n[主线程] 已启动保活子线程，2 秒后请求停止");
    LabLog(@"[主线程] 子线程此时在 RunLoop 中等待，所以不会像普通线程一样立即结束");

    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2.0 * NSEC_PER_SEC)),
                   dispatch_get_main_queue(), ^{
        [worker stop];
        LabLog(@"\n[主线程] 已设置 stopRequested=YES，子线程会在下一次 runMode 返回后退出");
    });

    LabLog(@"================ ThreadKeepAliveDemo 启动完成 ================\n");
}

@end
