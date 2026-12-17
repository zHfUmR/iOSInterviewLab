//
//  WeakDemo.m
//  iOSInterviewLab
//
//  weak 的核心结论：
//  1. weak 不增加引用计数，不会延长对象生命周期。
//  2. 当对象最后一个强引用断开、引用计数归零时，对象执行 dealloc。
//  3. Runtime 会在对象释放时，把指向它的 weak 指针自动置为 nil。
//  4. weak 指针的读写由 Runtime 保证原子性，但“读取后使用”仍然要自己处理
//     对象可能在中途释放的问题，常见做法是立即转成 __strong 局部变量。
//
//  weak 为什么能自动置 nil：
//  Runtime 维护一张弱引用表（weak table），本质上是“对象地址 -> weak 指针数组”
//  的映射。对象注册 weak 引用时登记，对象释放时遍历这些 weak 指针并置 nil，
//  所以之后访问 weak 得到的是 nil，而不是悬垂指针。
//
//  注意：
//  __unsafe_unretained 不持有对象，也不会自动置 nil。对象释放后继续访问它
//  会产生悬垂指针，属于未定义行为。本 Demo 只演示语法和风险，不真的解引用它。
//

#import "WeakDemo.h"
#import "../00_Support/LabLogCenter.h"

#pragma mark - Helper

/// 仅用于观察 weak 自动置 nil 和 dealloc 时机。
@interface WeakProbe : NSObject

@property (nonatomic, copy) NSString *name;

- (instancetype)initWithName:(NSString *)name;

@end

@implementation WeakProbe

- (instancetype)initWithName:(NSString *)name {
    self = [super init];
    if (self) {
        _name = [name copy];
    }
    return self;
}

- (void)dealloc {
    LabLog(@"[WeakProbe dealloc] %@", self.name);
}

@end


@implementation WeakDemo

+ (NSString *)demoTitle {
    return @"weak 与 __weak";
}

+ (NSString *)demoSummary {
    return @"弱引用表、对象释放后自动置 nil、weak 与 unsafe_unretained 对比";
}

+ (void)runDemo {
    LabLog(@"\n================ WeakDemo 开始 ================");
    [self demoWeakAutoNil];
    [self demoMultipleWeakReferences];
    [self demoWeakCaptureInBlock];
    [self demoUnsafeUnretainedNote];
    LabLog(@"================ WeakDemo 结束 ================\n");
}

#pragma mark - 1. weak 自动置 nil

+ (void)demoWeakAutoNil {
    LabLog(@"\n[1] weak 不持有对象：强引用断开后，weak 自动变成 nil");

    __weak WeakProbe *weakProbe = nil;

    WeakProbe *strongProbe = [[WeakProbe alloc] initWithName:@"weak 自动置 nil 对象"];
    weakProbe = strongProbe;

    LabLog(@"    强引用存在：strongProbe = %@", strongProbe);
    LabLog(@"                  weakProbe   = %@", weakProbe);

    // 这是关键动作：strongProbe 是最后一个强引用。
    // 置 nil 后引用计数归零，对象立刻 dealloc，weakProbe 被 Runtime 置 nil。
    strongProbe = nil;

    LabLog(@"    强引用置 nil：weakProbe   = %@", weakProbe);
}

#pragma mark - 2. 多个 weak 引用

+ (void)demoMultipleWeakReferences {
    LabLog(@"\n[2] 多个 weak 引用指向同一个对象：对象释放时全部自动置 nil");

    WeakProbe *strongProbe = [[WeakProbe alloc] initWithName:@"多个 weak 共享的对象"];

    __weak WeakProbe *weak1 = strongProbe;
    __weak WeakProbe *weak2 = strongProbe;

    LabLog(@"    对象存活：weak1 = %@, weak2 = %@", weak1, weak2);

    // weak1/weak2 都登记在这张 weak table 中，但没有增加引用计数。
    // 释放 strongProbe 后，两个 weak 都会被置 nil。
    strongProbe = nil;

    LabLog(@"    对象释放：weak1 = %@, weak2 = %@", weak1, weak2);
}

#pragma mark - 3. block 中的 weak

+ (void)demoWeakCaptureInBlock {
    LabLog(@"\n[3] block 捕获 weak 变量：避免 block 与对象互相强引用");

    WeakProbe *strongProbe = [[WeakProbe alloc] initWithName:@"block 捕获的对象"];
    __weak WeakProbe *weakProbe = strongProbe;

    // block 捕获的是 weakProbe 这个弱引用，不会强持有对象。
    // 所以即使把 block 保存到对象自身，也不会形成“对象 -> block -> 对象”的环。
    void (^block)(void) = ^{
        LabLog(@"    block 内读取 weakProbe = %@", weakProbe);

        // 如果业务需要在 block 内多次访问对象，先把 weak 提升为强引用。
        // 这个强引用只在当前 block 的一次执行期间有效，离开作用域就释放。
        __strong WeakProbe *strongInBlock = weakProbe;
        if (strongInBlock) {
            LabLog(@"    block 内临时提升为强引用：%@", strongInBlock.name);
        } else {
            LabLog(@"    block 执行时对象已经释放");
        }
    };

    block();

    // 断开外部强引用：block 本身没有强持有对象，所以这里会触发 dealloc。
    strongProbe = nil;

    LabLog(@"    外部强引用断开后，block 再执行：");
    block();

    // 注意：block 变量本身仍然存在，但 weakProbe 已经是 nil。
    // 这也是为什么 weakSelf 进入 block 后通常要 strongSelf 判空，防止执行途中对象释放。
}

#pragma mark - 4. unsafe_unretained

+ (void)demoUnsafeUnretainedNote {
    LabLog(@"\n[4] __unsafe_unretained：不持有、不自动置 nil");

    WeakProbe *strongProbe = [[WeakProbe alloc] initWithName:@"unsafe_unretained 对象"];
    __unsafe_unretained WeakProbe *unsafeProbe = strongProbe;

    LabLog(@"    对象存活时 unsafeProbe = %@", unsafeProbe);

    // 这里主动把 unsafeProbe 清空，避免对象释放后再访问它。
    // 如果保留这个指针并访问，它就会变成悬垂指针，可能崩溃或读到脏内存。
    unsafeProbe = nil;
    strongProbe = nil;

    LabLog(@"    已先清空 unsafeProbe 再释放对象，避免悬垂指针访问");
}

@end
