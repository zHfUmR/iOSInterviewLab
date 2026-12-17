//
//  NSOperationDemo.m
//  iOSInterviewLab
//
//  NSOperation / NSOperationQueue 的重点：
//  1. NSOperation 是对一个任务的封装，NSBlockOperation 是基于 block 的子类；
//  2. NSOperationQueue 负责调度任务，可以设置最大并发数；
//  3. addDependency: 可以建立任务依赖，A 完成后 B 才能开始；
//  4. queuePriority 是“队列优先级”提示，不是线程优先级，也不能推翻依赖关系；
//  5. cancel 只是把 isCancelled 置为 YES，是协作式取消：
//     正在运行的任务不会被强行终止，需要在任务内部主动检查 isCancelled；
//  6. completionBlock 在任务结束后调用，适合做收尾，不要在里面对 UI 做耗时操作；
//  7. waitUntilAllOperationsAreFinished 会阻塞当前线程，主线程调用前要确认
//     队列任务不会反过来等待主线程，否则可能死锁。
//
//  和 GCD 的关系：
//  - GCD 更贴近底层队列和 block，轻量、直接；
//  - NSOperationQueue 在 GCD 之上做了面向对象的封装，适合需要依赖、
//    取消、并发数控制、任务状态管理的场景。
//

#import "NSOperationDemo.h"
#import "../00_Support/LabLogCenter.h"

@implementation NSOperationDemo

+ (NSString *)demoTitle {
    return @"NSOperation 与队列";
}

+ (NSString *)demoSummary {
    return @"依赖、优先级、并发数、取消和操作完成回调";
}

+ (void)runDemo {
    LabLog(@"\n================ NSOperationDemo 开始 ================");

    NSOperationQueue *queue = [[NSOperationQueue alloc] init];
    queue.name = @"com.zhf.iOSInterviewLab.operation";
    queue.maxConcurrentOperationCount = 2;

    LabLog(@"\n[1] 队列配置：maxConcurrentOperationCount = %ld",
          (long)queue.maxConcurrentOperationCount);

    // A、B、C 三个操作通过依赖串成：A -> B -> C。
    // 即使最大并发数是 2，依赖关系也保证 B 必须等 A 完成，C 必须等 B 完成。
    NSBlockOperation *operationA =
        [NSBlockOperation blockOperationWithBlock:^{
            LabLog(@"    [A] 开始，thread=%@", [NSThread currentThread]);
            [NSThread sleepForTimeInterval:0.15];
            LabLog(@"    [A] 结束");
        }];
    operationA.queuePriority = NSOperationQueuePriorityHigh;

    NSBlockOperation *operationB =
        [NSBlockOperation blockOperationWithBlock:^{
            LabLog(@"    [B] 开始，thread=%@", [NSThread currentThread]);
            [NSThread sleepForTimeInterval:0.15];
            LabLog(@"    [B] 结束");
        }];
    operationB.queuePriority = NSOperationQueuePriorityLow;

    NSBlockOperation *operationC =
        [NSBlockOperation blockOperationWithBlock:^{
            LabLog(@"    [C] 开始，thread=%@", [NSThread currentThread]);
            [NSThread sleepForTimeInterval:0.10];
            LabLog(@"    [C] 结束");
        }];

    [operationB addDependency:operationA];
    [operationC addDependency:operationB];

    operationC.completionBlock = ^{
        LabLog(@"    [C completionBlock] C 已经结束，适合做收尾工作");
    };

    LabLog(@"\n[2] 添加依赖：B 依赖 A，C 依赖 B");
    [queue addOperations:@[operationA, operationB, operationC]
        waitUntilFinished:NO];

    // 这里操作运行在 queue 的后台线程上，所以主线程等待不会死锁。
    [queue waitUntilAllOperationsAreFinished];

    LabLog(@"    依赖链执行完毕，观察到 A -> B -> C 的顺序");
    LabLog(@"    queuePriority 只是调度提示，不能覆盖 addDependency 的依赖关系");

    // 3. 取消一个尚未开始的操作。
    // cancel 只设置 isCancelled，不会阻止已经运行的任务；
    // 如果任务还没开始，NSOperationQueue 会跳过它。
    NSBlockOperation *cancelledOperation =
        [NSBlockOperation blockOperationWithBlock:^{
            LabLog(@"    [已取消操作] 这一行不应该出现");
        }];

    [cancelledOperation cancel];
    [queue addOperation:cancelledOperation];
    [queue waitUntilAllOperationsAreFinished];

    LabLog(@"\n[3] 取消操作状态：isCancelled=%s, isFinished=%s",
          cancelledOperation.isCancelled ? "YES" : "NO",
          cancelledOperation.isFinished ? "YES" : "NO");

    // 4. 更接近真实业务的取消写法（只说明）：
    //
    // NSBlockOperation *op = [NSBlockOperation blockOperationWithBlock:^{
    //     for (NSInteger i = 0; i < 100; i++) {
    //         if (op.isCancelled) {
    //             LabLog(@"任务被取消，提前结束");
    //             return;
    //         }
    //         // 执行一小段工作
    //     }
    // }];
    //
    // 注意：上面 block 强引用 op，op 又强持有 block，会形成循环引用。
    // 实际代码应使用 __weak typeof(op) weakOp = op; 在 block 内 weakOp.isCancelled。
    // 这段代码这里不运行，是为了说明 cancel 的协作式语义。
    LabLog(@"    真实任务需要在执行过程中主动检查 isCancelled，cancel 不会强杀线程");

    LabLog(@"================ NSOperationDemo 结束 ================\n");
}

@end
