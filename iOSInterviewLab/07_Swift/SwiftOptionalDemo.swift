//
//  SwiftOptionalDemo.swift
//  iOSInterviewLab
//
//  Optional 的枚举本质、安全解包和嵌套 Optional。
//
//  面试名词：
//  - Optional：enum Optional<Wrapped>，只有 .some(Wrapped) 和 .none 两种状态。
//  - 解包：if let / guard let / ?? / 可选链 / 强制解包（!）。
//  - 嵌套 Optional：String?? 相当于 Optional<Optional<String>>。
//
//  高频追问与简答：
//  1. String? 一定比 String 多占内存吗？
//     答：不一定。编译器可能利用额外位/tag 表示 nil；具体内存布局不应作为业务依赖。
//  2. if let 和 guard let 的区别？
//     答：guard 必须提前退出，解包变量在后续作用域仍可用；if let 只在对应分支内可用，适合局部处理。
//  3. Optional 的 map 和 flatMap 区别？
//     答：map 把 Wrapped 映射成 U 得到 U?；如果闭包本身返回 Optional，会产生嵌套，flatMap 会展开一层。
//  4. 强制解包 nil 会怎样？
//     答：触发运行时 trap，程序直接崩溃。
//

import Foundation

private struct SwiftOptionalAddress {
    var city: String?
}

private struct SwiftOptionalPerson {
    var address: SwiftOptionalAddress?
}

@objc(SwiftOptionalDemo)
final class SwiftOptionalDemo: NSObject, LabDemo {

    @objc class func demoTitle() -> String {
        "Optional 本质与解包"
    }

    @objc class func demoSummary() -> String {
        "Optional 枚举、if let / guard let、?? 与强制解包"
    }

    @objc class func runDemo() {
        LLog("\n================ SwiftOptionalDemo 开始 ================")

        LLog("\n[1] Optional 是枚举，不是“普通变量加一个 nil 标记”")
        // 面试点：? 是 Optional<T> 的语法糖；.some/.none 才是本质。
        let some: String? = "Swift"
        let none: String? = nil
        LLog("    some = \(String(describing: some))")
        LLog("    none = \(String(describing: none))")

        switch some {
        case .some(let value):
            LLog("    switch 命中 .some(\(value))")
        case .none:
            LLog("    switch 命中 .none")
        }

        let nested: String?? = .some(.some("inner"))
        LLog("\n[2] 嵌套 Optional 会叠加一层枚举")
        LLog("    String?? = \(String(describing: nested))")
        // flatMap 的闭包返回 Optional，结果会展开一层，避免得到 String??。
        let flattened: String? = nested.flatMap { $0 }
        LLog("    flatMap 展平后 = \(String(describing: flattened))")

        LLog("\n[3] 安全解包：if let / guard let / ??")
        // 面试点：guard let 失败必须提前 return/break/continue/throw，后续代码可以继续用解包结果。
        func normalized(_ value: String?) -> String {
            guard let value = value, !value.isEmpty else {
                return "默认值"
            }
            return value
        }

        LLog("    guard let 成功: \(normalized("标题"))")
        LLog("    guard let 遇到 nil: \(normalized(nil))")
        LLog("    guard let 遇到空字符串: \(normalized(""))")
        LLog("    ?? 默认值: \(none ?? "默认值")")

        let person = SwiftOptionalPerson(address: SwiftOptionalAddress(city: "Shanghai"))
        LLog("    可选链: \(person.address?.city ?? "nil")")

        LLog("\n[4] 内存布局与风险")
        LLog("    MemoryLayout<String?>.size = \(MemoryLayout<String?>.size), alignment = \(MemoryLayout<String?>.alignment)")
        LLog("    编译器会把 nil 编码进 Optional 的存储表示；String? 通常不会比 String 多出一整块空间。")
        LLog("    强制解包 nil 会触发运行时崩溃，本 Demo 不执行 ! 解包。")
        LLog("================ SwiftOptionalDemo 结束 ================\n")
    }
}
