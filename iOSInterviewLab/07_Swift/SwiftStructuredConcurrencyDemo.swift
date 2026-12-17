//
//  SwiftStructuredConcurrencyDemo.swift
//  iOSInterviewLab
//
//  async let、TaskGroup 与取消传播。
//
//  面试名词：
//  - 结构化并发：子任务生命周期绑定作用域，作用域结束前必须等待/取消子任务。
//  - async let：并发启动固定数量子任务，使用时 await 汇合。
//  - TaskGroup：动态收集/等待一组子任务，适合数量不固定的场景。
//  - 取消传播：父任务取消时子任务收到取消信号；仍需任务协作检查。
//
//  高频追问与简答：
//  1. async let 什么时候开始执行？
//     答：声明时并发启动子任务，首次 await 或作用域结束时汇合、等待结果。
//  2. TaskGroup 和 async let 怎么选？
//     答：固定少量并发用 async let；数量动态或需要流式收集结果用 TaskGroup。
//  3. withTaskGroup 和 withThrowingTaskGroup 的区别？
//     答：后者允许子任务抛错并把错误向上传播；前者不处理子任务抛错。
//  4. 取消是强杀吗？
//     答：不是。取消是协作式信号；Task.sleep 等 API 会响应，CPU 循环需要手动检查 Task.isCancelled。
//

import Foundation

private func swiftSimulatedFetch(_ name: String, milliseconds: UInt64) async throws -> String {
    do {
        try await Task.sleep(nanoseconds: milliseconds * 1_000_000)
    } catch {
        LLog("    [\(name)] 被取消，抛出 \(type(of: error))")
        throw error
    }
    return "\(name) 完成"
}

@objc(SwiftStructuredConcurrencyDemo)
final class SwiftStructuredConcurrencyDemo: NSObject, LabDemo {

    @objc class func demoTitle() -> String {
        "TaskGroup、async let 与取消传播"
    }

    @objc class func demoSummary() -> String {
        "结构化并发、并发限制与 Task.isCancelled"
    }

    @objc class func runDemo() {
        LLog("\n================ SwiftStructuredConcurrencyDemo 开始 ================")

        Task {
            LLog("\n[1] async let：固定数量的并发子任务")
            do {
                // async let 立即启动子任务；到这里之后才用 try await 等两者结果。
                async let first = swiftSimulatedFetch("A", milliseconds: 150)
                async let second = swiftSimulatedFetch("B", milliseconds: 100)
                let (resultA, resultB) = try await (first, second)
                LLog("    结果: \(resultA), \(resultB)")
            } catch {
                LLog("    async let 捕获异常: \(error)")
            }

            LLog("\n[2] TaskGroup：动态数量的并发子任务")
            // TaskGroup 按任务组整体等待；适合并发数量在运行时决定的情况。
            let groupResults = await withTaskGroup(of: String.self) { group -> [String] in
                for index in 1...3 {
                    group.addTask {
                        (try? await swiftSimulatedFetch("G\(index)", milliseconds: 80)) ?? "G\(index) 失败"
                    }
                }

                var results: [String] = []
                for await value in group {
                    results.append(value)
                }
                return results
            }
            LLog("    结果: \(groupResults.sorted())")

            LLog("\n[3] 取消传播")
            // 取消父 Task 后，正在 await 的子 fetch 会收到取消信号。
            let task = Task {
                do {
                    let result = try await swiftSimulatedFetch("C", milliseconds: 1000)
                    LLog("    不应该完成: \(result)")
                } catch is CancellationError {
                    LLog("    外层 Task 被取消，子 fetch 收到 CancellationError")
                } catch {
                    LLog("    子 fetch 失败: \(error)")
                }
            }

            try? await Task.sleep(nanoseconds: 100_000_000)
            task.cancel()
            _ = await task.value

            LLog("\n[4] 结论")
            LLog("    async let / TaskGroup 都是结构化并发，作用域结束前会等待子任务。")
            LLog("    TaskGroup 适合动态数量；async let 适合固定少量并发。")
            LLog("    取消会向下传播，但任务必须合作检查；Task.sleep 会响应取消。")
            LLog("================ SwiftStructuredConcurrencyDemo 结束 ================\n")
        }
    }
}
