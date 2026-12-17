//
//  RetainCycleDemo.m
//  iOSInterviewLab
//
//  循环引用就是对象之间形成了一条“强引用闭环”，导致引用计数永远无法归零。
//
//  两种最常见的环：
//  1. block：self -> block -> self
//     self 持有 block，block 又通过默认强捕获持有 self。
//  2. NSTimer：RunLoop -> timer -> target(self)，self -> timer
//     RunLoop 强持有 timer，timer 强持有 target；即使 self 被外部释放，
//     timer 仍然让 target 活着，target 又持有 timer，环无法自动断开。
//
//  打破方式：
//  - block 里使用 __weak typeof(self) weakSelf = self;
//    需要多次访问时，在 block 内用 __strong 局部变量提升。
//  - delegate 通常使用 weak，避免 owner 和 delegate 互相强引用。
//  - NSTimer 在合适的时机 invalidate，并把持有 timer 的属性置 nil。
//  - 其他双向关系：明确谁是“拥有者”，另一端使用 weak 或手动断环。
//

#import "RetainCycleDemo.h"
#import "../00_Support/LabLogCenter.h"

#pragma mark - Helper

typedef void (^CycleBlock)(void);

/// 同时可以持有 block 和 NSTimer 的探针类，用来观察环和 dealloc。
@interface CycleProbe : NSObject

@property (nonatomic, copy) NSString *name;
@property (nonatomic, copy, nullable) CycleBlock block;
@property (nonatomic, strong, nullable) NSTimer *timer;

- (instancetype)initWithName:(NSString *)name;
- (void)timerFired:(NSTimer *)timer;

@end

@implementation CycleProbe

- (instancetype)initWithName:(NSString *)name {
    self = [super init];
    if (self) {
        _name = [name copy];
    }
    return self;
}

- (void)timerFired:(NSTimer *)timer {
    LabLog(@"[CycleProbe timer] %@ 触发：RunLoop 仍持有 timer，timer 仍持有 target", self.name);
}

- (void)dealloc {
    // 正常断开环时这里会被调用。如果没断开，dealloc 不会发生。
    [self.timer invalidate];
    LabLog(@"[CycleProbe dealloc] %@（环已断开，对象释放）", self.name);
}

@end


@implementation RetainCycleDemo

+ (NSString *)demoTitle {
    return @"循环引用";
}

+ (NSString *)demoSummary {
    return @"block / NSTimer 的典型循环引用与 weak、invalidate 断环方式";
}

+ (void)runDemo {
    LabLog(@"\n================ RetainCycleDemo 开始 ================");
    [self demoBlockRetainCycle];
    [self demoWeakSelfBreakCycle];
    [self demoTimerRetainCycle];
    [self demoDelegateNote];
    LabLog(@"================ RetainCycleDemo 同步部分结束（NSTimer 稍后收尾） ================\n");
}

#pragma mark - 1. block 强引用 self

+ (void)demoBlockRetainCycle {
    LabLog(@"\n[1] block 强引用 self：形成 self -> block -> self 的环");

    CycleProbe *probe = [[CycleProbe alloc] initWithName:@"block 强引用 self"];
    __weak CycleProbe *weakProbe = probe;

    // 这个 block 默认强捕获局部变量 probe。
    // probe.block 又强持有这个 block，于是形成：probe -> block -> probe。
    // 这里故意制造一个环，因此用 pragma 抑制编译器的保留环警告。
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Warc-retain-cycles"
    probe.block = ^{
        LabLog(@"    block 执行，捕获到的 probe = %@", probe.name);
    };
#pragma clang diagnostic pop

    probe.block();

    // 外部局部变量断开后，环仍然存在，所以对象不会释放。
    probe = nil;
    LabLog(@"    局部强引用置 nil 后，weakProbe = %@（仍然存活，说明环还在）", weakProbe);

    // 通过 weakProbe 拿到对象，把 block 属性清空。
    // 这相当于断开 probe -> block 这一条边，环被打破，对象立刻释放。
    CycleProbe *breakProbe = weakProbe;
    breakProbe.block = nil;
    breakProbe = nil;

    LabLog(@"    清空 block 并释放临时强引用后，weakProbe = %@（已经释放）", weakProbe);
}

#pragma mark - 2. weakSelf 断环

+ (void)demoWeakSelfBreakCycle {
    LabLog(@"\n[2] weakSelf：block 只弱引用 self，不形成环");

    CycleProbe *probe = [[CycleProbe alloc] initWithName:@"weakSelf 对象"];
    __weak CycleProbe *weakProbe = probe;

    probe.block = ^{
        // 进入 block 后立刻提升为强引用，保证本次业务执行期间对象不会被释放。
        // 这个 strongSelf 只存在于 block 的这一次调用栈中，不会和对象形成环。
        __strong CycleProbe *strongSelf = weakProbe;
        if (!strongSelf) {
            LabLog(@"    weakSelf 已经为 nil，对象已释放，直接返回");
            return;
        }

        LabLog(@"    weakSelf 提升成功，业务访问：%@", strongSelf.name);
    };

    probe.block();

    // block 只捕获 weakProbe，所以局部强引用断开后对象能正常 dealloc。
    probe = nil;
    LabLog(@"    局部强引用置 nil 后，weakProbe = %@（已释放）", weakProbe);
}

#pragma mark - 3. NSTimer 循环引用

+ (void)demoTimerRetainCycle {
    LabLog(@"\n[3] NSTimer：RunLoop -> timer -> target，target 又强持有 timer");

    CycleProbe *probe = [[CycleProbe alloc] initWithName:@"NSTimer 对象"];
    __weak CycleProbe *weakProbe = probe;

    // scheduledTimerWithTimeInterval:target:... 会把 timer 加到当前 RunLoop 的
    // default mode，并且 timer 会强引用 target（这里是 probe）。
    // probe.timer 又强引用 timer，于是形成环：
    // RunLoop -> timer -> probe -> timer
    probe.timer = [NSTimer scheduledTimerWithTimeInterval:0.2
                                                   target:probe
                                                 selector:@selector(timerFired:)
                                                 userInfo:nil
                                                  repeats:YES];

    // 局部变量 probe 置 nil 后，对象仍然被 timer 强持有，不会释放。
    probe = nil;
    LabLog(@"    局部强引用置 nil 后，weakProbe = %@（RunLoop/timer 还持有 target）", weakProbe);

    // 0.7 秒后主动 invalidate，并断开 probe.timer 这条强引用。
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.7 * NSEC_PER_SEC)),
                   dispatch_get_main_queue(), ^{
        CycleProbe *strongProbe = weakProbe;
        if (!strongProbe) {
            LabLog(@"    timer 已经不存在，无法继续演示");
            return;
        }

        [strongProbe.timer invalidate];
        strongProbe.timer = nil;
        LabLog(@"    invalidate 并清空 timer 后，临时强引用还在：weakProbe = %@", weakProbe);

        // 临时强引用也释放后，对象执行 dealloc。
        strongProbe = nil;
        LabLog(@"    临时强引用释放后，weakProbe = %@（已释放）", weakProbe);
    });
}

#pragma mark - 4. delegate 说明

+ (void)demoDelegateNote {
    LabLog(@"\n[4] delegate 的常规写法：weak 属性");

    // 典型关系：
    // owner -> delegate（strong）会让 owner 延长 delegate 生命周期；
    // delegate 又强持有 owner 时，就会形成 owner <-> delegate 的环。
    // 因此 delegate 通常声明为 weak：
    //
    // @property (nonatomic, weak) id<SomeDelegate> delegate;
    //
    // 注意：weak delegate 要求 delegate 至少被其他对象强持有，否则会立刻释放。
    // 另外，调用代理方法前建议 respondsToSelector:，因为 @optional 方法可能未实现。
    LabLog(@"    delegate 通常用 weak；调用 @optional 方法前先 respondsToSelector:");
    LabLog(@"    本 Demo 的 block 和 NSTimer 已经分别展示了断环的两种典型方式");
}

@end
