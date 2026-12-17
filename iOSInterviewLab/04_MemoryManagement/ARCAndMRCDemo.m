#import "ARCAndMRCDemo.h"

/// 仅用于观察 ARC 下的创建、持有和释放时机。
@interface ARCLifetimeProbe : NSObject

@property (nonatomic, copy) NSString *name;

- (instancetype)initWithName:(NSString *)name;

@end

@implementation ARCLifetimeProbe

- (instancetype)initWithName:(NSString *)name {
    self = [super init];
    if (self) {
        _name = [name copy];
    }
    return self;
}

- (void)dealloc {
    NSLog(@"    [dealloc] %@", self.name);
}

@end

@implementation ARCAndMRCDemo

+ (NSString *)demoTitle {
    return @"ARC 引用计数与所有权";
}

+ (NSString *)demoSummary {
    return @"strong / weak / copy，观察 dealloc 与 weak 自动置 nil";
}

+ (void)runDemo {
    NSLog(@"ARC enabled: %@", __has_feature(objc_arc) ? @"YES" : @"NO");

    [self demoStrongOwnership];
    [self demoWeakOwnership];
    [self demoCopyOwnership];
    [self demoUnsafeOwnershipNote];

    NSLog(@"\n结论：ARC 在编译期插入引用计数管理代码；strong 决定生命周期，");
    NSLog(@"      weak 不持有对象，对象释放后由运行时自动置 nil。");
}

#pragma mark - ARC Examples

+ (void)demoStrongOwnership {
    NSLog(@"\n[1] strong：强引用决定对象生命周期");

    ARCLifetimeProbe *probe = [[ARCLifetimeProbe alloc] initWithName:@"strong 对象"];
    __weak ARCLifetimeProbe *weakProbe = probe;

    NSLog(@"    强引用存在 -> probe = %@", probe);
    NSLog(@"                  weakProbe = %@", weakProbe);

    probe = nil;

    NSLog(@"    强引用置 nil -> weakProbe = %@", weakProbe);
}

+ (void)demoWeakOwnership {
    NSLog(@"\n[2] weak：不持有对象，对象释放后自动置 nil");

    __weak ARCLifetimeProbe *weakProbe = nil;

    @autoreleasepool {
        ARCLifetimeProbe *probe = [[ARCLifetimeProbe alloc] initWithName:@"weak 对象"];
        weakProbe = probe;

        NSLog(@"    pool 内，强引用存在 -> weakProbe = %@", weakProbe);

        probe = nil;

        NSLog(@"    强引用置 nil -> weakProbe = %@", weakProbe);
    }

    NSLog(@"    pool 结束 -> weakProbe = %@", weakProbe);
}

+ (void)demoCopyOwnership {
    NSLog(@"\n[3] copy：防止外部可变对象修改内部状态");

    NSMutableString *externalString = [NSMutableString stringWithString:@"初始值"];
    ARCLifetimeProbe *probe = [[ARCLifetimeProbe alloc] initWithName:externalString];

    [externalString appendString:@"-外部修改"];

    NSLog(@"    外部 mutableString = %@", externalString);
    NSLog(@"    probe.name         = %@（copy 后不受外部修改影响）", probe.name);
}

+ (void)demoUnsafeOwnershipNote {
    NSLog(@"\n[4] assign / __unsafe_unretained");
    NSLog(@"    assign 常用于基本数据类型；用于对象时不持有、不自动置 nil。");
    NSLog(@"    对象释放后继续访问会成为悬垂指针，本 Demo 不故意制造这种未定义行为。");
}

@end
