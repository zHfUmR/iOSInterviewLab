//
//  SwiftUILayoutDemo.swift
//  iOSInterviewLab
//
//  父提建议、子定尺寸与 GeometryReader。
//
//  面试名词：
//  - Layout 提议（proposal）：父视图给子视图一个建议尺寸；子视图可接受、缩小或拒绝部分提议。
//  - GeometryReader：占满可用空间，提供父视图建议的尺寸/坐标；过度嵌套会影响布局性能。
//  - Spacer：一种灵活子 View，按比例占用剩余空间。
//  - fixedSize：让视图保持理想尺寸，不被父视图压缩或拉伸（取决于指定轴）。
//
//  高频追问与简答：
//  1. SwiftUI 布局分几步？
//     答：父视图给建议尺寸，子视图决定自己的尺寸，父视图再放置，且该过程递归进行。
//  2. GeometryReader 为什么有时高度为 0？
//     答：父视图没有提供可用高度（例如在 ScrollView/无确定高度的 VStack 内），GeometryReader 拿到的建议高度会为 0 或很小。
//  3. Spacer 和 frame(maxWidth: .infinity) 的区别？
//     答：Spacer 是参与布局的弹性视图，会与兄弟视图分配剩余空间；frame 是对自身尺寸的约束/提案，二者语义不同。
//  4. 为什么嵌套 VStack/HStack 多了会慢？
//     答：布局测量/摆放是递归的，嵌套和子视图越多成本越高；可拆小、固定尺寸、减少 GeometryReader，必要时使用 Layout 协议。
//

import SwiftUI

@MainActor
private struct SwiftUILayoutSizeReporter: View {
    let label: String

    var body: some View {
        GeometryReader { proxy in
            // GeometryReader 占满父视图给出的空间；proxy.size 是建议尺寸。
            let _ = LLog("    [\(label)] 收到建议尺寸: \(Int(proxy.size.width)) x \(Int(proxy.size.height))")
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.accentColor.opacity(0.15))
                .overlay(
                    Text("\(label)\n\(Int(proxy.size.width)) x \(Int(proxy.size.height))")
                        .font(.caption)
                        .multilineTextAlignment(.center)
                        .padding(4)
                )
        }
    }
}

@MainActor
private struct SwiftUILayoutDemoView: View {
    var body: some View {
        VStack(spacing: 16) {
            Text("父提建议、子定尺寸")
                .font(.title3.bold())

            SwiftUILayoutSizeReporter(label: "固定高度 frame(height: 80)")
                .frame(height: 80)

            HStack(spacing: 8) {
                // HStack 会把可用宽度分给两个子项；子项自己决定最终绘制尺寸。
                SwiftUILayoutSizeReporter(label: "HStack 左")
                SwiftUILayoutSizeReporter(label: "HStack 右")
            }
            .frame(height: 90)

            Text("VStack 把可用宽度建议给每个子 View；HStack 把宽度分成两份；Spacer 会占据剩余空间。Text.fixedSize() 可以坚持自己的理想尺寸。")
                .font(.footnote)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)

            Spacer(minLength: 0)

            Text("GeometryReader 报告的是父视图给它的建议尺寸，而不是它自己最终决定的尺寸。")
                .font(.footnote)
                .multilineTextAlignment(.leading)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }
}

@objc(SwiftUILayoutDemo)
final class SwiftUILayoutDemo: NSObject, LabDemo {

    @objc class func demoTitle() -> String {
        "SwiftUI 布局：父提建议、子定尺寸"
    }

    @objc class func demoSummary() -> String {
        "VStack / HStack / ZStack、Spacer 与 GeometryReader"
    }

    @objc class func runDemo() {
        LLog("\n================ SwiftUILayoutDemo 开始 ================")
        LLog("\n[1] 布局三阶段：父提建议 -> 子定尺寸 -> 父放位置")
        LLog("    VStack/HStack 给子 View 建议尺寸，子 View 自己决定最终尺寸。")
        LLog("    Spacer 是灵活子 View，会分走剩余空间；GeometryReader 会占满可用空间并报告建议尺寸。")

        Task { @MainActor in
            LabSwiftUIPresenter.present(SwiftUILayoutDemoView())
            LLog("已弹出布局示例；页面中的几何尺寸会写入日志。")
        }

        LLog("================ SwiftUILayoutDemo 结束 ================\n")
    }
}
