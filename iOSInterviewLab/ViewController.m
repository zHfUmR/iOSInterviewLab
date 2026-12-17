//
//  ViewController.m
//  iOSInterviewLab
//
//  基础 Tab：只放已经实现的底层基础实验。
//  UI / 生命周期相关实验已经移到 UI Tab；进阶与 Swift 模块在各自 Tab 中。
//

#import "ViewController.h"
#import "00_Support/LabDemoItem.h"

#import "04_MemoryManagement/ARCAndMRCDemo.h"
#import "04_MemoryManagement/WeakDemo.h"
#import "04_MemoryManagement/RetainCycleDemo.h"
#import "04_MemoryManagement/AutoreleasePoolDemo.h"

#import "01_Runtime/RuntimeClassDemo.h"
#import "01_Runtime/MethodSwizzlingDemo.h"
#import "01_Runtime/MessageForwardingDemo.h"

#import "02_RunLoop/RunLoopObserverDemo.h"
#import "02_RunLoop/TimerDemo.h"
#import "02_RunLoop/ThreadKeepAliveDemo.h"

#import "03_Multithreading/GCDDemo.h"
#import "03_Multithreading/NSOperationDemo.h"
#import "03_Multithreading/ThreadSafetyDemo.h"
#import "03_Multithreading/LockDemo.h"

@implementation ViewController

#pragma mark - LabListViewController

- (NSString *)pageTitle {
    return @"iOS 底层原理实验室";
}

- (NSString *)pageSubtitle {
    return @"基础 · 内存管理 · Runtime · RunLoop · 多线程";
}

- (NSArray<LabSection *> *)makeSections {
    return @[
        [LabSection sectionWithTitle:@"内存管理 · 建议先学"
                               items:@[
            [LabDemoItem itemWithDemoClass:[ARCAndMRCDemo class]
                        questionReferences:@"Q115 / Q119 / Q125"],
            [LabDemoItem itemWithDemoClass:[WeakDemo class]
                        questionReferences:@"Q119 / Q159"],
            [LabDemoItem itemWithDemoClass:[RetainCycleDemo class]
                        questionReferences:@"Q115 / Q124"],
            [LabDemoItem itemWithDemoClass:[AutoreleasePoolDemo class]
                        questionReferences:@"Q120 / Q161 / Q326"],
        ]],

        [LabSection sectionWithTitle:@"Runtime"
                               items:@[
            [LabDemoItem itemWithDemoClass:[RuntimeClassDemo class]
                        questionReferences:@"Q116 / Q323"],
            [LabDemoItem itemWithDemoClass:[MethodSwizzlingDemo class]
                        questionReferences:@"Q116 / Q130"],
            [LabDemoItem itemWithDemoClass:[MessageForwardingDemo class]
                        questionReferences:@"Q116"],
        ]],

        [LabSection sectionWithTitle:@"RunLoop"
                               items:@[
            [LabDemoItem itemWithDemoClass:[RunLoopObserverDemo class]
                        questionReferences:@"Q117 / Q140 / Q154"],
            [LabDemoItem itemWithDemoClass:[TimerDemo class]
                        questionReferences:@"Q154"],
            [LabDemoItem itemWithDemoClass:[ThreadKeepAliveDemo class]
                        questionReferences:@"Q117 / Q154"],
        ]],

        [LabSection sectionWithTitle:@"多线程"
                               items:@[
            [LabDemoItem itemWithDemoClass:[GCDDemo class]
                        questionReferences:@"Q121-Q123 / Q327-Q328 / Q363-Q364"],
            [LabDemoItem itemWithDemoClass:[NSOperationDemo class]
                        questionReferences:@"Q131 / Q366"],
            [LabDemoItem itemWithDemoClass:[ThreadSafetyDemo class]
                        questionReferences:@"Q143-Q144 / Q365"],
            [LabDemoItem itemWithDemoClass:[LockDemo class]
                        questionReferences:@"Q132"],
        ]],
    ];
}

@end
