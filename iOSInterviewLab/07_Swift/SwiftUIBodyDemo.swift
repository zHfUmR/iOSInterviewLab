//
//  SwiftUIBodyDemo.swift
//  iOSInterviewLab
//
//  View body 重算、EquatableView 与 AnyView。
//
//  面试名词：
//  - body：View 的派生描述，不是视图对象本身；SwiftUI 根据 body 结果做 diff。
//  - View identity：SwiftUI 识别“同一个 View”的身份，影响状态保持和 diff。
//  - EquatableView：通过 Equatable 比较输入，输入相等时可跳过 body 计算。
//  - AnyView：类型擦除容器，会丢失具体类型信息，可能增加 diff 成本。
//
//  高频追问与简答：
//  1. body 会被调用几次？
//     答：不保证；状态、环境、布局、渲染等变化都可能触发，且可能比预期更多。
//  2. 为什么子 View 会跟着重算？
//     答：父 body 重建后，SwiftUI 按 identity 和输入判断是否更新；普通子 View 输入变化或未做相等比较时会重算。
//  3. 如何减少重算？
//     答：拆小 View、只传必要值、使用 EquatableView/Equatable、避免 AnyView、避免在 body 中做耗时操作。
//  4. 可以在 body 里写副作用吗？
//     答：不建议；body 应尽量接近纯函数，网络/数据库/大量日志应放到 action、task、onAppear 等位置。
//

import SwiftUI

@MainActor
private struct SwiftUIBodyChildView: View {
    let value: Int

    var body: some View {
        // 仅为观察 body 调用次数而写日志；生产代码不要在 body 中写副作用。
        let _ = LLog("    [Child] body 计算，value=\(value)")
        Text("普通子 View：\(value)")
    }
}

private struct SwiftUIBodyStaticChildView: View, Equatable {
    let value: Int

    static func == (lhs: SwiftUIBodyStaticChildView, rhs: SwiftUIBodyStaticChildView) -> Bool {
        lhs.value == rhs.value
    }

    var body: some View {
        // EquatableView 会先比较包装内容的 ==；输入相等时可跳过子 View body。
        let _ = LLog("    [StaticChild] body 计算，value=\(value)")
        Text("EquatableView 子 View：\(value)")
    }
}

@MainActor
private struct SwiftUIBodyDemoView: View {
    @State private var count = 0
    @State private var unrelatedToggle = false

    var body: some View {
        // 父 View 的 body 会随着任意相关 @State 变化重新计算。
        let _ = LLog("SwiftUIBodyDemoView body 计算，count=\(count)，unrelatedToggle=\(unrelatedToggle)")

        ScrollView {
            VStack(spacing: 14) {
                Text("View body 重算与优化")
                    .font(.title3.bold())

                Text("parent count = \(count)")
                Button("count +1") {
                    count += 1
                }

                Text("unrelatedToggle = \(unrelatedToggle ? "true" : "false")")
                Button("切换无关状态") {
                    unrelatedToggle.toggle()
                }

                SwiftUIBodyChildView(value: count)

                // EquatableView 把“输入是否相等”的判断交给 SwiftUI，减少无意义的子 View 重算。
                EquatableView(content: SwiftUIBodyStaticChildView(value: 42))

                Divider()
                Text("SwiftUI 会重新计算父 View 的 body；普通子 View 跟着重算。EquatableView 会比较输入，输入相等时可以跳过子 View 的 body。")
                    .font(.footnote)
                    .multilineTextAlignment(.leading)

                // 面试点：AnyView 是类型擦除；能使用具体 View 类型时优先不用 AnyView。
                AnyView(Text("AnyView 会擦除具体类型，SwiftUI 不易根据具体类型做结构比较。"))
                    .font(.footnote)
            }
            .padding()
        }
    }
}

@objc(SwiftUIBodyDemo)
final class SwiftUIBodyDemo: NSObject, LabDemo {

    @objc class func demoTitle() -> String {
        "View body 重算与优化"
    }

    @objc class func demoSummary() -> String {
        "struct View、EquatableView、AnyView 与拆小 View"
    }

    @objc class func runDemo() {
        LLog("\n================ SwiftUIBodyDemo 开始 ================")
        LLog("\n[1] body 是派生状态，不是存储")
        LLog("    @State / @ObservedObject / @EnvironmentObject 的变化会触发相关 View 的 body 重新计算。")
        LLog("    下面页面里的每次 body 计算都会写日志，点击按钮观察父子 View 的日志差异。")

        Task { @MainActor in
            LabSwiftUIPresenter.present(SwiftUIBodyDemoView())
            LLog("已弹出 body 重算示例；页面打开时请留意 Child / StaticChild 的日志数量。")
        }

        LLog("================ SwiftUIBodyDemo 结束 ================\n")
    }
}
