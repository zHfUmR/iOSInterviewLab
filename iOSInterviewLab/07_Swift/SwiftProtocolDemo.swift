//
//  SwiftProtocolDemo.swift
//  iOSInterviewLab
//
//  协议、默认实现、协议组合、动态派发与 PAT。
//
//  面试名词：
//  - POP（面向协议编程）：用协议表达能力，用组合代替继承。
//  - 协议扩展：可提供默认实现；扩展中未声明为协议要求的成员按静态类型派发。
//  - 存在类型 any P：运行时持有任意遵循 P 的值，通常伴随装箱和动态派发。
//  - PAT（带关联类型的协议）：包含 associatedtype，常配合泛型约束或 some 使用。
//  - some P：不透明类型，调用方知道遵循 P，但看不到具体类型。
//
//  高频追问与简答：
//  1. 协议扩展方法为什么会“不生效”？
//     答：如果方法不是协议要求，调用时就按左侧静态类型解析，不参与动态派发，具体类型的同名实现也不会被选中。
//  2. any 和 some 的区别？
//     答：any 是存在类型，运行时擦除具体类型并可能装箱；some 是不透明类型，编译器知道具体类型，调用方只看到协议。
//  3. 泛型为什么可能比 any 快？
//     答：泛型可以让编译器针对具体类型特化，减少装箱和动态派发；实际优化取决于优化级别。
//

import Foundation

private protocol SwiftNamed {
    var name: String { get }
}

private protocol SwiftMeasurable {
    func area() -> Double
}

private protocol SwiftShape: SwiftNamed, SwiftMeasurable {}

private extension SwiftShape {
    // 面试点：summary 是在协议扩展中新增的属性，不是协议要求。
    // 通过 any SwiftShape 调用时，它的实现按扩展静态解析；内部 area() 才是动态派发。
    var summary: String {
        "\(name) area=\(String(format: "%.2f", area()))"
    }
}

private struct SwiftRectangle: SwiftShape {
    let name = "Rectangle"
    let width: Double
    let height: Double

    init(width: Double, height: Double) {
        self.width = width
        self.height = height
    }

    func area() -> Double {
        width * height
    }
}

private struct SwiftCircle: SwiftShape {
    let name = "Circle"
    let radius: Double

    init(radius: Double) {
        self.radius = radius
    }

    func area() -> Double {
        Double.pi * radius * radius
    }
}

private protocol SwiftGreeter {
    func greet() -> String
}

private extension SwiftGreeter {
    func greet() -> String {
        "默认 greet"
    }

    func extensionOnly() -> String {
        "extension-only"
    }
}

private struct SwiftPerson: SwiftGreeter {
    func greet() -> String {
        "Person 的 greet"
    }
}

private struct SwiftRobot: SwiftGreeter {}

private func swiftTotalArea<T: SwiftShape>(_ shapes: [T]) -> Double {
    // 泛型约束让编译器针对具体类型特化；这是 PAT 常见的泛型用法。
    shapes.reduce(0) { $0 + $1.area() }
}

private func swiftNamedLine<T: SwiftNamed & SwiftMeasurable>(_ value: T) -> String {
    "\(value.name): \(value.area())"
}

@objc(SwiftProtocolDemo)
final class SwiftProtocolDemo: NSObject, LabDemo {

    @objc class func demoTitle() -> String {
        "面向协议编程与协议扩展"
    }

    @objc class func demoSummary() -> String {
        "协议组合、默认实现、动态派发与 PAT"
    }

    @objc class func runDemo() {
        LLog("\n================ SwiftProtocolDemo 开始 ================")

        LLog("\n[1] 面向协议：异构类型放在同一个协议存在类型数组里")
        let shapes: [any SwiftShape] = [
            SwiftRectangle(width: 3, height: 4),
            SwiftCircle(radius: 2),
        ]
        for shape in shapes {
            LLog("    \(shape.summary)")
        }

        let total = shapes.reduce(0.0) { $0 + $1.area() }
        LLog("    总面积 = \(String(format: "%.2f", total))")

        LLog("\n[2] PAT：泛型约束在编译期单态化")
        let rectangles = [
            SwiftRectangle(width: 2, height: 5),
            SwiftRectangle(width: 3, height: 3),
        ]
        LLog("    泛型函数总面积 = \(swiftTotalArea(rectangles))")

        LLog("\n[3] 协议组合")
        LLog("    协议组合约束: \(swiftNamedLine(SwiftRectangle(width: 2, height: 5)))")
        LLog("    组合可以同时要求多个能力，而不需要把实现类绑定到某个具体基类。")

        LLog("\n[4] 协议扩展与动态派发")
        // 面试点：协议要求（greet）走 witness table 动态派发；
        // 扩展独有方法（extensionOnly）按左侧静态类型 any SwiftGreeter 解析。
        let greeter: any SwiftGreeter = SwiftPerson()
        LLog("    协议要求的方法走动态派发: \(greeter.greet())")

        let robot: any SwiftGreeter = SwiftRobot()
        LLog("    默认实现: \(robot.greet())")
        LLog("    扩展独有、非协议要求的方法按静态类型解析: \(greeter.extensionOnly())")
        LLog("    如果 Person 也实现 extensionOnly，通过 any SwiftGreeter 调用仍会走扩展实现。")

        LLog("\n[5] 结论")
        LLog("    协议描述能力；扩展提供默认实现；PAT 用于编译期泛型约束；存在类型用于运行时多态。")
        LLog("================ SwiftProtocolDemo 结束 ================\n")
    }
}
