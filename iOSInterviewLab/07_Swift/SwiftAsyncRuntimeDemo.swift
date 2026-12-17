//
//  SwiftAsyncRuntimeDemo.swift
//  iOSInterviewLab
//
//  async/await 的线程语义、@MainActor 与协作式取消。
//
//  面试名词：
//  - 续体（continuation）：async 函数挂起时保存“接下来执行什么”，恢复时继续执行。
//  - 协作式取消：不会强杀任务，需要 Task.isCancelled 或可取消 API 配合。
//  - @MainActor：全局 actor，在主执行器上运行，UI 状态常用。
//  - detached task：不继承当前 actor、任务本地值和优先级上下文的 Task。
//
//  高频追问与简答：
//  1. await 前后线程相同吗？
//     答：不保证；线程局部状态和线程相关性不能跨挂起点依赖。
//  2. Task 和 Task.detached 的区别？
//     答：Task 继承当前 actor 上下文和任务本地值；Task.detached 不继承这些上下文。
//  3. 取消后任务立即停止吗？
//     答：不会；取消是协作式的，需要检查 Task.isCancelled 或调用可取消 API，Task.sleep 会抛 CancellationError。
//  4. @MainActor 等于主线程吗？
//     答：@MainActor 是主 actor 隔离，在主执行器运行；UI 场景下对应主线程，但本质是调度模型而非线程标记。
//

import Foundation

@objc(SwiftAsyncRuntimeDemo)
final class SwiftAsyncRuntimeDemo: NSObject, LabDemo {

    @objc class func demoTitle() -> String {
        "async/await 底层与执行线程"
    }

    @objc class func demoSummary() -> String {
        "续体、不绑定线程、@MainActor 与协作式取消"
    }

    @objc class func runDemo() {
        LLog("\n================ SwiftAsyncRuntimeDemo 开始 ================")

        LLog("\n[1] await 前后不保证在同一个线程")
        // detached 不继承当前 actor；适合明确要从“无上下文”开始的并发工作。
        Task.detached {
            LLog("    detached 开始，isMainThread=\(labIsMainThread())")

            do {
                try await Task.sleep(nanoseconds: 150_000_000)
            } catch {
                LLog("    sleep 被取消")
                return
            }

            LLog("    await 之后，isMainThread=\(labIsMainThread())")
            // 用 MainActor.run 明确切到主 actor 执行闭包。
            let onMainActor = await MainActor.run {
                Thread.isMainThread
            }
            LLog("    @MainActor 内，isMainThread=\(onMainActor)")

            LLog("\n[2] 取消是协作式的")
            // Task.sleep 会响应取消并抛错；CPU 循环必须自己检查 Task.isCancelled。
            let task = Task {
                for index in 1...5 {
                    if Task.isCancelled {
                        LLog("    任务在第 \(index) 次检查发现 isCancelled，提前退出")
                        return
                    }

                    LLog("    任务运行 \(index)/5")
                    try? await Task.sleep(nanoseconds: 50_000_000)
                }
                LLog("    任务正常执行完 5 次")
            }

            try? await Task.sleep(nanoseconds: 120_000_000)
            task.cancel()
            _ = await task.value

            LLog("\n[3] 结论")
            LLog("    await 描述的是挂起与恢复，不绑定某个线程；线程局部状态不能跨续体假设。")
            LLog("    UI 更新放到 @MainActor；取消需要任务主动检查，Task.sleep 会响应取消。")
            LLog("================ SwiftAsyncRuntimeDemo 结束 ================\n")
        }
    }
}
