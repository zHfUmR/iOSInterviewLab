//
//  SwiftUIStateDemo.swift
//  iOSInterviewLab
//
//  @State / @StateObject / @ObservedObject / @EnvironmentObject。
//
//  面试名词：
//  - 属性包装器：@State/@StateObject/@ObservedObject/@EnvironmentObject 都是 SwiftUI 状态包装器。
//  - Source of Truth：状态的唯一可信来源；View 由状态派生出来。
//  - @State：View 自己持有的轻量值状态，生命周期跟随 View identity。
//  - @StateObject：View 自己创建并持有 ObservableObject，只初始化一次，适合作为 owner。
//  - @ObservedObject：外部传入的 ObservableObject，不负责创建/持有。
//  - @EnvironmentObject：从祖先环境注入，适合跨层级共享。
//
//  高频追问：
//  1. @StateObject 和 @ObservedObject 的区别？谁创建、谁持有、View 重建时对象是否保留。
//  2. @State 和 @StateObject 区别？值类型 vs 引用类型；对象内部变化需要 ObservableObject 通知。
//  3. @EnvironmentObject 崩溃原因？祖先没有注入。
//  4. 为什么 body 里不要新建 @StateObject？View 重算可能创建新对象，状态丢失。
//

import SwiftUI
import Combine

@MainActor
private final class SwiftStateObjectModel: ObservableObject {
    // @Published 会在值变化时通过 objectWillChange 通知 SwiftUI 重新计算 body。
    @Published var count = 0

    init() {
        LLog("[StateObject] 创建 SwiftStateObjectModel")
    }

    deinit {
        LLog("[StateObject] 释放 SwiftStateObjectModel")
    }

    func increment() {
        count += 1
        LLog("[StateObject] count = \(count)")
    }
}

@MainActor
private final class SwiftObservedObjectModel: ObservableObject {
    @Published var text = "初始值"

    init() {
        LLog("[ObservedObject] 创建 SwiftObservedObjectModel")
    }

    deinit {
        LLog("[ObservedObject] 释放 SwiftObservedObjectModel")
    }

    func update() {
        text = "已更新"
        LLog("[ObservedObject] text = \(text)")
    }
}

@MainActor
private final class SwiftEnvironmentObjectModel: ObservableObject {
    @Published var theme = "浅色"

    init() {
        LLog("[EnvironmentObject] 创建 SwiftEnvironmentObjectModel")
    }

    deinit {
        LLog("[EnvironmentObject] 释放 SwiftEnvironmentObjectModel")
    }

    func toggleTheme() {
        theme = theme == "浅色" ? "深色" : "浅色"
        LLog("[EnvironmentObject] theme = \(theme)")
    }
}

@MainActor
private struct SwiftEnvironmentObjectConsumer: View {
    @EnvironmentObject private var environmentModel: SwiftEnvironmentObjectModel

    var body: some View {
        Text("EnvironmentObject 当前主题：\(environmentModel.theme)")
            .font(.subheadline)
    }
}

@MainActor
private struct SwiftUIStateDemoView: View {
    @State private var localCount = 0
    // 面试点：@StateObject 由 View 创建并持有；同一 identity 的 body 重算不会重新创建。
    @StateObject private var stateObjectModel = SwiftStateObjectModel()
    // @ObservedObject 由父层创建并传入，当前 View 只是使用它，不负责 ownership。
    @ObservedObject var observedObjectModel: SwiftObservedObjectModel
    // @EnvironmentObject 从祖先注入，在子视图链中共享。
    @EnvironmentObject private var environmentObjectModel: SwiftEnvironmentObjectModel

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                Text("SwiftUI 状态归属")
                    .font(.title3.bold())

                Text("@State: \(localCount)")
                Button("@State +1") {
                    localCount += 1
                    LLog("[State] localCount = \(localCount)")
                }

                Text("@StateObject: \(stateObjectModel.count)")
                Button("@StateObject +1") {
                    stateObjectModel.increment()
                }

                Text("@ObservedObject: \(observedObjectModel.text)")
                Button("@ObservedObject 更新") {
                    observedObjectModel.update()
                }

                SwiftEnvironmentObjectConsumer()
                Button("@EnvironmentObject 切换主题") {
                    environmentObjectModel.toggleTheme()
                }

                Divider()
                Text("@State 由 View 自己持有；@StateObject 由 View 创建并持有；@ObservedObject 由外部传入；@EnvironmentObject 由祖先注入，跨层级共享。")
                    .font(.footnote)
                    .multilineTextAlignment(.leading)
            }
            .padding()
        }
    }
}

@objc(SwiftUIStateDemo)
final class SwiftUIStateDemo: NSObject, LabDemo {

    @objc class func demoTitle() -> String {
        "@State / @StateObject / @ObservedObject / @EnvironmentObject"
    }

    @objc class func demoSummary() -> String {
        "谁持有、谁创建、跨层级共享与状态丢失"
    }

    @objc class func runDemo() {
        LLog("\n================ SwiftUIStateDemo 开始 ================")
        LLog("\n[1] 四种状态的归属")
        // 面试点：先判断“谁创建、谁持有、需要跨多少层共享”，再选属性包装器。
        LLog("    @State：View 内部的轻量状态。")
        LLog("    @StateObject：View 自己创建并持有的引用类型状态。")
        LLog("    @ObservedObject：外部创建、传入当前 View 的引用类型状态。")
        LLog("    @EnvironmentObject：由祖先注入，任意后代可以通过环境读取。")

        Task { @MainActor in
            let observedObjectModel = SwiftObservedObjectModel()
            let environmentObjectModel = SwiftEnvironmentObjectModel()
            let content = SwiftUIStateDemoView(observedObjectModel: observedObjectModel)
                .environmentObject(environmentObjectModel)
            LabSwiftUIPresenter.present(content)
            LLog("已弹出 SwiftUI 状态示例，可点击按钮观察各模型的状态日志。")
        }

        LLog("================ SwiftUIStateDemo 结束 ================\n")
    }
}
