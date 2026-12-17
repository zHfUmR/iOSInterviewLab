//
//  SwiftHomeViewController.m
//  iOSInterviewLab
//
//  Swift Tab：对应题库第 10 章“Swift 与 SwiftUI”，Q162–Q178 共 17 题。
//  先完成题目索引和模块划分，后续逐题补实现。
//

#import "SwiftHomeViewController.h"
#import "../00_Support/LabDemoItem.h"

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
            [LabDemoItem itemWithTitle:@"值类型、引用类型与写时复制"
                               summary:@"struct / class、COW 与值语义"
                    questionReferences:@"Q162"],
            [LabDemoItem itemWithTitle:@"Optional 本质与解包"
                               summary:@"Optional 枚举、if let / guard let、?? 与强制解包"
                    questionReferences:@"Q163"],
            [LabDemoItem itemWithTitle:@"weak 与 unowned"
                               summary:@"自动置 nil、非可选引用、生命周期和崩溃风险"
                    questionReferences:@"Q167"],
        ]],

        [LabSection sectionWithTitle:@"协议、闭包与混编"
                               items:@[
            [LabDemoItem itemWithTitle:@"面向协议编程与协议扩展"
                               summary:@"协议组合、默认实现、动态派发与 PAT"
                    questionReferences:@"Q164"],
            [LabDemoItem itemWithTitle:@"闭包捕获、@escaping 与循环引用"
                               summary:@"值捕获、引用捕获、non-escaping 与 weak self"
                    questionReferences:@"Q165"],
            [LabDemoItem itemWithTitle:@"Swift 与 Objective-C 混编"
                               summary:@"@objc、桥接头、KVO 失效与 @objc dynamic"
                    questionReferences:@"Q168"],
            [LabDemoItem itemWithTitle:@"混编的坑、包体积与性能"
                               summary:@"泛型桥接、符号冲突、动态派发和运行时库"
                    questionReferences:@"Q178"],
        ]],

        [LabSection sectionWithTitle:@"Swift 并发"
                               items:@[
            [LabDemoItem itemWithTitle:@"async/await 与 Actor"
                               summary:@"挂起点、状态机、actor 隔离与任务调度"
                    questionReferences:@"Q166"],
            [LabDemoItem itemWithTitle:@"async/await 底层与执行线程"
                               summary:@"续体、不绑定线程、@MainActor 与协作式取消"
                    questionReferences:@"Q175"],
            [LabDemoItem itemWithTitle:@"Actor、@MainActor、Sendable"
                               summary:@"数据竞争、跨 actor 访问与编译期隔离"
                    questionReferences:@"Q176"],
            [LabDemoItem itemWithTitle:@"TaskGroup、async let 与取消传播"
                               summary:@"结构化并发、并发限制与 Task.isCancelled"
                    questionReferences:@"Q177"],
        ]],

        [LabSection sectionWithTitle:@"SwiftUI 状态与渲染"
                               items:@[
            [LabDemoItem itemWithTitle:@"@State / @StateObject / @ObservedObject / @EnvironmentObject"
                               summary:@"谁持有、谁创建、跨层级共享与状态丢失"
                    questionReferences:@"Q169"],
            [LabDemoItem itemWithTitle:@"View body 重算与优化"
                               summary:@"struct View、EquatableView、AnyView 与拆小 View"
                    questionReferences:@"Q170"],
            [LabDemoItem itemWithTitle:@"List / ForEach 性能与稳定 id"
                               summary:@"Identifiable、id: \\.self、LazyVStack 与行内同步加载"
                    questionReferences:@"Q171"],
        ]],

        [LabSection sectionWithTitle:@"SwiftUI 布局、导航与互嵌"
                               items:@[
            [LabDemoItem itemWithTitle:@"SwiftUI 布局：父提建议、子定尺寸"
                               summary:@"VStack / HStack / ZStack、Spacer 与 GeometryReader"
                    questionReferences:@"Q172"],
            [LabDemoItem itemWithTitle:@"SwiftUI 与 UIKit 互嵌"
                               summary:@"UIHostingController、UIViewRepresentable、Coordinator"
                    questionReferences:@"Q173"],
            [LabDemoItem itemWithTitle:@"SwiftUI 导航：NavigationStack / Path"
                               summary:@"NavigationPath、navigationDestination 与 dismiss"
                    questionReferences:@"Q174"],
        ]],
    ];
}

@end
