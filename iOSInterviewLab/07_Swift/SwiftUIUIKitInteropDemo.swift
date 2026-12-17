//
//  SwiftUIUIKitInteropDemo.swift
//  iOSInterviewLab
//
//  SwiftUI 与 UIKit 互嵌：UIViewRepresentable 与 Coordinator。
//
//  面试名词：
//  - UIViewRepresentable：把 UIKit UIView 包进 SwiftUI，提供 makeUIView/updateUIView。
//  - Coordinator：SwiftUI 与 UIKit 的桥接协调者，常用于 delegate、target-action、数据源。
//  - Context：UIViewRepresentableContext，包含 coordinator、environment、transaction。
//  - UIHostingController：把 SwiftUI View 包成 UIKit UIViewController。
//
//  高频追问与简答：
//  1. makeUIView 和 updateUIView 分别做什么？
//     答：makeUIView 创建并返回 UIKit 控件（通常只创建一次）；updateUIView 在 SwiftUI 状态变化时把新状态同步到已有控件。
//  2. Coordinator 为什么存在？
//     答：UIKit 的 delegate/target-action 依赖 NSObject 对象回调；Coordinator 承接这些回调并转换成 SwiftUI 状态。
//  3. updateUIView 里要注意什么？
//     答：保持幂等、只做必要同步、避免昂贵操作，也不要无条件触发循环更新。
//  4. UIHostingController 的用途？
//     答：把 SwiftUI View 包成 UIViewController，可嵌入 UIKit 导航/present，也可作为承载 SwiftUI 页面的容器。
//

import SwiftUI
import UIKit

@MainActor
private struct SwiftUISwitchRepresentable: UIViewRepresentable {
    @Binding var isOn: Bool

    // Coordinator 是 SwiftUI 与 UIKit 之间的对象桥。
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    func makeUIView(context: Context) -> UISwitch {
        // 只创建一次 UIKit 控件，并绑定 target-action。
        let uiSwitch = UISwitch()
        uiSwitch.addTarget(context.coordinator,
                           action: #selector(Coordinator.valueChanged(_:)),
                           for: .valueChanged)
        LLog("    makeUIView: 创建 UISwitch")
        return uiSwitch
    }

    func updateUIView(_ uiView: UISwitch, context: Context) {
        // 面试点：updateUIView 必须幂等，SwiftUI 会因状态变化多次调用它。
        context.coordinator.parent = self
        if uiView.isOn != isOn {
            uiView.isOn = isOn
        }
        LLog("    updateUIView: isOn=\(isOn)")
    }

    @MainActor
    final class Coordinator: NSObject {
        // parent 提供 SwiftUI 的 Binding，UIKit 事件通过它写回 SwiftUI 状态。
        var parent: SwiftUISwitchRepresentable

        init(_ parent: SwiftUISwitchRepresentable) {
            self.parent = parent
        }

        @objc func valueChanged(_ sender: UISwitch) {
            parent.isOn = sender.isOn
            LLog("    Coordinator: UISwitch -> SwiftUI Binding，isOn=\(sender.isOn)")
        }
    }
}

@MainActor
private struct SwiftUILabelRepresentable: UIViewRepresentable {
    let text: String

    func makeUIView(context: Context) -> UILabel {
        let label = UILabel()
        label.textAlignment = .center
        label.font = .preferredFont(forTextStyle: .body)
        return label
    }

    func updateUIView(_ uiView: UILabel, context: Context) {
        // UILabel 是纯展示控件，只需把 SwiftUI 状态同步成 text。
        uiView.text = text
    }
}

@MainActor
private struct SwiftUIUIKitInteropDemoView: View {
    @State private var isOn = false

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                Text("SwiftUI 与 UIKit 互嵌")
                    .font(.title3.bold())

                Text("SwiftUI -> UIKit：UIViewRepresentable")
                SwiftUISwitchRepresentable(isOn: $isOn)
                Text("SwiftUI State：\(isOn ? "ON" : "OFF")")
                SwiftUILabelRepresentable(text: isOn ? "UILabel 已同步：ON" : "UILabel 已同步：OFF")

                Divider()

                Text("UIKit -> SwiftUI：当前页面由 UIHostingController 呈现。")
                    .font(.footnote)
                Text("Coordinator 把 UISwitch 的 target-action 事件转回 SwiftUI Binding。")
                    .font(.footnote)
            }
            .padding()
        }
    }
}

@objc(SwiftUIUIKitInteropDemo)
final class SwiftUIUIKitInteropDemo: NSObject, LabDemo {

    @objc class func demoTitle() -> String {
        "SwiftUI 与 UIKit 互嵌"
    }

    @objc class func demoSummary() -> String {
        "UIHostingController、UIViewRepresentable、Coordinator"
    }

    @objc class func runDemo() {
        LLog("\n================ SwiftUIUIKitInteropDemo 开始 ================")
        LLog("\n[1] SwiftUI 承载 UIKit")
        // 面试点：SwiftUI -> UIKit 用 UIViewRepresentable；
        // 碰到 delegate/target 回调时通常需要 Coordinator。
        LLog("    UIViewRepresentable 在 SwiftUI 中创建 UIKit 控件；Coordinator 负责代理和目标-动作回调。")
        LLog("    updateUIView 把 SwiftUI 状态同步到 UIKit 控件。")
        LLog("\n[2] UIKit 承载 SwiftUI")
        LLog("    UIHostingController 把一个 SwiftUI View 包进 UIKit 控制器，供导航和 present 使用。")

        Task { @MainActor in
            LabSwiftUIPresenter.present(SwiftUIUIKitInteropDemoView())
            LLog("已通过 UIHostingController 弹出 SwiftUI 页面，可在页面中切换 UISwitch。")
        }

        LLog("================ SwiftUIUIKitInteropDemo 结束 ================\n")
    }
}
