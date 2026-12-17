# iOSInterviewLab

面向 iOS 技术面试的 Objective-C 底层原理实验工程。

目标不是背结论，而是每个主题做到三件事：

1. **能解释**：脱离资料讲清原理。
2. **能实现**：自己写出最小 Demo。
3. **能排查**：遇到死锁、循环引用、线程安全、消息转发问题时能定位原因。

## 当前状态

- 工程类型：iOS App，Objective-C。
- 底部导航分为四个 Tab：**基础 / 进阶 / UI / Swift**。
- 基础 Tab 保留现有 14 个可运行 Demo：内存管理、Runtime、RunLoop、多线程。
- UI Tab 包含已经实现的 `ViewControllerLifecycle`、`MainThreadDemo`，以及 UIKit 相关题库索引。
- 进阶 Tab 和 Swift Tab 已经按题库完成模块划分，列表中的条目暂时显示“待补充”。
- 点击已实现 Demo 会执行 `runDemo` 并输出到 Xcode 控制台；点击待补充条目会提示“Demo 待补充”。
- 根控制器由 `SceneDelegate` 创建 `LabTabBarController`，`Main.storyboard` 不再作为初始页面，`LaunchScreen.storyboard` 继续用于启动页。

## 底部导航与题库映射

PDF 题库共 4 章 96 题：

| 章节 | 题号 | 题量 | 主要归属 |
| --- | --- | --- | --- |
| 九、iOS 原生 | Q115–Q161 | 47 | 基础 / 进阶 / UI |
| 十、Swift 与 SwiftUI | Q162–Q178 | 17 | Swift |
| 二十二、iOS 底层与 UIKit 进阶 | Q318–Q333 | 16 | 进阶 / UI |
| 二十六、iOS 多线程与架构设计 | Q362–Q377 | 16 | 进阶 |

当前四个 Tab 的划分：

| Tab | 定位 | PDF 对应 | 当前状态 |
| --- | --- | --- | --- |
| 基础 | 现有底层基础实验 | Q115–Q132、Q143–Q144、Q154、Q160 等 | 14 个 Demo 已实现 |
| 进阶 | 底层机制、性能稳定性、网络与架构 | Q318–Q333、Q362–Q377，以及第 9 章中基础未展开的内容 | 7 个模块分组，待补充 |
| UI | 生命周期、渲染、事件、布局、主线程 | Q118、Q133、Q135–Q138、Q151、Q153、Q155、Q329–Q332、Q373 等 | 2 个已实现，其余待补充 |
| Swift | Swift、并发、SwiftUI、Objective-C 混编 | Q162–Q178 | 5 个模块分组，共 17 题，待补充 |

## 目录

```text
iOSInterviewLab/
├── 00_Support/
│   ├── LabDemo.h                     # 所有 Demo 统一实现的协议
│   ├── LabDemoItem.h/.m              # 列表行：已实现 Demo 或待补充模块
│   ├── LabSection.h/.m               # 列表分组
│   └── LabListViewController.h/.m    # 四个 Tab 的公共列表页
├── 01_Runtime/
│   ├── RuntimeClassDemo.h/.m
│   ├── MethodSwizzlingDemo.h/.m
│   └── MessageForwardingDemo.h/.m
├── 02_RunLoop/
│   ├── RunLoopObserverDemo.h/.m
│   ├── TimerDemo.h/.m
│   └── ThreadKeepAliveDemo.h/.m
├── 03_Multithreading/
│   ├── GCDDemo.h/.m
│   ├── NSOperationDemo.h/.m
│   ├── ThreadSafetyDemo.h/.m
│   └── LockDemo.h/.m
├── 04_MemoryManagement/
│   ├── ARCAndMRCDemo.h/.m
│   ├── WeakDemo.h/.m
│   ├── RetainCycleDemo.h/.m
│   └── AutoreleasePoolDemo.h/.m
├── 05_UIAndLifecycle/
│   ├── UIHomeViewController.h/.m      # UI Tab 首页
│   ├── ViewControllerLifecycle.h/.m
│   └── MainThreadDemo.h/.m
├── 06_Advanced/
│   └── AdvancedHomeViewController.h/.m # 进阶 Tab 首页
├── 07_Swift/
│   └── SwiftHomeViewController.h/.m   # Swift Tab 首页
├── ViewController.h/.m                # 基础 Tab 首页
├── LabTabBarController.h/.m           # 底部四 Tab 导航
├── AppDelegate.h/.m
├── SceneDelegate.h/.m                 # 创建 window，设置 TabBar 根控制器
└── main.m
```

## 建议复习顺序

目录编号按知识模块命名；首页和复习顺序把内存管理放在最前面。

| 顺序 | 模块 | 核心内容 |
| --- | --- | --- |
| 1 | 内存管理 | ARC、strong/weak/copy、引用计数、循环引用、AutoreleasePool |
| 2 | Runtime | isa、Class、SEL、消息发送、消息转发、Method Swizzling |
| 3 | RunLoop | Mode、Source、Timer、Observer、线程保活 |
| 4 | 多线程 | NSThread、GCD、NSOperation、锁、线程安全 |
| 5 | UI 与生命周期 | UIViewController 生命周期、渲染、事件、布局、主线程与主队列 |
| 6 | 进阶 | Block、Runtime 进阶、GCD 编排、性能稳定性、网络与架构 |
| 7 | Swift | Swift 类型与并发、SwiftUI、Objective-C 混编 |

RunLoop 和多线程要结合学习，重点验证：

- 主线程为什么不会退出？
- 子线程如何保活、如何退出？
- Timer 为什么受 RunLoop Mode 影响？
- GCD 主队列和主线程是什么关系？
- `dispatch_sync` 为什么可能死锁？
- weak 为什么能自动置 nil？
- Runtime 消息转发经过哪些阶段？

## 已实现 Demo

### 基础 Tab

- **内存管理**：`ARCAndMRCDemo`、`WeakDemo`、`RetainCycleDemo`、`AutoreleasePoolDemo`。
- **Runtime**：`RuntimeClassDemo`、`MethodSwizzlingDemo`、`MessageForwardingDemo`。
- **RunLoop**：`RunLoopObserverDemo`、`TimerDemo`、`ThreadKeepAliveDemo`。
- **多线程**：`GCDDemo`、`NSOperationDemo`、`ThreadSafetyDemo`、`LockDemo`。

### UI Tab

- `ViewControllerLifecycle`：真实展示探针控制器，打印 `loadView` 到 `dealloc` 的完整回调。
- `MainThreadDemo`：主线程与主队列、后台回到主队列、`dispatch_sync` 主队列死锁说明。

### 待补充

- 进阶 Tab：7 个模块分组，包含 Block、Runtime 进阶、RunLoop/GCD 进阶、性能稳定性、内存/OOM、网络数据与组件化、架构与设计模式。
- Swift Tab：5 个模块分组，包含 Q162–Q178 全部 17 题。
- UI Tab：UIKit 渲染、事件、布局、列表、图片等模块。

## 编写约定

- 每个实验类实现 `LabDemo` 协议：`demoTitle`、`demoSummary`、`runDemo`。
- 四个 Tab 首页都继承 `LabListViewController`，只需要实现：
  - `pageTitle`
  - `pageSubtitle`
  - `makeSections`
- 已实现 Demo 用：

```objc
[LabDemoItem itemWithDemoClass:[XXXDemo class]
            questionReferences:@"Qxxx"];
```

- 待补充条目用：

```objc
[LabDemoItem itemWithTitle:@"模块标题"
                   summary:@"这个模块要解决什么问题"
        questionReferences:@"Qxxx"];
```

- 新增已实现 Demo 时，在对应 Tab 的 `makeSections` 中替换占位条目即可。
- 如果 Demo 自己负责展示界面，实现 `+ (BOOL)demoPresentsOwnUI` 并返回 `YES`，
  首页会跳过“Demo 已执行”的完成提示。
- 临时验证日志使用 `NSLog`，并带类名和场景标记，方便过滤。

## ARC 实验环境

工程默认 `CLANG_ENABLE_OBJC_ARC = YES`。当前阶段只做 ARC，不展开 MRC。

`ARCAndMRCDemo.m` 中已经实现：

- `strong` 强引用与 `dealloc` 时机。
- `weak` 不持有对象，以及对象释放后的自动置 nil。
- `copy` 对传入的可变字符串做防御性拷贝。
- `assign` / `__unsafe_unretained` 的适用场景和悬垂指针风险说明。

因此默认 ARC 文件中不再写 `retain`、`release`、`autorelease`。
