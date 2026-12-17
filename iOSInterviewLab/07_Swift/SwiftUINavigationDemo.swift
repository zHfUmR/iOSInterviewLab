//
//  SwiftUINavigationDemo.swift
//  iOSInterviewLab
//
//  NavigationStack / NavigationPath / navigationDestination / dismiss。
//
//  面试名词：
//  - NavigationStack：iOS 16+ 的值驱动导航容器；导航状态由路径驱动。
//  - NavigationPath：类型擦除的导航路径，可存多种 Hashable 值。
//  - navigationDestination(for:)：按值类型把路径里的值映射成目标页面。
//  - dismiss：在导航栈里表现为 pop，在 modal 里表现为关闭。
//
//  高频追问与简答：
//  1. NavigationStack 和 NavigationView 的区别？
//     答：NavigationStack 是 iOS 16+ 的值驱动导航，支持 NavigationPath、navigationDestination；NavigationView 是旧版 API。
//  2. NavigationPath 和强类型数组的区别？
//     答：NavigationPath 类型擦除、可混存多种 Hashable 值；强类型数组/枚举路由在编译期更安全、更易维护。
//  3. NavigationStack 与 sheet 的 dismiss 行为？
//     答：dismiss 作用于环境中最近的 presentation；在导航栈目标页里是 pop 一页，在 modal 里是关闭 modal。
//  4. 深链如何实现？
//     答：把 URL/外部事件解析成与 navigationDestination 匹配的路由值（常用枚举），构造 NavigationPath 赋给 path，恢复导航栈。
//

import SwiftUI

@MainActor
private struct SwiftUINavigationDetailView: View {
    let title: String
    @Binding var path: NavigationPath
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 16) {
            Text(title)
                .font(.title3.bold())
            Text("path.count = \(path.count)")

            Button("继续 push") {
                // NavigationPath 的值就是这个页面的身份；push 一份新值即可导航。
                path.append("detail-\(path.count + 1)")
                LLog("    push 后 path.count = \(path.count)")
            }
            Button("pop 一页") {
                if !path.isEmpty {
                    path.removeLast()
                    LLog("    pop 后 path.count = \(path.count)")
                }
            }
            Button("回到根页") {
                // 清空 path 等价于 popToRoot。
                path = NavigationPath()
                LLog("    已清空 path")
            }
            Button("dismiss()") {
                // 在 NavigationStack 的 destination 中，dismiss 会 pop 当前页面。
                dismiss()
            }
        }
        .padding()
        .navigationTitle(title)
        .onAppear {
            LLog("    进入页面 \(title)，path.count = \(path.count)")
        }
    }
}

@MainActor
private struct SwiftUINavigationDemoView: View {
    // 面试点：path 是导航状态的单一数据源，视图只是它的派生。
    @State private var path = NavigationPath()

    var body: some View {
        NavigationStack(path: $path) {
            VStack(spacing: 16) {
                Text("NavigationStack / NavigationPath")
                    .font(.title3.bold())
                Text("path.count = \(path.count)")

                Button("push String") {
                    path.append("detail-1")
                    LLog("    通过 path.append(String) 进入 detail-1")
                }
                Button("push Int") {
                    path.append(1)
                    LLog("    通过 path.append(Int) 进入 1")
                }
                Button("一次 push 两页") {
                    path.append("A")
                    path.append("B")
                    LLog("    path 一次追加两个值，count = \(path.count)")
                }

                NavigationLink("NavigationLink(value: \"link\")", value: "link")
            }
            .padding()
            .navigationTitle("SwiftUI 导航")
            // 不同值类型可以分别注册 destination；NavigationPath 负责类型擦除。
            .navigationDestination(for: String.self) { value in
                SwiftUINavigationDetailView(title: value, path: $path)
            }
            .navigationDestination(for: Int.self) { value in
                SwiftUINavigationDetailView(title: "Int(\(value))", path: $path)
            }
        }
    }
}

@objc(SwiftUINavigationDemo)
final class SwiftUINavigationDemo: NSObject, LabDemo {

    @objc class func demoTitle() -> String {
        "SwiftUI 导航：NavigationStack / Path"
    }

    @objc class func demoSummary() -> String {
        "NavigationPath、navigationDestination 与 dismiss"
    }

    @objc class func runDemo() {
        LLog("\n================ SwiftUINavigationDemo 开始 ================")
        LLog("\n[1] NavigationStack + NavigationPath")
        LLog("    path 保存 Hashable 值；path.append / removeLast 可以完全用代码驱动导航。")
        LLog("    navigationDestination(for:) 按值类型把 path 里的值映射成目标页面。")
        LLog("    dismiss() 在导航栈里表现为 pop；在 modal 里表现为关闭。")

        Task { @MainActor in
            LabSwiftUIPresenter.present(SwiftUINavigationDemoView())
            LLog("已弹出导航示例；可用按钮或 NavigationLink 进入详情页。")
        }

        LLog("================ SwiftUINavigationDemo 结束 ================\n")
    }
}
