//
//  MainThreadDemo.m
//  iOSInterviewLab
//
//  先区分两个概念：
//  - 主线程：程序启动时创建的执行线程，UI 更新必须在主线程执行；
//  - 主队列：一个串行队列，绑定在主线程上执行；提交到主队列的 block
//    最终会在主线程上执行。
//
//  但它们不是同一个概念：
//  - 主队列的任务在主线程执行，但主线程也会执行不属于主队列的代码；
//  - 后台线程可以使用 dispatch_async(dispatch_get_main_queue(), ...) 回到主线程；
//  - 在后台线程调用 dispatch_sync(dispatch_get_main_queue(), ...) 是安全的，
//    但后台线程会被阻塞，直到主线程执行完 block；
//  - 在后台线程访问 UI 是危险的：UIKit 不是线程安全的，更新 UI 必须回主线程。
//
//  dispatch_sync 的常见死锁：
//  1. 主线程里：
//
//     dispatch_sync(dispatch_get_main_queue(), ^{
//         LabLog(@"永远执行不到");
//     });
//
//     主线程在等主队列，主队列又要主线程来执行，死锁。
//
//  2. 跨队列等待：
//     主线程 dispatch_sync(backgroundQueue, ^{ ... });
//     而 backgroundQueue 里的任务又 dispatch_sync(dispatch_get_main_queue(), ^{ ... });
//     主线程等后台任务，后台任务等主线程，死锁。
//
//  本 Demo 不执行错误写法，只实际验证：
//  - 当前代码在主线程；
//  - 主队列异步任务在主线程执行；
//  - 后台任务通过 dispatch_sync 回到主队列时，主线程没有在等这个后台任务，所以安全。
//

#import "MainThreadDemo.h"
#import "../00_Support/LabLogCenter.h"

@implementation MainThreadDemo

+ (NSString *)demoTitle {
    return @"主线程与 UI";
}

+ (NSString *)demoSummary {
    return @"主线程与主队列、UI 更新、dispatch_sync 主队列死锁";
}

+ (void)runDemo {
    LabLog(@"\n================ MainThreadDemo 开始 ================");

    LabLog(@"\n[1] 当前线程检查");
    LabLog(@"    isMainThread = %s", [NSThread isMainThread] ? "YES" : "NO");
    LabLog(@"    主线程是执行线程；主队列是绑定主线程的串行队列，二者不是同一个概念");

    // 从主线程异步提交到主队列：不会死锁，block 会在后续 RunLoop 轮次执行。
    dispatch_async(dispatch_get_main_queue(), ^{
        LabLog(@"\n[2] 主队列异步任务：isMainThread=%s，可以安全更新 UI",
              [NSThread isMainThread] ? "YES" : "NO");
    });

    // 后台线程执行任务，完成后回到主队列。
    // 这里用 dispatch_sync 是为了观察“后台等待主线程”的关系；
    // 真实业务中更新 UI 更推荐 dispatch_async 到主队列，避免后台线程被阻塞。
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{
        LabLog(@"\n[3] 后台任务开始：isMainThread=%s，thread=%@",
              [NSThread isMainThread] ? "YES" : "NO",
              [NSThread currentThread]);

        [NSThread sleepForTimeInterval:0.2];

        dispatch_sync(dispatch_get_main_queue(), ^{
            LabLog(@"    后台任务 dispatch_sync 到主队列：isMainThread=%s，可以更新 UI",
                  [NSThread isMainThread] ? "YES" : "NO");
        });

        LabLog(@"    后台任务已从主队列返回，继续执行后台逻辑");
    });

    LabLog(@"\n[4] dispatch_sync 主队列死锁说明（只说明，不执行）");
    // 错误写法：
    //
    // dispatch_sync(dispatch_get_main_queue(), ^{
    //     LabLog(@"永远执行不到");
    // });
    //
    // 原因：主线程阻塞等待主队列任务，而主队列任务必须由主线程执行。
    //
    // 跨队列死锁：
    // 主线程 dispatch_sync(backgroundQueue, ...) 等后台任务；
    // 后台任务又 dispatch_sync(mainQueue, ...) 等主线程；
    // 两边互相等待。
    LabLog(@"    主线程同步到主队列：必然死锁");
    LabLog(@"    主线程等后台任务，后台任务又同步等主线程：跨队列死锁");
    LabLog(@"    后台任务回主线程更新 UI：优先使用 dispatch_async(main queue, ...)");
    LabLog(@"    主线程更新 UI：直接在当前线程执行，不要再同步提交到主队列");

    LabLog(@"================ MainThreadDemo 同步部分结束（异步任务稍后输出） ================\n");
}

@end
