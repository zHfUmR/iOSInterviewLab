//
//  GCDDemo.m
//  iOSInterviewLab
//
//  GCD 的核心概念：
//  - 队列（queue）负责管理任务，任务以 block 形式提交；
//  - 串行队列：一次只执行一个任务，按 FIFO 顺序依次执行；
//  - 并发队列：可以同时执行多个任务，但开始顺序仍按入队顺序；
//  - dispatch_sync：把任务提交到队列，并阻塞当前线程，等任务完成后才返回；
//  - dispatch_async：把任务提交到队列后立即返回，不等待任务完成；
//  - 主队列是一个串行队列，任务在主线程执行；
//  - 主线程是执行线程，主队列是任务队列，二者不是同一个概念。
//
//  最容易出错的地方：
//  1. 主线程里 dispatch_sync(dispatch_get_main_queue(), ^{ ... });
//     主线程在等主队列任务完成，而主队列任务又要等主线程空出来，互相等待，死锁。
//  2. 在串行队列的任务内部，dispatch_sync 同一个串行队列：
//     当前任务在等新任务完成，新任务又排在当前任务后面，死锁。
//  3. 主线程里使用 dispatch_sync 到主队列之外的串行队列通常是安全的，但主线程会被阻塞；
//     dispatch_sync 的任务由 GCD 决定在哪个线程执行，可能直接在当前线程执行，
//     不能假设它一定是“另开一个后台线程”；
//     如果这个串行队列又在等主线程，就可能形成跨队列死锁。
//
//  本 Demo 不会执行死锁代码，只在最后的注释中说明错误写法。
//

#import "GCDDemo.h"
#import "../00_Support/LabLogCenter.h"

@implementation GCDDemo

+ (NSString *)demoTitle {
    return @"GCD 队列与任务";
}

+ (NSString *)demoSummary {
    return @"串行/并发队列、sync/async、主队列以及 dispatch_sync 死锁";
}

+ (void)runDemo {
    LabLog(@"\n================ GCDDemo 开始 ================");
    [self demoSerialQueue];
    [self demoConcurrentQueue];
    [self demoSyncAsyncAndMainQueue];
    [self demoDeadlockExplanation];
    LabLog(@"================ GCDDemo 同步部分结束（主队列任务稍后输出） ================\n");
}

#pragma mark - 1. 串行队列

+ (void)demoSerialQueue {
    LabLog(@"\n[1] 串行队列：一次只执行一个任务，按入队顺序执行");

    dispatch_queue_t serialQueue =
        dispatch_queue_create("com.zhf.iOSInterviewLab.gcd.serial", DISPATCH_QUEUE_SERIAL);
    dispatch_group_t group = dispatch_group_create();

    for (NSInteger i = 0; i < 5; i++) {
        dispatch_group_async(group, serialQueue, ^{
            LabLog(@"    [串行] 任务 %ld 开始，thread=%@",
                  (long)i, [NSThread currentThread]);

            [NSThread sleepForTimeInterval:0.05];

            LabLog(@"    [串行] 任务 %ld 结束", (long)i);
        });
    }

    // dispatch_group_wait 阻塞当前线程，直到 group 中所有任务完成或超时。
    // 这里任务都在后台串行队列上，所以主线程等待不会死锁。
    long waitResult = dispatch_group_wait(group,
                                          dispatch_time(DISPATCH_TIME_NOW, 2 * NSEC_PER_SEC));

    LabLog(@"    串行队列任务结束，是否超时=%s",
          waitResult == 0 ? "NO" : "YES");
}

#pragma mark - 2. 并发队列

+ (void)demoConcurrentQueue {
    LabLog(@"\n[2] 并发队列：多个任务可以同时执行，开始顺序按入队顺序");

    dispatch_queue_t concurrentQueue =
        dispatch_queue_create("com.zhf.iOSInterviewLab.gcd.concurrent", DISPATCH_QUEUE_CONCURRENT);
    dispatch_group_t group = dispatch_group_create();

    for (NSInteger i = 0; i < 5; i++) {
        dispatch_group_async(group, concurrentQueue, ^{
            LabLog(@"    [并发] 任务 %ld 开始，thread=%@",
                  (long)i, [NSThread currentThread]);

            // 每个任务耗时相同，方便观察并发队列中任务可能交错执行。
            [NSThread sleepForTimeInterval:0.1];

            LabLog(@"    [并发] 任务 %ld 结束", (long)i);
        });
    }

    long waitResult = dispatch_group_wait(group,
                                          dispatch_time(DISPATCH_TIME_NOW, 2 * NSEC_PER_SEC));

    LabLog(@"    并发队列任务结束，是否超时=%s",
          waitResult == 0 ? "NO" : "YES");
    LabLog(@"    注意：并发队列不等于“无限线程”，底层由 GCD 线程池调度");
}

#pragma mark - 3. sync / async 与主队列

+ (void)demoSyncAsyncAndMainQueue {
    LabLog(@"\n[3] dispatch_async / dispatch_sync / main queue");

    dispatch_queue_t serialQueue =
        dispatch_queue_create("com.zhf.iOSInterviewLab.gcd.sync_async", DISPATCH_QUEUE_SERIAL);

    LabLog(@"    当前 isMainThread=%s", [NSThread isMainThread] ? "YES" : "NO");

    // dispatch_async 提交后立即返回，主线程不会被后台任务阻塞。
    dispatch_async(serialQueue, ^{
        LabLog(@"    [async] 后台任务开始，thread=%@", [NSThread currentThread]);
        [NSThread sleepForTimeInterval:0.15];
        LabLog(@"    [async] 后台任务结束");
    });

    LabLog(@"    dispatch_async 已返回，主线程继续向下执行");

    // dispatch_sync 会阻塞当前线程，直到串行队列中的任务完成。
    // 因为 serialQueue 的 async 任务先入队，sync 任务排在它后面，
    // 所以这里主线程会等待 async 任务 + sync 任务都完成。
    dispatch_sync(serialQueue, ^{
        // 注意：dispatch_sync 不保证任务在另一个线程执行。
        // 这里的日志可能显示当前线程就是主线程，这是 GCD 的合法行为。
        LabLog(@"    [sync] 任务执行，thread=%@；dispatch_sync 会等它完成后才返回",
              [NSThread currentThread]);
    });

    LabLog(@"    dispatch_sync 已返回，主线程继续执行");

    // 主队列是串行队列，任务在主线程执行。
    // 这里从主线程 dispatch_async 到主队列是安全的：
    // 不会等待，任务会在当前 RunLoop 后续一轮执行。
    dispatch_async(dispatch_get_main_queue(), ^{
        LabLog(@"    [main queue] 任务执行，isMainThread=%s；这里可以更新 UI",
              [NSThread isMainThread] ? "YES" : "NO");
    });

    LabLog(@"    dispatch_async(main queue) 已入队，主线程不会立刻等待它");
}

#pragma mark - 4. 死锁说明

+ (void)demoDeadlockExplanation {
    LabLog(@"\n[4] dispatch_sync 死锁：只演示说明，不执行错误代码");

    // 错误写法一：主线程同步提交到主队列。
    //
    // dispatch_sync(dispatch_get_main_queue(), ^{
    //     LabLog(@"这个 block 永远没有机会执行");
    // });
    //
    // 过程：
    // 1. 主线程执行 dispatch_sync，阻塞，等待 block 完成；
    // 2. block 被排到主队列，主队列需要主线程来执行它；
    // 3. 主线程在等 block，block 在等主线程，形成死锁。

    // 错误写法二：串行队列内部同步提交到同一个串行队列。
    //
    // dispatch_queue_t queue = dispatch_queue_create("serial", DISPATCH_QUEUE_SERIAL);
    // dispatch_async(queue, ^{
    //     dispatch_sync(queue, ^{
    //         LabLog(@"死锁");
    //     });
    // });
    //
    // 过程：
    // 当前任务占着串行队列，dispatch_sync 又把新任务排到同一个串行队列；
    // 新任务必须等当前任务结束，而当前任务又在等新任务完成。

    // 正确做法：
    // - 主线程需要等待某个任务完成：dispatch_sync(非主队列, ...)
    //   注意 dispatch_sync 只表示“同步等待”，不保证任务在后台线程执行；
    // - 后台任务需要更新 UI：dispatch_async(dispatch_get_main_queue(), ...)
    // - 不要在持有主队列/同一个串行队列时，再同步提交到它自己。
    LabLog(@"    主线程同步到非主队列：会阻塞主线程，但通常不会死锁（执行线程由 GCD 决定）");
    LabLog(@"    后台任务同步到主队列：后台等主线程，要确认主线程没有反过来等这个后台任务");
    LabLog(@"    主线程同步到主队列：必然死锁；同一个串行队列内部同步到自己：必然死锁");
}

@end
