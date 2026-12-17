//
//  SwiftClosureCaptureDemo.swift
//  iOSInterviewLab
//
//  闭包捕获、@escaping、强引用环与 weak self。
//
//  面试名词：
//  - 闭包捕获：闭包会捕获创建时所在上下文中的变量绑定；默认不是“创建时复制值”。
//  - 捕获列表：`[value]` 按值捕获；`[weak self]` 弱捕获；`[unowned self]` 无主捕获。
//  - @escaping：闭包可能逃出函数作用域后被保存/延迟执行，必须显式标记。
//  - 循环引用：self -> 闭包 -> self 的强引用环，常见于属性保存闭包、Timer、异步回调。
//
//  高频追问与简答：
//  1. Swift 闭包默认按值还是按引用捕获？
//     答：默认捕获变量绑定，闭包内外共享该变量；如果要在创建时做值快照，使用捕获列表 [value]。
//  2. 为什么闭包参数默认是 non-escaping？
//     答：编译器可保证闭包在函数返回前用完，便于生命周期管理和优化；存入属性或异步执行必须标记 @escaping。
//  3. weak self 后为什么常要 strong self？
//     答：进入闭包时提升一次，保证后续多次访问期间对象不被释放，并且始终操作同一个对象。
//  4. 什么时候用 unowned self？
//     答：确定对象生命周期覆盖闭包执行时；如果对象可能先释放，后续执行会 trap，因此不如 weak self 安全。
//

import Foundation

private final class SwiftClosureOwner {
    let name: String
    var handler: (() -> Void)?

    init(name: String) {
        self.name = name
        LLog("[SwiftClosureOwner init] \(name)")
    }

    deinit {
        LLog("[SwiftClosureOwner deinit] \(name)")
    }

    func installStrongHandler() {
        handler = {
            LLog("    \(self.name) handler 执行，self 被强捕获")
        }
    }

    func installWeakHandler() {
        handler = { [weak self] in
            LLog("    \(self?.name ?? "nil") handler 执行，self 被弱捕获")
        }
    }
}

@objc(SwiftClosureCaptureDemo)
final class SwiftClosureCaptureDemo: NSObject, LabDemo {

    @objc class func demoTitle() -> String {
        "闭包捕获、@escaping 与循环引用"
    }

    @objc class func demoSummary() -> String {
        "值捕获、引用捕获、non-escaping 与 weak self"
    }

    @objc class func runDemo() {
        LLog("\n================ SwiftClosureCaptureDemo 开始 ================")

        LLog("\n[1] 捕获列表按值捕获，普通捕获捕获变量绑定")
        // 面试点：捕获列表在闭包创建时求值，所以 byValue 保存的是 10；
        // byReference 捕获变量 captured 本身，之后修改可见。
        var captured = 10
        let byValue = { [captured] in
            LLog("    [captured] 闭包内看到 \(captured)")
        }
        let byReference = {
            LLog("    直接捕获变量，闭包内看到 \(captured)")
        }
        captured = 20
        LLog("    闭包外 captured 已改为 \(captured)")
        byValue()
        byReference()

        LLog("\n[2] @escaping：闭包在函数返回后仍被保存和执行")
        // @escaping 告诉编译器：闭包的生命周期可能超过函数调用。
        var storedHandler: (() -> Void)?
        func storeEscaping(_ handler: @escaping () -> Void) {
            storedHandler = handler
        }
        storeEscaping {
            LLog("    @escaping 闭包在函数返回后执行")
        }
        storedHandler?()
        LLog("    调用方决定闭包何时执行，所以需要 @escaping；生命周期也因此变长。")

        LLog("\n[3] 强捕获形成 self -> handler -> self 循环")
        // handler 强持有 self，self 又强持有 handler，形成循环引用。
        weak var weakOwner: SwiftClosureOwner? = nil
        var owner: SwiftClosureOwner? = SwiftClosureOwner(name: "强引用环")
        weakOwner = owner
        owner?.installStrongHandler()
        owner?.handler?()
        owner = nil
        LLog("    owner 置 nil 后 weakOwner = \(weakOwner == nil ? "nil" : "仍存活（循环引用）")")

        weakOwner?.handler = nil
        LLog("    清空 handler 后 weakOwner = \(weakOwner == nil ? "nil" : "仍存活")")

        LLog("\n[4] weak self 断环")
        // [weak self] 不延长 self 生命周期；需要多次访问时进入闭包后先 strongSelf 判空。
        var weakOwnerRef: SwiftClosureOwner? = SwiftClosureOwner(name: "weak 捕获")
        weakOwnerRef?.installWeakHandler()
        weakOwnerRef?.handler?()
        weakOwnerRef = nil
        LLog("    weak 捕获的 owner 置 nil 后会立即 deinit（见上方日志）")

        LLog("\n[5] 结论")
        LLog("    默认捕获变量绑定；捕获列表 [value] 按值捕获；[weak self] 避免闭包强持有 self。")
        LLog("    @escaping 闭包可能活得比函数调用更久，进入闭包后先判空并提升为局部 strong 引用。")
        LLog("================ SwiftClosureCaptureDemo 结束 ================\n")
    }
}
