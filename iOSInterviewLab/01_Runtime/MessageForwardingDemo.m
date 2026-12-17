//
//  MessageForwardingDemo.m
//  iOSInterviewLab
//
//  一次普通消息发送大致会经历：
//  1. objc_msgSend 查找方法缓存和方法列表；
//  2. 找不到实例方法时，进入动态方法解析：
//     + (BOOL)resolveInstanceMethod:(SEL)sel
//     或类方法的 + (BOOL)resolveClassMethod:(SEL)sel；
//  3. 动态解析仍失败，进入快速转发：
//     - (id)forwardingTargetForSelector:(SEL)aSelector
//     返回一个能处理该 selector 的对象，Runtime 会把消息转发给它；
//  4. 快速转发返回 nil，进入完整转发：
//     - (NSMethodSignature *)methodSignatureForSelector:
//     拿到方法签名后创建 NSInvocation，再调用：
//     - (void)forwardInvocation:(NSInvocation *)invocation
//  5. 如果完整转发也没有处理，最终会走 doesNotRecognizeSelector:，
//     默认表现是抛出 unrecognized selector 异常。
//
//  这三个 Demo 分别只触发一种方式：
//  - dynamicTask -> 动态方法解析；
//  - fastTask    -> 快速转发；
//  - fullTask    -> 完整转发。
//
//  注意：
//  这里用 performSelector 是为了避免在编译期声明不存在的方法。
//  生产代码中应尽量使用明确的协议/接口；performSelector 的参数和返回值
//  在编译期检查较弱，ARC 下还可能产生所有权警告。
//

#import "MessageForwardingDemo.h"
#import "../00_Support/LabLogCenter.h"
#import <objc/runtime.h>

#pragma mark - Receiver

/// 最终真正处理消息的对象。
@interface ForwardingReceiver : NSObject

- (void)fastTask;
- (void)fullTask;

@end

@implementation ForwardingReceiver

- (void)fastTask {
    LabLog(@"    最终由 ForwardingReceiver 执行 -fastTask");
}

- (void)fullTask {
    LabLog(@"    最终由 ForwardingReceiver 执行 -fullTask");
}

@end

#pragma mark - 1. Dynamic Method Resolution

/// 动态添加的 C 函数实现。
/// 参数必须是 (id self, SEL _cmd, ...)，与 Objective-C 方法调用约定保持一致。
static void DynamicTaskIMP(id self, SEL _cmd) {
    LabLog(@"    动态添加的 IMP 被调用：-[%s %s]",
          class_getName([self class]), sel_getName(_cmd));
}

@interface ForwardingDynamicProbe : NSObject
@end

@implementation ForwardingDynamicProbe

+ (BOOL)resolveInstanceMethod:(SEL)sel {
    // 消息发送在类对象的方法列表中找不到 dynamicTask 时，
    // Runtime 会调用这个方法，给类一次动态补方法的机会。
    if (sel == NSSelectorFromString(@"dynamicTask")) {
        BOOL added = class_addMethod(self,
                                     sel,
                                     (IMP)DynamicTaskIMP,
                                     "v@:");
        LabLog(@"    resolveInstanceMethod: 收到 %@，class_addMethod 结果=%s",
              NSStringFromSelector(sel), added ? "YES" : "NO");
        return added;
    }

    return [super resolveInstanceMethod:sel];
}

@end

#pragma mark - 2 & 3. Fast / Full Forwarding

typedef NS_ENUM(NSInteger, ForwardingProxyMode) {
    ForwardingProxyModeFast,
    ForwardingProxyModeFull,
};

@interface ForwardingProxyProbe : NSObject

@property (nonatomic, assign) ForwardingProxyMode mode;
@property (nonatomic, strong) ForwardingReceiver *receiver;

@end

@implementation ForwardingProxyProbe

- (instancetype)init {
    self = [super init];
    if (self) {
        _receiver = [[ForwardingReceiver alloc] init];
    }
    return self;
}

- (id)forwardingTargetForSelector:(SEL)aSelector {
    // 快速转发：直接返回一个能处理 aSelector 的对象。
    // 这里只处理 fastTask，避免把 fullTask 也提前转发掉。
    if (self.mode == ForwardingProxyModeFast &&
        aSelector == NSSelectorFromString(@"fastTask")) {
        LabLog(@"    forwardingTargetForSelector: 把 %@ 转发给 receiver",
              NSStringFromSelector(aSelector));
        return self.receiver;
    }

    return [super forwardingTargetForSelector:aSelector];
}

- (NSMethodSignature *)methodSignatureForSelector:(SEL)aSelector {
    // 完整转发第一步：告诉 Runtime 这个方法调用应该是什么签名。
    // 只有返回了非 nil 的签名，Runtime 才会创建 NSInvocation 并调用
    // forwardInvocation:。
    if (self.mode == ForwardingProxyModeFull &&
        aSelector == NSSelectorFromString(@"fullTask")) {
        LabLog(@"    methodSignatureForSelector: 为 %@ 返回 v@: 签名",
              NSStringFromSelector(aSelector));
        return [NSMethodSignature signatureWithObjCTypes:"v@:"];
    }

    return [super methodSignatureForSelector:aSelector];
}

- (void)forwardInvocation:(NSInvocation *)anInvocation {
    // 完整转发第二步：拿到封装好的 NSInvocation。
    // 这里可以：
    // - 转发给多个对象；
    // - 修改参数或返回值；
    // - 记录日志后决定是否继续转发；
    // - 甚至完全吞掉这个调用。
    if (self.mode == ForwardingProxyModeFull &&
        anInvocation.selector == NSSelectorFromString(@"fullTask")) {
        LabLog(@"    forwardInvocation: 收到 %@，转发给 receiver",
              NSStringFromSelector(anInvocation.selector));

        [anInvocation invokeWithTarget:self.receiver];
        return;
    }

    [super forwardInvocation:anInvocation];
}

@end

#pragma mark - Helper Function

/// 用 performSelector 调用编译期未声明的方法，触发消息转发流程。
/// 这里方法没有参数且返回 void，所以只处理最简单的情况。
static void LabSendNoArgumentMessage(id target, NSString *selectorName) {
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Warc-performSelector-leaks"
    [target performSelector:NSSelectorFromString(selectorName)];
#pragma clang diagnostic pop
}


@implementation MessageForwardingDemo

+ (NSString *)demoTitle {
    return @"消息发送与转发";
}

+ (NSString *)demoSummary {
    return @"objc_msgSend、动态方法解析、快速转发、完整转发";
}

+ (void)runDemo {
    LabLog(@"\n================ MessageForwardingDemo 开始 ================");

    // 1. 动态方法解析。
    // ForwardingDynamicProbe 没有实现 dynamicTask。
    // 调用时进入 resolveInstanceMethod:，动态添加 IMP 后重新查找并执行。
    LabLog(@"\n[1] 动态方法解析：resolveInstanceMethod:");
    ForwardingDynamicProbe *dynamicProbe = [[ForwardingDynamicProbe alloc] init];
    LabSendNoArgumentMessage(dynamicProbe, @"dynamicTask");

    // 2. 快速转发。
    // ForwardingFastProbe 没有实现 fastTask，也没有动态补方法。
    // 调用时 forwardingTargetForSelector: 返回 receiver，Runtime 把消息直接发给 receiver。
    LabLog(@"\n[2] 快速转发：forwardingTargetForSelector:");
    ForwardingProxyProbe *fastProbe = [[ForwardingProxyProbe alloc] init];
    fastProbe.mode = ForwardingProxyModeFast;
    LabSendNoArgumentMessage(fastProbe, @"fastTask");

    // 3. 完整转发。
    // forwardingTargetForSelector: 返回 nil；
    // methodSignatureForSelector: 返回签名；
    // Runtime 创建 NSInvocation，进入 forwardInvocation:；
    // 最后把 invocation 转给 receiver。
    LabLog(@"\n[3] 完整转发：methodSignatureForSelector: + forwardInvocation:");
    ForwardingProxyProbe *fullProbe = [[ForwardingProxyProbe alloc] init];
    fullProbe.mode = ForwardingProxyModeFull;
    LabSendNoArgumentMessage(fullProbe, @"fullTask");

    LabLog(@"\n[4] 结论");
    LabLog(@"    查找链：方法列表 -> 动态解析 -> 快速转发 -> 完整转发 -> 报错");
    LabLog(@"    快速转发实现简单、开销小；完整转发更灵活，可以处理多对象和参数修改。");

    LabLog(@"================ MessageForwardingDemo 结束 ================\n");
}

@end
