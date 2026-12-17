//
//  SwiftInteropCostDemo.swift
//  iOSInterviewLab
//
//  混编成本：数组桥接、装箱、动态派发、符号与运行时。
//
//  面试名词：
//  - 桥接（Bridging）：Swift 与 Foundation/Objective-C 类型之间的转换，例如 [Int] -> NSArray。
//  - 装箱/拆箱：值类型转换为 NSNumber/NSValue 等对象，产生转换或分配成本。
//  - 单态化：泛型在编译期为具体类型生成实现。
//  - 动态派发：通过 ObjC runtime / witness table 等在运行时选择实现。
//
//  高频追问与简答：
//  1. [Int] 传给 NSArray 有成本吗？
//     答：有桥接/装箱成本，元素会以 NSNumber 形式访问；频繁跨边界时应缓存或避免转换。
//  2. 泛型和 any 的性能差异？
//     答：泛型通常可单态化，减少装箱和动态派发；any 存在容器装箱、witness table 动态调用等开销。
//  3. 混编为什么少用 @objc dynamic？
//     答：它会强制走 Objective-C 动态派发，失去部分静态优化/内联机会，并增加运行时开销。
//  4. Swift 运行时库会影响包体积吗？
//     答：现代系统自带 Swift runtime，但应用自身的 Swift 代码、泛型特化和元数据仍占空间。
//

import Foundation
import CoreFoundation

@objc(SwiftInteropCostDemo)
final class SwiftInteropCostDemo: NSObject, LabDemo {

    @objc class func demoTitle() -> String {
        "混编的坑、包体积与性能"
    }

    @objc class func demoSummary() -> String {
        "泛型桥接、符号冲突、动态派发和运行时库"
    }

    @objc class func runDemo() {
        LLog("\n================ SwiftInteropCostDemo 开始 ================")

        LLog("\n[1] Swift 数组 vs NSArray 桥接")
        // 面试点：100k 元素足以观察趋势，但这不是严格 benchmark，Debug/Release 差异很大。
        let count = 100_000
        let swiftArray = Array(0..<count)

        let swiftStart = CFAbsoluteTimeGetCurrent()
        var swiftSum = 0
        for value in swiftArray {
            swiftSum += value
        }
        let swiftElapsed = (CFAbsoluteTimeGetCurrent() - swiftStart) * 1000

        let bridgeStart = CFAbsoluteTimeGetCurrent()
        // 跨到 NSArray 后，元素通常需要以 NSNumber 形式访问，涉及桥接/装箱。
        let nsArray = swiftArray as NSArray
        var nsSum = 0
        for case let number as NSNumber in nsArray {
            nsSum += number.intValue
        }
        let bridgeElapsed = (CFAbsoluteTimeGetCurrent() - bridgeStart) * 1000

        LLog("    count = \(count)，swiftSum = \(swiftSum)，nsSum = \(nsSum)")
        LLog("    纯 Swift 数组遍历: \(String(format: "%.3f", swiftElapsed)) ms")
        LLog("    桥接后 NSArray/NSNumber 遍历: \(String(format: "%.3f", bridgeElapsed)) ms")
        LLog("    时间受机器和调度影响，但跨语言边界通常伴随桥接、装箱/拆箱成本。")

        LLog("\n[2] 泛型与动态派发")
        // 面试点：泛型约束在编译期特化；Objective-C runtime 看不到 Swift 泛型。
        LLog("    Swift 泛型通常通过单态化生成具体实现；Objective-C 运行时看不到 Swift 泛型。")
        LLog("    @objc dynamic / NSObject 动态派发会失去部分静态绑定能力，可能影响性能。")

        LLog("\n[3] 包体积、符号与运行时")
        LLog("    混编会引入 Swift 运行时依赖；通过 @objc 暴露的类会增加符号和元数据。")
        LLog("    Objective-C 符号是全局可见的，Swift 有模块命名空间；跨模块重名要检查桥接头与 @objc 名称。")
        LLog("    结论：只在 Objective-C 可见的边界加 @objc，内部优先使用原生 Swift 类型。")

        LLog("================ SwiftInteropCostDemo 结束 ================\n")
    }
}
