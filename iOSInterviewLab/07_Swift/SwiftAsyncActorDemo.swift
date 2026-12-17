//
//  SwiftAsyncActorDemo.swift
//  iOSInterviewLab
//
//  async/await 与 Actor 的最小实验。
//
//  面试名词：
//  - async/await：协程式语法；async 标记可挂起函数，await 标记挂起点。
//  - 挂起：保存当前执行状态（续体）并让出线程，不是阻塞线程。
//  - actor：隔离可变状态的并发实体；actor 内部状态按串行方式访问。
//  - cooperative thread pool：Swift 并发默认使用的协作线程池，不会为每个 async 任务创建一个线程。
//
//  高频追问与简答：
//  1. async 函数一定在新线程执行吗？
//     答：不一定。await 表示挂起/恢复，不绑定线程；前后可能在不同线程。
//  2. actor 是锁吗？
//     答：不是。actor 是隔离域和执行器，序列化隔离访问；方法在 await 处可重入，不是普通互斥锁。
//  3. 为什么 actor 方法要 await？
//     答：跨隔离域访问需要异步；同一 actor 内的同步访问不需要 await。
//  4. actor 内做同步耗时操作会怎样？
//     答：阻塞该 actor 的执行器，同一 actor 上的其他任务无法推进；应把耗时工作移到外部。
//

import Foundation

private actor SwiftDemoAccount {
    private var balance = 0

    func deposit(_ amount: Int) {
        balance += amount
    }

    func currentBalance() -> Int {
        balance
    }
}

@objc(SwiftAsyncActorDemo)
final class SwiftAsyncActorDemo: NSObject, LabDemo {

    @objc class func demoTitle() -> String {
        "async/await 与 Actor"
    }

    @objc class func demoSummary() -> String {
        "挂起点、状态机、actor 隔离与任务调度"
    }

    @objc class func runDemo() {
        LLog("\n================ SwiftAsyncActorDemo 开始 ================")

        let account = SwiftDemoAccount()

        LLog("\n[1] async/await：把异步代码写成顺序代码")
        Task {
            // await 只是挂起点；不要把它理解成“切到后台线程”。
            LLog("    Task 开始，isMainThread=\(labIsMainThread())")

            await account.deposit(10)
            let initialBalance = await account.currentBalance()
            LLog("    第一次 await 后余额 = \(initialBalance)")

            LLog("\n[2] actor：串行化对可变状态的访问")
            // 100 个任务并发提交，但 account 的内部状态只会被串行访问。
            await withTaskGroup(of: Void.self) { group in
                for _ in 0..<100 {
                    group.addTask {
                        await account.deposit(1)
                    }
                }
            }

            let finalBalance = await account.currentBalance()
            LLog("    100 个并发任务各 +1 后余额 = \(finalBalance)")
            LLog("    actor 内部一次只执行一个任务，因此不会出现数据竞争或丢失更新。")

            LLog("\n[3] 结论")
            LLog("    async/await 是挂起/恢复语法；Task 不保证新线程，也不保证一直占用某个线程。")
            LLog("    actor 用串行执行器保护可变状态；UI 状态使用 @MainActor。")
            LLog("================ SwiftAsyncActorDemo 结束 ================\n")
        }
    }
}
