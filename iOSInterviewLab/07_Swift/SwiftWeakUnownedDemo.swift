//
//  SwiftWeakUnownedDemo.swift
//  iOSInterviewLab
//
//  weak 与 unowned 的引用语义、自动置 nil 和生命周期风险。
//
//  面试名词：
//  - weak：弱引用，不增加引用计数，对象释放后自动置 nil，必须是 Optional。
//  - unowned：无主引用，不增加引用计数、非 Optional；对象释放后再访问会 trap。
//  - weak table / side table：Runtime 维护的弱引用登记表，对象 dealloc 时批量清零。
//
//  高频追问：
//  1. weak 为什么能自动置 nil？Runtime 弱引用表在对象 dealloc 时清理所有指向它的 weak 指针。
//  2. weak 读取一定线程安全吗？指针读写由运行时保证，但读取后应立即转成局部强引用再使用。
//  3. unowned 与 unowned(unsafe) 区别？unowned 访问悬垂引用会检查并 trap；unowned(unsafe) 不检查，更危险。
//

import Foundation

private final class SwiftTrackedObject {
    let name: String

    init(name: String) {
        self.name = name
        LLog("[SwiftTrackedObject init] \(name)")
    }

    deinit {
        LLog("[SwiftTrackedObject deinit] \(name)")
    }
}

private final class SwiftWeakHolder {
    weak var object: SwiftTrackedObject?

    init(object: SwiftTrackedObject) {
        self.object = object
    }
}

private final class SwiftUnownedHolder {
    unowned let object: SwiftTrackedObject

    init(object: SwiftTrackedObject) {
        self.object = object
    }
}

@objc(SwiftWeakUnownedDemo)
final class SwiftWeakUnownedDemo: NSObject, LabDemo {

    @objc class func demoTitle() -> String {
        "weak 与 unowned"
    }

    @objc class func demoSummary() -> String {
        "自动置 nil、非可选引用、生命周期和崩溃风险"
    }

    @objc class func runDemo() {
        LLog("\n================ SwiftWeakUnownedDemo 开始 ================")

        LLog("\n[1] weak：不持有对象，对象释放后自动变成 nil")
        // 强引用断开后，weak 必须变成 nil；weak 声明本身也要求 Optional。
        var strongObject: SwiftTrackedObject? = SwiftTrackedObject(name: "weak 对象")
        let weakHolder = SwiftWeakHolder(object: strongObject!)
        LLog("    强引用存在：weakHolder.object = \(weakHolder.object?.name ?? "nil")")

        strongObject = nil
        LLog("    强引用置 nil：weakHolder.object = \(weakHolder.object?.name ?? "nil")")
        LLog("    weak 引用是 Optional，访问后不会留下悬垂指针。")

        LLog("\n[2] unowned：非可选，不增加引用计数")
        // 面试点：unowned 不是“安全的 weak”，它要求你确信对象生命周期覆盖使用时机。
        var strongOwner: SwiftTrackedObject? = SwiftTrackedObject(name: "unowned 对象")
        let unownedHolder = SwiftUnownedHolder(object: strongOwner!)
        LLog("    对象存活时：unownedHolder.object.name = \(unownedHolder.object.name)")

        strongOwner = nil
        LLog("    强引用置 nil 后 unowned 引用已失效；继续访问会崩溃，本 Demo 不再访问它。")
        LLog("    unowned 适合“我保证对象的生命周期长于当前引用”的场景，但要自行保证前提。")

        LLog("\n[3] 与闭包的组合")
        LLog("    [weak self] 让闭包不延长 self 的生命周期；需要多次访问时可先提升为局部 strong 引用。")
        LLog("    unowned self 更轻，但对象释放后再执行闭包会崩溃。")

        LLog("\n[4] 结论")
        LLog("    weak -> Optional，自动置 nil，适合委托、回调和反向引用。")
        LLog("    unowned -> 非 Optional，性能略好但风险更高，只用于生命周期关系确定的场景。")
        LLog("================ SwiftWeakUnownedDemo 结束 ================\n")
    }
}
