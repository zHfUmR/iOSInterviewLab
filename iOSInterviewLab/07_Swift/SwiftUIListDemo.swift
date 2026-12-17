//
//  SwiftUIListDemo.swift
//  iOSInterviewLab
//
//  List / ForEach 与稳定 id。
//
//  面试名词：
//  - Identifiable：给集合元素提供稳定 id，List/ForEach 的 diff 依赖它。
//  - ForEach：按集合构建重复视图；id 不稳定会导致状态错位或重复重建。
//  - LazyVStack：延迟创建子视图，适合 ScrollView 中的大量内容；List 自带复用/行语义。
//  - diffing：SwiftUI 比较新旧视图树，根据 identity 决定保留、删除、移动或复用。
//
//  高频追问与简答：
//  1. id 用数组下标可以吗？
//     答：不适合可编辑列表；增删/重排会让下标对应到不同元素，导致 identity 变化、状态错位和额外重建。
//  2. id: \\.self 什么时候可用？
//     答：元素本身稳定且唯一、同时满足 Hashable 时；可变值或可能重复的值都不合适。
//  3. List 和 LazyVStack 的区别？
//     答：List 提供系统行语义、复用以及编辑/滚动能力；LazyVStack 延迟创建，但缺少完整的行复用/编辑语义。
//  4. 行内同步加载大图会怎样？
//     答：阻塞 body 和滚动造成卡顿；应异步加载、解码、缓存并在不需要时取消。
//

import SwiftUI

private struct SwiftUIListRow: Identifiable {
    // 稳定且唯一的 id 是 diff 和状态复用的基础；不要用会变化的 title 充当 id。
    let id = UUID()
    let title: String
}

@MainActor
private struct SwiftUIListRowView: View {
    let row: SwiftUIListRow

    var body: some View {
        // 行 body 也可能被多次计算；实际业务应避免在 body 里做重活。
        let _ = LLog("    RowView body，id=\(row.id.uuidString.prefix(8))，title=\(row.title)")
        Text(row.title)
    }
}

@MainActor
private struct SwiftUIListDemoView: View {
    @State private var rows: [SwiftUIListRow] = (1...5).map {
        SwiftUIListRow(title: "行 \($0)")
    }
    @State private var nextNumber = 6

    var body: some View {
        VStack(spacing: 12) {
            Text("List / ForEach 与稳定 id")
                .font(.title3.bold())

            HStack(spacing: 8) {
                Button("打乱") {
                    rows.shuffle()
                    LLog("打乱后顺序: \(rows.map(\.title))")
                }
                Button("顶部插入") {
                    rows.insert(SwiftUIListRow(title: "新行 \(nextNumber)"), at: 0)
                    nextNumber += 1
                    LLog("插入后 count=\(rows.count)")
                }
                Button("删除最后") {
                    if let removed = rows.popLast() {
                        LLog("删除 \(removed.title)，剩余 count=\(rows.count)")
                    }
                }
            }
            .buttonStyle(.bordered)

            List {
                ForEach(rows) { row in
                    SwiftUIListRowView(row: row)
                }
            }
            .listStyle(.insetGrouped)

            Text("id 必须稳定且唯一。标题会变化，不适合直接当作 id；否则插入、删除、重排时行状态容易错位。")
                .font(.footnote)
                .multilineTextAlignment(.leading)
        }
        .padding()
    }
}

@objc(SwiftUIListDemo)
final class SwiftUIListDemo: NSObject, LabDemo {

    @objc class func demoTitle() -> String {
        "List / ForEach 性能与稳定 id"
    }

    @objc class func demoSummary() -> String {
        "Identifiable、id: \\.self、LazyVStack 与行内同步加载"
    }

    @objc class func runDemo() {
        LLog("\n================ SwiftUIListDemo 开始 ================")
        LLog("\n[1] 稳定 id 是列表 diff 和复用状态的基础")
        LLog("    每行使用 UUID 作为 Identifiable.id；打乱、插入、删除时 SwiftUI 才能识别“同一行”。")
        LLog("    如果用会变化的 title 或数组下标作为 id，行状态、动画和复用都会错位。")

        Task { @MainActor in
            LabSwiftUIPresenter.present(SwiftUIListDemoView())
            LLog("已弹出 List 示例；点击按钮观察 RowView body 的日志。")
        }

        LLog("================ SwiftUIListDemo 结束 ================\n")
    }
}
