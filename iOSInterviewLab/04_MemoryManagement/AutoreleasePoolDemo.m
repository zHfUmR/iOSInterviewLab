//
//  AutoreleasePoolDemo.m
//  iOSInterviewLab
//
//  ARC 下不需要手写 retain/release/autorelease，但 AutoreleasePool 依然存在：
//  - ARC 只负责在编译期插入引用计数管理代码；
//  - 对于返回 +0 对象的方法（方法名不是 alloc/new/copy/mutableCopy 开头），
//    对象仍然可能被放进当前的 AutoreleasePool，由 Pool 延迟释放；
//  - @autoreleasepool 是显式创建一个 Pool，离开代码块时 drain。
//
//  典型场景：
//  1. 循环中产生大量临时对象，放在 @autoreleasepool 里及时释放，降低内存峰值。
//  2. 后台线程没有主线程 RunLoop 自动管理的 Pool，需要自己包 @autoreleasepool。
//  3. 嵌套 Pool 时，内部 Pool 先 drain，外部 Pool 后 drain。
//
//  注意：
//  强引用变量离开作用域时由 ARC 释放，这和 Pool drain 不是同一件事。
//  下面第一个 Demo 观察的是“作用域边界 + Pool 边界”重合时的释放顺序；
//  第二个 Demo 观察一个返回 +0 对象的临时数组在 Pool drain 时释放。
//

#import "AutoreleasePoolDemo.h"
#import "../00_Support/LabLogCenter.h"

#pragma mark - Helper

@interface PoolProbe : NSObject

@property (nonatomic, copy) NSString *name;

- (instancetype)initWithName:(NSString *)name;

@end

@implementation PoolProbe

- (instancetype)initWithName:(NSString *)name {
    self = [super init];
    if (self) {
        _name = [name copy];
    }
    return self;
}

- (void)dealloc {
    LabLog(@"[PoolProbe dealloc] %@", self.name);
}

@end

/// 方法名不是 alloc / new / copy / mutableCopy 开头，按 Cocoa 命名约定返回 +0 对象。
/// MRC 下这里需要 autorelease；ARC 下由编译器处理返回值的所有权。
/// 调用方如果没有强引用它，它会由当前 AutoreleasePool 持有到 drain。
static NSMutableArray *CreateAutoreleasedArray(void) {
    return [NSMutableArray arrayWithObject:@"autoreleased 临时对象"];
}


@implementation AutoreleasePoolDemo

+ (NSString *)demoTitle {
    return @"AutoreleasePool";
}

+ (NSString *)demoSummary {
    return @"嵌套 Pool、+0 临时对象、主线程 RunLoop 与 Pool 的关系";
}

+ (void)runDemo {
    LabLog(@"\n================ AutoreleasePoolDemo 开始 ================");
    [self demoNestedPools];
    [self demoAutoreleasedObjectWithPool];
    [self demoMainThreadNote];
    LabLog(@"================ AutoreleasePoolDemo 结束 ================\n");
}

#pragma mark - 1. 嵌套 Pool

+ (void)demoNestedPools {
    LabLog(@"\n[1] 嵌套 @autoreleasepool：内层先 drain，外层后 drain");

    __weak PoolProbe *outerWeak = nil;
    __weak PoolProbe *innerWeak = nil;

    @autoreleasepool {
        PoolProbe *outerProbe = [[PoolProbe alloc] initWithName:@"外层 Pool 对象"];
        outerWeak = outerProbe;

        LabLog(@"    进入外层 Pool：outerProbe = %@", outerProbe);

        @autoreleasepool {
            PoolProbe *innerProbe = [[PoolProbe alloc] initWithName:@"内层 Pool 对象"];
            innerWeak = innerProbe;

            LabLog(@"    进入内层 Pool：innerProbe = %@", innerProbe);

            // innerProbe 是强引用局部变量，离开内层代码块时 ARC 释放它；
            // 内层 @autoreleasepool 同时 drain 内层的临时对象。
        }

        // 内层 Pool 已经 drain，innerWeak 应该为 nil。
        LabLog(@"    内层 Pool 结束：innerWeak = %@", innerWeak);
        LabLog(@"    外层 Pool 内：outerWeak = %@", outerWeak);
    }

    // 外层 Pool drain，outerProbe 已离开作用域，outerWeak 为 nil。
    LabLog(@"    外层 Pool 结束：outerWeak = %@", outerWeak);
}

#pragma mark - 2. +0 临时对象与 Pool

+ (void)demoAutoreleasedObjectWithPool {
    LabLog(@"\n[2] 返回 +0 的临时对象：由当前 AutoreleasePool 延迟释放");

    __weak NSMutableArray *weakArray = nil;

    @autoreleasepool {
        // CreateAutoreleasedArray 返回 +0 对象。
        // 这里只保存到 weakArray，没有强引用变量，所以它由当前 Pool 管生命周期。
        weakArray = CreateAutoreleasedArray();

        LabLog(@"    Pool 内：weakArray = %@", weakArray);
    }

    // Pool drain 后，临时数组释放，weakArray 自动变成 nil。
    LabLog(@"    Pool 结束：weakArray = %@", weakArray);
}

#pragma mark - 3. 主线程 RunLoop 说明

+ (void)demoMainThreadNote {
    LabLog(@"\n[3] 主线程 RunLoop 与 AutoreleasePool");

    // 主线程每个事件循环中，UIKit 会在事件处理前后管理 AutoreleasePool。
    // 当 RunLoop 准备休眠时，会 drain 一批临时对象。
    // 所以主线程通常不需要为每个按钮点击手写 @autoreleasepool；
    // 但在一个循环里产生大量临时对象，或者自己创建后台线程时，
    // 仍然建议显式使用 @autoreleasepool 控制内存峰值。
    //
    // main.m 中的 @autoreleasepool 包住的是 UIApplicationMain，
    // 它不等于 UI 事件循环每一次迭代的 Pool。
    LabLog(@"    主线程事件循环会周期性 drain Pool；循环/后台线程建议手动包 @autoreleasepool");
    LabLog(@"    main.m 里包住 UIApplicationMain 的 Pool 不是每次事件循环的 Pool");
}

@end
