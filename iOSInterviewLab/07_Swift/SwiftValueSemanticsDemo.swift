//
//  SwiftValueSemanticsDemo.swift
//  iOSInterviewLab
//
//  struct / class、值语义与写时复制。
//
//  面试名词：
//  - 值语义：赋值/传参后互不影响；引用语义：多个变量指向同一个实例。
//  - COW（Copy-on-Write）：先共享底层存储，写入且引用不唯一时才真正复制。
//
//  高频追问与简答：
//  1. struct 一定在栈上吗？
//     答：不一定。Swift 不保证存储位置；struct 的关键是值语义，可能被内联、装箱或放到堆上。
//  2. Array 复制为什么不一定 O(n)？
//     答：Array 采用 COW；赋值时先共享缓冲区，只有写入且引用不唯一时才真正复制。
//  3. isKnownUniquelyReferenced 能用在 struct 上吗？
//     答：不能，参数必须是 class 引用；常见做法是让 struct 持有 class storage，再判断 storage 是否唯一。
//

import Foundation

// 面试点：COW 的常见实现是“struct 持有 class storage”，
// 用 isKnownUniquelyReferenced 判断这份 class 存储是否仍然只有一个持有者。
private final class SwiftValueStorage {
    var values: [Int]

    init(values: [Int]) {
        self.values = values
    }
}

private struct SwiftValueCOWList {
    private var storage: SwiftValueStorage

    init(_ values: [Int]) {
        storage = SwiftValueStorage(values: values)
    }

    var values: [Int] {
        storage.values
    }

    var storageID: ObjectIdentifier {
        ObjectIdentifier(storage)
    }

    mutating func append(_ value: Int) {
        if !isKnownUniquelyReferenced(&storage) {
            // 有多个持有者时才复制，避免不必要的 O(n) 拷贝。
            storage = SwiftValueStorage(values: storage.values)
        }
        storage.values.append(value)
    }
}

private struct SwiftValuePoint {
    var x: Int
    var y: Int
}

private final class SwiftReferenceBox {
    var value: Int

    init(value: Int) {
        self.value = value
    }
}

@objc(SwiftValueSemanticsDemo)
final class SwiftValueSemanticsDemo: NSObject, LabDemo {

    @objc class func demoTitle() -> String {
        "值类型、引用类型与写时复制"
    }

    @objc class func demoSummary() -> String {
        "struct / class、COW 与值语义"
    }

    @objc class func runDemo() {
        LLog("\n================ SwiftValueSemanticsDemo 开始 ================")

        LLog("\n[1] struct 是值类型：赋值后各自持有一份值")
        // 面试点：struct 的值语义不代表“一定在栈上”，Swift 可能把值装箱或优化到寄存器。
        let point1 = SwiftValuePoint(x: 1, y: 2)
        var point2 = point1
        point2.x = 10
        LLog("    point1=(\(point1.x), \(point1.y))")
        LLog("    point2=(\(point2.x), \(point2.y))；修改 point2 不影响 point1")

        LLog("\n[2] class 是引用类型：多个变量指向同一个实例")
        let box1 = SwiftReferenceBox(value: 1)
        let box2 = box1
        box2.value = 10
        LLog("    box1.value=\(box1.value)，box2.value=\(box2.value)")
        LLog("    两个变量指向同一对象: \(box1 === box2)")

        LLog("\n[3] 自定义 COW：共享存储，写入时才复制")
        // 赋值后两个 struct 共享同一份 SwiftValueStorage。
        let listA = SwiftValueCOWList([1, 2, 3])
        var listB = listA
        LLog("    赋值后共享底层存储: \(listA.storageID == listB.storageID)，listB=\(listB.values)")
        listB.append(4)
        LLog("    listB.append(4) 后共享底层存储: \(listA.storageID == listB.storageID)")
        LLog("    listA=\(listA.values)，listB=\(listB.values)")
        LLog("    Array / Dictionary / String 也采用 COW 优化；只在写入且引用不唯一时复制缓冲区。")

        LLog("\n[4] 结论")
        LLog("    值类型语义让状态更可预测；引用类型适合需要共享同一份身份的场景。")
        LLog("    COW 用 isKnownUniquelyReferenced 判断引用是否唯一，避免不必要的复制。")
        LLog("================ SwiftValueSemanticsDemo 结束 ================\n")
    }
}
