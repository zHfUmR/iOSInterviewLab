//
//  MethodSwizzlingDemo.m
//  iOSInterviewLab
//
//  Method Swizzling 的本质：
//  在运行时交换两个 Method 的 IMP（实现指针），让某个 SEL 从此调用到另一个实现。
//  它不修改源码，也不修改方法名，只改变方法表里的映射关系。
//
//  关键点：
//  1. method_exchangeImplementations 交换的是两个 Method 的 IMP；
//  2. 交换后，原来的 SEL 会执行新的实现，新的 SEL 会执行原来的实现；
//  3. 为了保证调用原实现时不递归，通常给“新实现”换一个 selector 名；
//  4. 交换操作本身不是线程安全的，通常放在 +load 或 +initialize 中，
//     配合 dispatch_once 只执行一次；
//  5. +load 在类加载阶段执行，时机很早，但一个类可能有多个 category 都实现
//     +load，执行顺序不确定，所以不要依赖多个 swizzle 的先后顺序；
//  6. swizzling 会影响所有实例，尽量只用于统计、日志、兼容等明确场景，
//     并且要避免和第三方库重复 swizzle 同一方法。
//
//  下面为了在页面上能直接看到“交换前/交换后”，在 runDemo 里手动执行一次。
//  真正工程中的写法通常类似：
//
//  + (void)load {
//      static dispatch_once_t onceToken;
//      dispatch_once(&onceToken, ^{
//          [self swizzleClass:self
//              originalSelector:@selector(originalMethod)
//           replacementSelector:@selector(swizzled_originalMethod)];
//      });
//  }
//

#import "MethodSwizzlingDemo.h"
#import "../00_Support/LabLogCenter.h"
#import <objc/runtime.h>

#pragma mark - Helper

@interface SwizzleProbe : NSObject

- (NSString *)greeting;
- (NSString *)swizzled_greeting;

@end

@implementation SwizzleProbe

- (NSString *)greeting {
    // 原始实现。
    return @"原始实现";
}

- (NSString *)swizzled_greeting {
    // 交换完成后，selector swizzled_greeting 已经指向原来的 greeting 实现。
    // 因此下面这句会调用原始实现，不会递归调用自己。
    //
    // 注意：在交换之前不要调用 swizzled_greeting，
    // 因为交换前它仍然指向本方法，会再次调用自己，形成无限递归。
    NSString *originalResult = [self swizzled_greeting];
    return [NSString stringWithFormat:@"交换后的包装(%@)", originalResult];
}

@end


@implementation MethodSwizzlingDemo

+ (NSString *)demoTitle {
    return @"Method Swizzling";
}

+ (NSString *)demoSummary {
    return @"交换 IMP、+load 时机、为什么通常只在 +load 中做";
}

+ (void)runDemo {
    LabLog(@"\n================ MethodSwizzlingDemo 开始 ================");

    SwizzleProbe *probe = [[SwizzleProbe alloc] init];

    LabLog(@"\n[1] 交换之前");
    LabLog(@"    [probe greeting] = %@", [probe greeting]);
    LabLog(@"    此时直接调用 [probe swizzled_greeting] 会无限递归，所以这里不调用");

    LabLog(@"\n[2] 执行 method_exchangeImplementations");
    [self swizzleClass:[SwizzleProbe class]
      originalSelector:@selector(greeting)
   replacementSelector:@selector(swizzled_greeting)];

    // 交换后：
    // SEL greeting ---------> 原来 swizzled_greeting 的 IMP
    // SEL swizzled_greeting -> 原来 greeting 的 IMP
    //
    // 所以 [probe greeting] 进入 swizzled_greeting 实现，
    // 其中 [self swizzled_greeting] 又调用到原始 greeting 实现。
    LabLog(@"\n[3] 交换之后");
    LabLog(@"    [probe greeting]          = %@", [probe greeting]);
    LabLog(@"    [probe swizzled_greeting]  = %@", [probe swizzled_greeting]);

    LabLog(@"\n[4] 结论");
    LabLog(@"    SEL 名称没有变，变的是 SEL 在方法表里对应的 IMP；");
    LabLog(@"    swizzling 影响该类的所有实例，不只是当前 probe。");
    LabLog(@"    生产代码建议放在 +load 中并用 dispatch_once 保证只执行一次。");

    LabLog(@"================ MethodSwizzlingDemo 结束 ================\n");
}

#pragma mark - Swizzling

/// 一个相对稳妥的 swizzling 实现。
///
/// 为什么要先 class_addMethod？
/// 如果 originalSelector 是继承自父类的方法，直接交换可能会把父类的实现也换掉。
/// 先把 replacement 的 IMP 添加到当前类的 originalSelector 上，可以保证只影响当前类；
/// 如果当前类本来就有 originalSelector，class_addMethod 返回 NO，再走交换逻辑。
///
/// 注意：这里没有处理“重复 swizzle 同一个方法”的情况。
/// 真实项目中应结合业务设计唯一标识，避免多个库反复交换同一 selector。
+ (void)swizzleClass:(Class)cls
    originalSelector:(SEL)originalSelector
 replacementSelector:(SEL)replacementSelector {
    Method originalMethod = class_getInstanceMethod(cls, originalSelector);
    Method replacementMethod = class_getInstanceMethod(cls, replacementSelector);

    if (originalMethod == NULL || replacementMethod == NULL) {
        LabLog(@"    swizzle 失败：originalMethod=%p replacementMethod=%p",
              originalMethod, replacementMethod);
        return;
    }

    BOOL didAddMethod = class_addMethod(cls,
                                        originalSelector,
                                        method_getImplementation(replacementMethod),
                                        method_getTypeEncoding(replacementMethod));

    if (didAddMethod) {
        // 说明 originalSelector 来自父类，当前类原先没有自己的实现。
        class_replaceMethod(cls,
                            replacementSelector,
                            method_getImplementation(originalMethod),
                            method_getTypeEncoding(originalMethod));
        LabLog(@"    originalSelector 来自父类，已为当前类添加独立实现");
    } else {
        // 两个方法都在当前类中，直接交换 IMP。
        method_exchangeImplementations(originalMethod, replacementMethod);
        LabLog(@"    method_exchangeImplementations 执行完成");
    }
}

@end
