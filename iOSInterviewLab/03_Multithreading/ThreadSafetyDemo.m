//
//  ThreadSafetyDemo.m
//  iOSInterviewLab
//
//  线程安全讨论的是：多个线程同时访问同一份可变数据时，如何避免数据竞争和丢失更新。
//
//  本 Demo 用“计数 +1”演示三种情况：
//  1. 读和写分别在锁内，但“读 -> 写”整体不是原子操作：会丢失更新；
//  2. atomic 属性只保证 getter / setter 单次访问是原子的：
//     count = count + 1 仍然不是原子操作，也会丢失更新；
//  3. 把整个读改写过程放进同一把锁：结果正确。
//
//  结论：
//  - atomic 不等于线程安全，它只保证单次存取不会读到“写了一半”的值；
//  - 多个操作的组合需要锁、串行队列或其它同步手段保护；
//  - 不可变对象（如不可变 NSString / NSArray）本身通常线程安全，
//    但把可变对象放进容器后，容器“线程安全”不代表元素的内容也安全；
//  - 锁要保护完整的业务不变量，而不是只保护某一次读或某一次写。
//

#import "ThreadSafetyDemo.h"
#import "../00_Support/LabLogCenter.h"

#pragma mark - Helper

/// 用来演示 atomic 属性的局限。
@interface AtomicCounter : NSObject

@property (atomic, assign) NSInteger value;

@end

@implementation AtomicCounter
@end


@implementation ThreadSafetyDemo

+ (NSString *)demoTitle {
    return @"线程安全";
}

+ (NSString *)demoSummary {
    return @"共享可变状态、atomic 的局限、并发读写与不可变对象";
}

+ (void)runDemo {
    LabLog(@"\n================ ThreadSafetyDemo 开始 ================");

    const NSInteger taskCount = 100;
    LabLog(@"\n每组任务数：%ld", (long)taskCount);

    [self demoLostUpdateWithSeparateLockSections:taskCount];
    [self demoAtomicPropertyIsNotThreadSafe:taskCount];
    [self demoSafeReadModifyWrite:taskCount];

    LabLog(@"\n[结论] 共享可变状态 -> 需要完整保护读改写过程");
    LabLog(@"       atomic 只保护单次 getter/setter，不保护业务组合操作");
    LabLog(@"       能用不可变对象/串行队列时，优先减少共享可变状态");

    LabLog(@"================ ThreadSafetyDemo 结束 ================\n");
}

#pragma mark - 1. 读和写分别加锁：仍然会丢更新

+ (void)demoLostUpdateWithSeparateLockSections:(NSInteger)taskCount {
    LabLog(@"\n[1] 读、写分别加锁：没有数据竞争，但读改写整体不是原子的");

    NSLock *lock = [[NSLock alloc] init];
    __block NSInteger value = 0;

    dispatch_group_t group = dispatch_group_create();
    dispatch_queue_t queue =
        dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0);

    for (NSInteger i = 0; i < taskCount; i++) {
        dispatch_group_async(group, queue, ^{
            // 第一次加锁：读取旧值。
            [lock lock];
            NSInteger snapshot = value;
            [lock unlock];

            // 模拟业务处理。此时别的线程也可能读到同一个旧值。
            [NSThread sleepForTimeInterval:0.001];

            // 第二次加锁：写回旧值 + 1。
            // 读和写各自是原子的，但“读 -> 改 -> 写”不是原子的。
            [lock lock];
            value = snapshot + 1;
            [lock unlock];
        });
    }

    long waitResult = dispatch_group_wait(group,
                                          dispatch_time(DISPATCH_TIME_NOW, 5 * NSEC_PER_SEC));

    LabLog(@"    期望结果 = %ld，实际结果 = %ld，是否超时=%s",
          (long)taskCount,
          (long)value,
          waitResult == 0 ? "NO" : "YES");
    LabLog(@"    实际结果通常小于期望值：多个线程读到了同一个旧值，后写覆盖了先写");
}

#pragma mark - 2. atomic 属性不等于线程安全

+ (void)demoAtomicPropertyIsNotThreadSafe:(NSInteger)taskCount {
    LabLog(@"\n[2] atomic 属性：getter/setter 各自原子，但 count = count + 1 不是原子操作");

    AtomicCounter *counter = [[AtomicCounter alloc] init];
    counter.value = 0;

    dispatch_group_t group = dispatch_group_create();
    dispatch_queue_t queue =
        dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0);

    for (NSInteger i = 0; i < taskCount; i++) {
        dispatch_group_async(group, queue, ^{
            // 读取和写回各调用一次 atomic getter / setter。
            // 两次访问之间不是同一个临界区，所以仍然可能丢失更新。
            NSInteger snapshot = counter.value;
            [NSThread sleepForTimeInterval:0.001];
            counter.value = snapshot + 1;
        });
    }

    long waitResult = dispatch_group_wait(group,
                                          dispatch_time(DISPATCH_TIME_NOW, 5 * NSEC_PER_SEC));

    LabLog(@"    期望结果 = %ld，实际结果 = %ld，是否超时=%s",
          (long)taskCount,
          (long)counter.value,
          waitResult == 0 ? "NO" : "YES");
    LabLog(@"    atomic 只能保证单次读取/写入不会撕裂，不能保证业务上的读改写整体原子");
}

#pragma mark - 3. 完整临界区加锁

+ (void)demoSafeReadModifyWrite:(NSInteger)taskCount {
    LabLog(@"\n[3] 完整读改写放进同一把锁：结果正确");

    NSLock *lock = [[NSLock alloc] init];
    __block NSInteger value = 0;

    dispatch_group_t group = dispatch_group_create();
    dispatch_queue_t queue =
        dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0);

    for (NSInteger i = 0; i < taskCount; i++) {
        dispatch_group_async(group, queue, ^{
            [lock lock];

            // 读取、修改、写回都在同一个临界区内。
            // 在这段时间内其他线程不能进入，所以不会丢失更新。
            NSInteger snapshot = value;
            [NSThread sleepForTimeInterval:0.001];
            value = snapshot + 1;

            [lock unlock];
        });
    }

    long waitResult = dispatch_group_wait(group,
                                          dispatch_time(DISPATCH_TIME_NOW, 5 * NSEC_PER_SEC));

    LabLog(@"    期望结果 = %ld，实际结果 = %ld，是否超时=%s",
          (long)taskCount,
          (long)value,
          waitResult == 0 ? "NO" : "YES");
    LabLog(@"    锁保护的必须是完整的业务不变量，而不是只保护一次读或一次写");
    LabLog(@"    实际业务中建议使用 @try/@finally 或封装好的同步工具，避免异常路径漏 unlock");
}

@end
