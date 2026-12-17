# Swift 面试名词解释

配合 `iOSInterviewLab/07_Swift` 下的 17 个 Demo 使用。每个 Swift Demo 文件头部也有对应的“面试名词”和“高频追问与简答”，运行时的日志会直接展示这些概念的实际效果。

## 1. 类型与内存

对应 Demo：`SwiftValueSemanticsDemo`、`SwiftOptionalDemo`、`SwiftWeakUnownedDemo`。

### 值语义与引用语义

- **值语义**：赋值或传参时，行为上得到一份独立的值，修改副本不影响原值。`struct`、`enum`、元组和基础类型属于这一侧。
- **引用语义**：多个变量指向同一个类实例，修改任意一方都会影响另一方；可用 `===` 判断两个引用是否指向同一对象。
- **面试坑**：不要说“struct 一定在栈上”。Swift 只保证值语义，不保证具体存储位置；值可能被内联、装箱或放到堆上。

### Copy-on-Write（COW）

- `Array`、`Dictionary`、`Set`、`String` 等标准库类型常用 COW：赋值时共享底层缓冲区，写入且引用不唯一时才真正复制。
- 自定义 COW 通常让 `struct` 持有一个 `class` 存储对象，用 `isKnownUniquelyReferenced(&storage)` 判断是否唯一持有。
- `isKnownUniquelyReferenced` 只能用于类引用，不能直接判断一个 `struct` 是否“被复制”。
- **追问**：为什么复制一个大数组不快？因为赋值通常只是共享缓冲区；复制发生在写入且引用不唯一时。

### ARC 与析构

- **ARC（Automatic Reference Counting）**：编译器在合适位置插入 retain/release 等引用计数管理代码，不是垃圾回收器。
- 强引用计数归零时对象执行 `deinit`，随后释放。`weak` 指针会在对象释放时被运行时置为 `nil`。
- **追问**：ARC 能解决循环引用吗？不能；循环引用需要 `weak`、`unowned` 或手动断环。

### weak、unowned 与 weak table

- **weak**：弱引用，不增加引用计数，必须是 `Optional`；对象释放后自动置 `nil`。
- **unowned**：无主引用，不增加引用计数，非 `Optional`；对象释放后再访问会触发运行时 trap。
- **weak table / side table**：运行时维护的弱引用登记结构；对象释放时遍历并清零相关弱引用。
- **追问**：weak 读取线程安全吗？指针的加载/清零由运行时同步，但“读取后再使用”的过程不是自动原子的；应马上提升为局部强引用再使用。
- **追问**：`unowned(unsafe)` 和 `unowned` 的区别？前者不做悬垂访问检查，更危险；后者会在访问已释放对象时 trap。
- **追问**：delegate 为什么常用 `weak`？避免 owner 和 delegate 互相强引用；调用可选协议方法前要先判空或检查。

### Optional

- **本质**：`enum Optional<Wrapped> { case none; case some(Wrapped) }`；`T?` 是 `Optional<T>` 的语法糖。
- **解包方式**：`if let`、`guard let`、`??`、可选链；`!` 是强制解包，遇到 `nil` 会崩溃。
- **嵌套 Optional**：`String??` 是 `Optional<Optional<String>>`；`flatMap` 会展开一层，`map` 可能得到嵌套 Optional。
- **追问**：`String?` 一定比 `String` 大吗？不一定；编译器可能利用额外位或 tag 表示 `nil`，具体布局不应作为业务依赖。
- **追问**：`if let` 和 `guard let` 的区别？`guard` 要求提前退出，解包结果在后续作用域仍然可用。

## 2. 协议、泛型与派发

对应 Demo：`SwiftProtocolDemo`。

### POP 与协议扩展

- **POP（Protocol-Oriented Programming）**：用协议表达能力，通过组合和扩展替代一部分继承场景。
- **默认实现**：协议扩展可以给协议提供默认实现，但不能存储实例状态。
- **关键坑**：扩展中**没有声明为协议要求**的方法，通过存在类型调用时按静态类型解析；只有协议要求才走动态派发。
- **追问**：为什么给具体类型实现了同名方法，通过协议调用还是走扩展？因为它不是协议要求，调用点只看到静态类型。

### any、some 与 PAT

- **存在类型 `any P`**：运行时持有任意遵循 `P` 的值，通常伴随装箱和动态派发。
- **不透明类型 `some P`**：调用方知道返回值遵循 `P`，但看不到具体类型；编译器可在内部保留具体类型信息，减少类型擦除。
- **PAT（Protocol with Associated Type）**：带 `associatedtype` 的协议，通常配合泛型约束或 `some` 使用；直接当存在类型时关联类型信息会被擦除或受限。
- **泛型与单态化**：泛型在编译期常可针对具体类型特化，减少装箱和动态派发；这也是泛型通常比 `any` 更容易优化的原因。
- **协议组合**：`P & Q` 表示同时满足多个协议，通常用作泛型约束。

### 静态派发与动态派发

- **静态派发**：编译期确定调用目标，便于内联和优化；`final` 类、直接调用的 struct 方法、协议扩展独有方法等常见。
- **动态派发**：运行时通过 witness table、ObjC 消息派发等选择实现，灵活但通常开销更高。
- **面试表述**：不要只回答“类方法一定动态”，要说明具体上下文、优化条件和派发机制。

## 3. 闭包与循环引用

对应 Demo：`SwiftClosureCaptureDemo`。

### 捕获语义

- 闭包默认捕获的是**变量绑定**，不是创建瞬间的值；闭包内外看到的变量变化可能互相影响。
- **捕获列表** `[value]` 在闭包创建时按值捕获；`[weak self]`、`[unowned self]` 改变 `self` 的持有方式。
- **@escaping**：闭包可能逃出函数作用域并被保存、异步执行，需要显式标注；non-escaping 闭包不能逃逸。
- **@autoclosure**：把表达式自动包成一个闭包，常用于延迟求值（如 `??` 的右侧在需要时求值）。

### 循环引用

- 常见环：`self -> 闭包 -> self`、`self -> Timer -> self`、`self -> 属性回调 -> self`。
- **weak self 模板**：闭包内先判空，需要操作时提升为局部强引用，保证一次操作期间对象不被释放。
- **unowned self**：生命周期确定时可用，但释放后再执行闭包会崩溃。
- **追问**：闭包是值类型还是引用类型？闭包是引用类型；捕获的变量会被装箱并在闭包与作用域之间共享。

## 4. Swift 与 Objective-C 混编

对应 Demo：`SwiftObjCInteropDemo`、`SwiftInteropCostDemo`。

### 两个方向的桥接

- **桥接头（Bridging Header）**：把 Objective-C 头文件暴露给 Swift，方向是 Objective-C -> Swift。
- **生成头（`iOSInterviewLab-Swift.h`）**：Xcode 根据 `@objc` 暴露的 Swift 声明生成，方向是 Swift -> Objective-C。
- **@objc / @objcMembers**：把 Swift 声明暴露给 Objective-C runtime；`@objcMembers` 可批量暴露类成员。
- **NS_SWIFT_NAME**：给 Objective-C API 指定 Swift 名称；本项目用它把 `demoTitle`、`demoSummary`、`runDemo` 在 Swift 中的名字固定下来。

### @objc dynamic 与 KVO

- **dynamic**：要求通过 Objective-C 动态消息派发调用；`@objc dynamic` 常用于 KVO 属性。
- **KVO**：基于 isa-swizzling，把对象 isa 指向动态子类，在 setter 前后发送变更通知。
- **追问**：为什么 Swift 存储属性默认不能被 KVO？它默认是直接访问/静态派发，没有生成 Objective-C 动态 setter；要观察时使用 `@objc dynamic` 和 NSObject 派生类。
- **Swift 侧 KVO**：`observe(_:options:changeHandler:)` 是对 Objective-C KVO 的 Swift 封装，不是 Swift 语言自带的观察机制。

### 桥接成本

- Swift 与 Objective-C/Foundation 之间会发生桥接，例如 `[Int]` 转成 `NSArray` 时元素需要装箱为 `NSNumber`，字符串、集合也存在转换成本。
- Objective-C 运行时看不到 Swift 泛型；泛型不能在 Objective-C 中直接作为参数/返回类型暴露。
- **追问**：为什么混编代码要控制 `@objc dynamic` 的范围？它会失去部分静态派发和内联优化，还增加符号与运行时元数据。
- **追问**：Swift 运行时会影响包体积吗？系统通常已带 Swift 运行时，但应用自己的 Swift 代码、泛型特化和元数据仍占空间。

## 5. Swift 并发

对应 Demo：`SwiftAsyncActorDemo`、`SwiftAsyncRuntimeDemo`、`SwiftActorSendableDemo`、`SwiftStructuredConcurrencyDemo`。

### async/await 与挂起

- `async` 标记可挂起函数，`await` 标记挂起点。
- **挂起**不会阻塞线程：函数保存当前执行状态（续体），把线程让给其他任务；恢复时继续执行。
- **续体（continuation）**：表示挂起后“接下来做什么”的状态。
- **追问**：async 函数一定在新线程执行吗？不一定；`await` 前后可能在不同线程，不能把线程局部状态当作跨挂起仍有效。
- **追问**：Task 一定继承当前上下文吗？`Task` 继承当前 actor 和任务上下文；`Task.detached` 不继承 actor、任务本地值等上下文，适合明确从无上下文开始的工作。

### Actor、@MainActor、Sendable

- **actor**：保护隔离的可变状态；外部访问需要 `await`，内部状态一次只执行一个任务。
- **这不是锁**：actor 是隔离域和执行器语义，不等于互斥锁；actor 方法在 `await` 处可以重入。
- **@MainActor**：全局 actor，负责主执行器隔离，UI 状态常用。
- **Sendable**：可以安全跨并发边界传递的类型标记；编译器在发送点做静态检查。
- struct 的所有存储属性都 Sendable 时通常可推断/声明为 Sendable；actor 引用本身是 Sendable；可变 class 通常需要额外同步或 `@unchecked Sendable`。
- **追问**：为什么 actor 里不要做长时间同步工作？会阻塞 actor 执行器，导致同一 actor 上的其他任务无法推进。
- **追问**：actor 重入是什么意思？方法执行到 `await` 挂起时，其他任务可以先进入同一个 actor；恢复后必须重新检查状态假设。

### 结构化并发与取消

- **结构化并发**：子任务的生命周期绑定到作用域，作用域结束前必须等待或取消所有子任务。
- **async let**：并发启动固定数量的子任务，在首次 `await` 或作用域结束时汇合。
- **TaskGroup / ThrowingTaskGroup**：动态管理一组子任务；后者允许子任务抛错向上传播。
- **取消传播**：父任务取消时子任务会收到取消信号；取消是协作式的，任务要检查 `Task.isCancelled` 或调用可取消的异步 API。
- **面试回答模板**：Task 表示“任务”，不是“线程”；async/await 描述挂起恢复；actor 描述隔离；Sendable 描述跨隔离域传递的安全性。

## 6. SwiftUI

对应 Demo：`SwiftUIStateDemo`、`SwiftUIBodyDemo`、`SwiftUIListDemo`、`SwiftUILayoutDemo`、`SwiftUIUIKitInteropDemo`、`SwiftUINavigationDemo`。

### 状态与属性包装器

- **@State**：View 自己持有的轻量值状态；生命周期跟随 View identity。
- **@StateObject**：View 自己创建并持有 `ObservableObject`；同一个 View identity 生命周期内只创建一次，适合做 owner。
- **@ObservedObject**：外部传入的 `ObservableObject`，不负责创建或持有；父视图应负责持有它。
- **@EnvironmentObject**：由祖先通过 `.environmentObject` 注入，后代共享；祖先没有注入时访问会触发运行时崩溃。
- **ObservableObject / @Published**：`@Published` 变化时发出 `objectWillChange`，SwiftUI 据此重新计算依赖它的 View。
- **面试坑**：不要在 `body` 里直接 `@StateObject` 初始化对象，也不要把 @StateObject 放到可能反复重建的临时 View 中，否则状态会丢。

### View body 与 diff

- SwiftUI 的 `View` 是值类型，`body` 是派生描述，不是长期存在的 UIView。
- `body` 的调用次数不作保证；状态、环境、布局变化都可能触发重算。
- **View identity** 决定 SwiftUI 保留、重建还是复用状态；稳定 identity 非常重要。
- **EquatableView**：输入相等时可以跳过子 View 的 `body` 计算。
- **AnyView**：类型擦除容器，会丢失具体类型信息，可能增加 diff 和更新成本；能用具体 View 时尽量不用。
- **面试表述**：减少重算的手段包括拆小 View、只传必要数据、使用 EquatableView、避免 AnyView、避免在 body 中做重活。

### List、ForEach 与稳定 id

- `Identifiable` 的 `id` 是列表 diff 的身份来源；增删、重排、异步刷新时必须保持稳定且唯一。
- 不要用数组下标、可变的标题或可重复的值作为 `id`，否则会引发状态错位、动画异常和不必要的重建。
- `id: \.self` 仅在元素本身稳定、唯一且 `Hashable` 时适合使用。
- `LazyVStack` 适合 `ScrollView` 中的大量内容；`List` 提供系统行语义、复用、编辑/滚动行为。
- 不要在行内同步加载大图或做重计算，应异步解码、缓存、取消并在合适的阶段刷新 UI。

### 布局

- **Layout 提议**：父视图提出建议尺寸，子视图决定自己的尺寸，父视图再放置子视图；该过程递归进行。
- **GeometryReader**：占据可用空间并报告父视图给出的建议尺寸/坐标；滥用会增加布局复杂度。
- **Spacer**：参与布局的灵活视图，占剩余空间；`frame(maxWidth: .infinity)` 是对视图尺寸的提案，二者语义不同。
- **fixedSize**：让视图坚持理想尺寸，避免被压缩或拉伸。

### UIKit 互嵌

- **UIViewRepresentable**：SwiftUI -> UIKit 的桥；`makeUIView` 创建控件，`updateUIView` 随 SwiftUI 状态同步。
- **Coordinator**：承接 UIKit delegate、target-action、数据源等面向对象回调，再转回 SwiftUI 状态。
- **UIHostingController**：UIKit -> SwiftUI 的桥；可承载 SwiftUI View，并用 UIKit 的导航/弹窗体系管理。
- `updateUIView` 应该幂等，避免触发更新循环或在其中做昂贵操作。

### 导航

- **NavigationStack**：值驱动的导航容器，iOS 16+ 推荐使用。
- **NavigationPath**：类型擦除的导航路径，可混合存多种 `Hashable` 值；强类型路由数组更易于管理。
- **navigationDestination(for:)**：按值类型把路径值映射为目标页面。
- **dismiss**：依赖环境，在导航栈中通常是 pop，在 modal 中通常是关闭。
- 深链可以将外部 URL 解析成路由值数组，再整体赋值给 `path`。

## 7. 一页速答

| 问题 | 面试回答 |
| --- | --- |
| struct 和 class 的本质区别？ | 值语义 vs 引用语义；存储位置不是核心差异。 |
| 为什么 Array 赋值后不会立刻复制？ | COW：共享缓冲区，写入且引用不唯一时才复制。 |
| weak 为什么能自动置 nil？ | 运行时弱引用表在对象 dealloc 时清零弱引用。 |
| unowned 的风险是什么？ | 对象释放后再访问会 trap；不适合生命周期不确定的场景。 |
| 为什么协议扩展方法有时不生效？ | 它不是协议要求，按静态类型解析。 |
| any 和 some 有什么区别？ | `any` 是存在类型/运行时多态；`some` 是不透明类型，编译期确定具体类型。 |
| 闭包默认捕获值还是变量？ | 默认捕获变量绑定；`[value]` 才是创建时按值捕获。 |
| 为什么需要 `@escaping`？ | 闭包可能逃出函数作用域后被保存或异步执行，生命周期变长。 |
| 桥接头和生成头的方向？ | 桥接头 ObjC -> Swift；生成头 Swift -> ObjC。 |
| 为什么 KVO 需要 `@objc dynamic`？ | 需要 Objective-C 动态 setter，KVO 通过 isa-swizzling 拦截 setter。 |
| async/await 和线程是什么关系？ | 挂起/恢复，不保证线程；Task 也不是线程。 |
| actor 是锁吗？ | 不是；它是隔离域和串行执行器，并且在 await 处可重入。 |
| 取消任务会立刻停止吗？ | 不会，协作式取消；需要检查 `Task.isCancelled` 或调用可取消 API。 |
| @StateObject 和 @ObservedObject 的区别？ | 前者由 View 创建并持有，后者由外部传入；ownership 不同。 |
| SwiftUI 为什么要求稳定 id？ | diff 和状态复用依赖 identity；不稳定 id 会导致错位和重建。 |
| UIViewRepresentable 的 Coordinator 做什么？ | 承接 UIKit 的 delegate/target-action 回调，并转给 SwiftUI。 |
