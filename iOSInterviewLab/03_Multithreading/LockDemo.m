//
//  LockDemo.m
//  iOSInterviewLab
//
//  锁的选择要结合场景：
//  1. NSLock：最常用的互斥锁，不可重入。同一个线程重复 lock 会死锁；
//  2. NSRecursiveLock：递归锁，同一线程可以多次 lock，必须配对的 unlock；
//  3. dispatch_semaphore：信号量，可以控制同时进入临界区的线程数；
//     信号量初值为 1 时相当于互斥锁，大于 1 时相当于限流/并发窗口；
//  4. @synchronized：Objective-C 语法糖，内部使用递归锁，使用简单但有额外开销，
//     不建议在频繁调用的高竞争路径中使用，也不要对 nil 使用。
//
//  使用锁的原则：
//  - 临界区尽量小，不要在锁内做网络、磁盘、UI、sleep 等耗时操作；
//  - 不要在持有锁时调用可能再次获取同一把锁的外部代码；
//  - 使用 NSLock 时，确保每条路径都 unlock，异常路径也要处理；
//  - 能用串行队列/GCD 避免共享状态时，优先减少锁的使用；
//  - 锁只能保护“访问同一份数据”的所有线程，如果有的线程不加锁，锁就失去意义。
//

#import "LockDemo.h"
#import "../00_Support/LabLogCenter.h"

@implementation LockDemo

+ (NSString *)demoTitle {
    return @"锁";
}

+ (NSString *)demoSummary {
    return @"NSLock、NSRecursiveLock、dispatch_semaphore 与 @synchronized";
}

+ (void)runDemo {
    LabLog(@"\n================ LockDemo 开始 ================");
    [self demoNSLock];
    [self demoRecursiveLock];
    [self demoSemaphore];
    [self demoSynchronized];
    LabLog(@"================ LockDemo 结束 ================\n");
}

#pragma mark - 1. NSLock

+ (void)demoNSLock {
    LabLog(@"\n[1] NSLock：不可重入互斥锁");

    NSLock *lock = [[NSLock alloc] init];
    __block NSInteger value = 0;

    dispatch_group_t group = dispatch_group_create();
    dispatch_queue_t queue =
        dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0);

    for (NSInteger i = 0; i < 100; i++) {
        dispatch_group_async(group, queue, ^{
            [lock lock];

            // 临界区：同一时刻只允许一个线程进入。
            value += 1;

            [lock unlock];
        });
    }

    long waitResult = dispatch_group_wait(group,
                                          dispatch_time(DISPATCH_TIME_NOW, 5 * NSEC_PER_SEC));

    LabLog(@"    100 个并发 +1 后：value=%ld，是否超时=%s",
          (long)value,
          waitResult == 0 ? "NO" : "YES");
    LabLog(@"    NSLock 不可重入：同一线程在未 unlock 前再次 lock 会死锁");
}

#pragma mark - 2. NSRecursiveLock

+ (void)demoRecursiveLock {
    LabLog(@"\n[2] NSRecursiveLock：同一线程可以重复加锁");

    NSRecursiveLock *lock = [[NSRecursiveLock alloc] init];

    // 递归进入同一个锁。
    // 如果用 NSLock，下面第二次 lock 就会死在同一个线程；
    // NSRecursiveLock 允许同一线程重复 lock，只要 unlock 次数匹配。
    [self recursiveWorkWithLock:lock depth:3];

    LabLog(@"    递归锁退出，每次 lock 都有对应的 unlock");
}

+ (void)recursiveWorkWithLock:(NSRecursiveLock *)lock depth:(NSInteger)depth {
    [lock lock];

    LabLog(@"    [递归锁] 进入 depth=%ld", (long)depth);

    if (depth > 0) {
        // 同一线程再次 lock 同一把递归锁，允许。
        [self recursiveWorkWithLock:lock depth:depth - 1];
    }

    LabLog(@"    [递归锁] 退出 depth=%ld", (long)depth);

    [lock unlock];
}

#pragma mark - 3. dispatch_semaphore

+ (void)demoSemaphore {
    LabLog(@"\n[3] dispatch_semaphore：控制同时进入临界区的任务数");

    // 初值为 2：最多允许 2 个任务同时通过 wait。
    dispatch_semaphore_t semaphore = dispatch_semaphore_create(2);

    dispatch_group_t group = dispatch_group_create();
    dispatch_queue_t queue =
        dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0);

    for (NSInteger i = 0; i < 5; i++) {
        dispatch_group_async(group, queue, ^{
            // 等待许可。超时只是为了防止 Demo 永久卡住。
            long waitResult = dispatch_semaphore_wait(
                semaphore,
                dispatch_time(DISPATCH_TIME_NOW, 2 * NSEC_PER_SEC));

            if (waitResult != 0) {
                LabLog(@"    [信号量] 任务 %ld 等待许可超时", (long)i);
                return;
            }

            LabLog(@"    [信号量] 任务 %ld 获取许可并开始，thread=%@",
                  (long)i, [NSThread currentThread]);

            [NSThread sleepForTimeInterval:0.1];

            LabLog(@"    [信号量] 任务 %ld 结束，释放许可", (long)i);

            // 每个成功的 wait 必须配对 signal，否则许可会泄漏。
            dispatch_semaphore_signal(semaphore);
        });
    }

    long waitResult = dispatch_group_wait(group,
                                          dispatch_time(DISPATCH_TIME_NOW, 5 * NSEC_PER_SEC));

    LabLog(@"    5 个任务完成，信号量初值为 2，同时最多运行 2 个，是否超时=%s",
          waitResult == 0 ? "NO" : "YES");
    LabLog(@"    信号量初值为 1 时可当互斥锁；大于 1 时是并发窗口，不是锁次数越多越安全");
}

#pragma mark - 4. @synchronized

+ (void)demoSynchronized {
    LabLog(@"\n[4] @synchronized：Objective-C 的递归互斥锁语法糖");

    NSObject *lockToken = [[NSObject alloc] init];
    __block NSInteger value = 0;

    dispatch_group_t group = dispatch_group_create();
    dispatch_queue_t queue =
        dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0);

    for (NSInteger i = 0; i < 100; i++) {
        dispatch_group_async(group, queue, ^{
            // @synchronized 的括号里需要一个非 nil 对象。
            // 它内部使用递归锁，进入和退出由语法自动处理，不容易漏 unlock。
            @synchronized (lockToken) {
                value += 1;
            }
        });
    }

    long waitResult = dispatch_group_wait(group,
                                          dispatch_time(DISPATCH_TIME_NOW, 5 * NSEC_PER_SEC));

    LabLog(@"    100 个并发 +1 后：value=%ld，是否超时=%s",
          (long)value,
          waitResult == 0 ? "NO" : "YES");
    LabLog(@"    @synchronized 使用简单，但底层有递归锁开销，不要把大段耗时逻辑放进去");
    LabLog(@"    不要对 nil 使用 @synchronized，也不要在高频路径中滥用");
}

@end
