//
//  SwiftObjCInteropDemo.swift
//  iOSInterviewLab
//
//  Swift 与 Objective-C 混编：桥接头、生成头、@objc dynamic 与 KVO。
//
//  面试名词：
//  - 桥接头（Bridging Header）：把 Objective-C 头文件暴露给 Swift（ObjC -> Swift）。
//  - 生成头（-Swift.h）：Xcode 根据 @objc 暴露的 Swift 声明自动生成（Swift -> ObjC）。
//  - @objc：把 Swift 声明暴露给 Objective-C runtime；@objcMembers 可批量暴露。
//  - @objc dynamic：保留 Objective-C 动态消息派发，KVO 等机制依赖它。
//  - KVO：基于 isa-swizzling 动态子类，拦截 setter 并发送变更通知。
//
//  高频追问与简答：
//  1. 为什么 Swift 存储属性默认不能 KVO？
//     答：默认直接访问/静态派发，不会生成 Objective-C 动态 setter；需要 NSObject 派生类和 @objc dynamic。
//  2. @objc 和 @objc dynamic 的区别？
//     答：@objc 只是暴露给 Objective-C runtime；@objc dynamic 还强制走 Objective-C 消息派发，KVO 才能拦截 setter。
//  3. Swift 泛型能直接暴露给 Objective-C 吗？
//     答：不能；Objective-C 运行时没有 Swift 泛型元数据，需要具体类型或类型擦除。
//  4. KVO 的基本原理？
//     答：isa-swizzling：运行时创建动态子类并把对象 isa 指向它，在 setter 调用前后发送 KVO 通知。
//

import Foundation

private final class SwiftKVOProbe: NSObject {
    @objc dynamic var value = 0
}

@objc(SwiftObjCInteropDemo)
final class SwiftObjCInteropDemo: NSObject, LabDemo {

    @objc class func demoTitle() -> String {
        "Swift 与 Objective-C 混编"
    }

    @objc class func demoSummary() -> String {
        "@objc、桥接头、KVO 失效与 @objc dynamic"
    }

    @objc class func runDemo() {
        LLog("\n================ SwiftObjCInteropDemo 开始 ================")

        LLog("\n[1] Swift 调用 Objective-C")
        // 面试点：桥接头让 Swift 直接看到 LabInteropProbe；调用的是 ObjC selector。
        let probe = LabInteropProbe(name: "Swift")
        probe.increment()
        probe.increment()
        LLog("    \(probe.greeting())")
        LLog("    桥接头导入 LabInteropProbe.h，Swift 可以直接使用 Objective-C 类、属性和方法。")

        LLog("\n[2] Objective-C 调用 Swift")
        // @objc 让类进入 ObjC runtime，SwiftHomeViewController 才能通过生成头引用它。
        LLog("    生成的 iOSInterviewLab-Swift.h 暴露了 \(NSStringFromClass(SwiftObjCInteropDemo.self))")
        LLog("    SwiftHomeViewController 用 [SwiftObjCInteropDemo class] 创建列表项，并读取 demoTitle / demoSummary。")

        LLog("\n[3] @objc dynamic 与 KVO")
        // 面试点：没有 @objc dynamic 时，Swift 属性不会走 ObjC 动态 setter，KVO 收不到通知。
        let kvoProbe = SwiftKVOProbe()
        let observation = kvoProbe.observe(\.value, options: [.old, .new]) { _, change in
            let oldValue = change.oldValue.map { String($0) } ?? "nil"
            let newValue = change.newValue.map { String($0) } ?? "nil"
            LLog("    KVO old=\(oldValue), new=\(newValue)")
        }
        kvoProbe.value = 1
        kvoProbe.value = 2
        observation.invalidate()
        LLog("    去掉 @objc dynamic 后，Swift 属性不会生成 KVO 所需的动态 setter，观察不到变化。")

        LLog("\n[4] 结论")
        LLog("    桥接头负责 Objective-C -> Swift，生成头负责 Swift -> Objective-C。")
        LLog("    @objc 暴露符号，@objc dynamic 保留 Objective-C 动态派发能力，但会增加运行时开销。")
        LLog("================ SwiftObjCInteropDemo 结束 ================\n")
    }
}
