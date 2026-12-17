//
//  LabConcurrencySupport.swift
//  iOSInterviewLab
//
//  Swift 并发 Demo 的辅助函数。
//
//  面试名词：
//  - noasync：不能从异步上下文直接调用的 API；Thread.isMainThread 属于这类限制。
//
//  这里只是日志辅助：业务代码的 UI 隔离应使用 @MainActor，而不是依赖线程判断。
//

import Foundation

/// 在异步上下文里读取主线程状态，避免直接触发 Thread.isMainThread 的 noasync 检查。
func labIsMainThread() -> Bool {
    Thread.isMainThread
}
