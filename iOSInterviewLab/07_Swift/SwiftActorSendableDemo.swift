//
//  SwiftActorSendableDemo.swift
//  iOSInterviewLab
//
//  Actor、@MainActor 与 Sendable 的编译期隔离。
//
//  面试名词：
//  - actor isolation：actor 的隔离状态只能通过 actor 访问；跨 actor 需要 await。
//  - nonisolated：显式声明成员不走 actor 隔离，可直接访问。
//  - @MainActor：全局 actor，UI/主状态常用。
//  - Sendable：可安全跨并发边界传递的类型标记，编译器据此做静态检查。
//
//  高频追问与简答：
//  1. 为什么需要 Sendable？
//     答：并发隔离域之间传递值需要安全保证；Sendable 是编译期检查，用来防止数据竞争。
//  2. struct 什么时候自动 Sendable？
//     答：所有存储属性都 Sendable 且满足相关条件时，编译器可自动推断；也可以显式标注。
//  3. actor 是 Sendable 吗？
//     答：是。actor 引用可安全跨域传递，隔离由 actor 自身保证。
//  4. @unchecked Sendable 什么时候用？
//     答：内部已经用锁/串行队列保证安全，但编译器无法验证时才用；它绕过检查，需谨慎。
//

import Foundation

private struct SwiftSendableUser: Sendable {
    let name: String
}

private actor SwiftUserCache {
    private var users: [SwiftSendableUser] = []
    // nonisolated：这个不可变常量不访问 actor 隔离状态，无需 await。
    nonisolated let label = "UserCache"

    func store(_ user: SwiftSendableUser) {
        users.append(user)
    }

    func count() -> Int {
        users.count
    }

    func names() -> [String] {
        users.map(\.name)
    }
}

@MainActor
private final class SwiftMainActorViewModel {
    // @MainActor 类型的所有隔离成员默认在 MainActor 执行器上运行。
    private(set) var names: [String] = []

    func show(_ user: SwiftSendableUser) {
        names.append(user.name)
        LLog("    @MainActor 更新 UI 状态: \(names)")
    }
}

@objc(SwiftActorSendableDemo)
final class SwiftActorSendableDemo: NSObject, LabDemo {

    @objc class func demoTitle() -> String {
        "Actor、@MainActor、Sendable"
    }

    @objc class func demoSummary() -> String {
        "数据竞争、跨 actor 访问与编译期隔离"
    }

    @objc class func runDemo() {
        LLog("\n================ SwiftActorSendableDemo 开始 ================")

        let cache = SwiftUserCache()
        LLog("    nonisolated 属性无需 await 即可读取: \(cache.label)")

        Task {
            await cache.store(SwiftSendableUser(name: "Alice"))
            await cache.store(SwiftSendableUser(name: "Bob"))

            let userCount = await cache.count()
            LLog("    actor 内用户数: \(userCount)")

            let names = await cache.names()
            await MainActor.run {
                let viewModel = SwiftMainActorViewModel()
                for name in names {
                    viewModel.show(SwiftSendableUser(name: name))
                }
            }

            LLog("\n[2] Sendable 与隔离")
            // 面试点：Sendable 是编译期安全检查，不是运行时锁。
            LLog("    struct 且所有属性都是 Sendable 时，可跨 actor 传递: \(SwiftSendableUser(name: "Carol"))")
            LLog("    @MainActor 隔离的状态只能在主执行器访问；跨 actor 访问必须 await。")
            LLog("    actor 的 nonisolated 成员不需要 await，隔离成员必须 await。")
            LLog("    非 Sendable 类型跨 actor 传递会在编译期报错，本 Demo 不执行编译失败代码。")

            LLog("\n[3] 结论")
            LLog("    actor 保护可变状态，@MainActor 标记 UI 执行域，Sendable 检查跨隔离域传递。")
            LLog("================ SwiftActorSendableDemo 结束 ================\n")
        }
    }
}
