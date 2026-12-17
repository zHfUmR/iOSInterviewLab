//
//  SwiftHomeViewController.m
//  iOSInterviewLab
//
//  Swift Tab：对应题库第 10 章“Swift 与 SwiftUI”，Q162–Q178 共 17 题。
//  所有示例均已使用 Swift / SwiftUI 实现。
//

#import "SwiftHomeViewController.h"
#import "../00_Support/LabDemoItem.h"
// Swift 类通过 Xcode 生成的 -Swift.h 暴露给 Objective-C。
#import "iOSInterviewLab-Swift.h"

@implementation SwiftHomeViewController

- (NSString *)pageTitle {
    return @"Swift";
}

- (NSString *)pageSubtitle {
    return @"语言基础 · 并发 · SwiftUI · Objective-C 混编";
}

- (NSArray<LabSection *> *)makeSections {
    return @[
        [LabSection sectionWithTitle:@"Swift 类型与内存"
                               items:@[
            [LabDemoItem itemWithDemoClass:[SwiftValueSemanticsDemo class]
                        questionReferences:@"Q162"],
            [LabDemoItem itemWithDemoClass:[SwiftOptionalDemo class]
                        questionReferences:@"Q163"],
            [LabDemoItem itemWithDemoClass:[SwiftWeakUnownedDemo class]
                        questionReferences:@"Q167"],
        ]],

        [LabSection sectionWithTitle:@"协议、闭包与混编"
                               items:@[
            [LabDemoItem itemWithDemoClass:[SwiftProtocolDemo class]
                        questionReferences:@"Q164"],
            [LabDemoItem itemWithDemoClass:[SwiftClosureCaptureDemo class]
                        questionReferences:@"Q165"],
            [LabDemoItem itemWithDemoClass:[SwiftObjCInteropDemo class]
                        questionReferences:@"Q168"],
            [LabDemoItem itemWithDemoClass:[SwiftInteropCostDemo class]
                        questionReferences:@"Q178"],
        ]],

        [LabSection sectionWithTitle:@"Swift 并发"
                               items:@[
            [LabDemoItem itemWithDemoClass:[SwiftAsyncActorDemo class]
                        questionReferences:@"Q166"],
            [LabDemoItem itemWithDemoClass:[SwiftAsyncRuntimeDemo class]
                        questionReferences:@"Q175"],
            [LabDemoItem itemWithDemoClass:[SwiftActorSendableDemo class]
                        questionReferences:@"Q176"],
            [LabDemoItem itemWithDemoClass:[SwiftStructuredConcurrencyDemo class]
                        questionReferences:@"Q177"],
        ]],

        [LabSection sectionWithTitle:@"SwiftUI 状态与渲染"
                               items:@[
            [LabDemoItem itemWithDemoClass:[SwiftUIStateDemo class]
                        questionReferences:@"Q169"],
            [LabDemoItem itemWithDemoClass:[SwiftUIBodyDemo class]
                        questionReferences:@"Q170"],
            [LabDemoItem itemWithDemoClass:[SwiftUIListDemo class]
                        questionReferences:@"Q171"],
        ]],

        [LabSection sectionWithTitle:@"SwiftUI 布局、导航与互嵌"
                               items:@[
            [LabDemoItem itemWithDemoClass:[SwiftUILayoutDemo class]
                        questionReferences:@"Q172"],
            [LabDemoItem itemWithDemoClass:[SwiftUIUIKitInteropDemo class]
                        questionReferences:@"Q173"],
            [LabDemoItem itemWithDemoClass:[SwiftUINavigationDemo class]
                        questionReferences:@"Q174"],
        ]],
    ];
}

@end
