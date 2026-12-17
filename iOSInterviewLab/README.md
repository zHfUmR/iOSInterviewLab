# iOSInterviewLab

> 本文件是早期版本，部分内容可能已经过期。当前功能、目录和运行说明以仓库根目录的 [README.md](../README.md) 为准。

面向 iOS 技术面试的 Objective-C 底层原理实验工程。

目标不是背结论，而是每个主题做到三件事：

1. **能解释**：脱离资料讲清原理。
2. **能实现**：自己写出最小 Demo。
3. **能排查**：遇到死锁、循环引用、线程安全、消息转发问题时能定位原因。

## 当前状态

- 工程类型：iOS App，Objective-C，Storyboard 入口。
- 已建立五个知识模块目录和 16 个 Demo 占位类。
- 首页已按建议的复习顺序分组，点击任意 Demo 会进入日志详情页并执行 `runDemo`。
- 所有 Demo 目前都是 `TODO` 占位实现，后续按模块逐步补全。
- 实验输出同时显示在日志详情页和 Xcode 控制台。

## 目录

```text
iOSInterviewLab/
├── 00_Support/
│   └── LabDemo.h                     # 所有 Demo 统一实现的协议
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
│   ├── ViewControllerLifecycle.h/.m
│   └── MainThreadDemo.h/.m
├── ViewController.h/.m               # 实验入口页
├── AppDelegate.h/.m
├── SceneDelegate.h/.m
└── main.m
```

## 建议复习顺序

目录编号按知识模块命名；首页和复习顺序把内存管理放在最前面。

| 顺序 | 模块 | 核心内容 |
| --- | --- | --- |
| 1 | 内存管理 | ARC/MRC、引用计数、weak、循环引用、AutoreleasePool |
| 2 | Runtime | isa、Class、SEL、消息发送、消息转发、Method Swizzling |
| 3 | RunLoop | Mode、Source、Timer、Observer、线程保活 |
| 4 | 多线程 | pthread、NSThread、GCD、NSOperation、锁、线程安全 |
| 5 | UI 与生命周期 | UIViewController 生命周期、主线程与主队列 |

RunLoop 和多线程要结合学习，重点验证：

- 主线程为什么不会退出？
- 子线程如何保活、如何退出？
- Timer 为什么受 RunLoop Mode 影响？
- GCD 主队列和主线程是什么关系？
- `dispatch_sync` 为什么可能死锁？
- weak 为什么能自动置 nil？
- Runtime 消息转发经过哪些阶段？

## 编写约定

- 每个实验类实现 `LabDemo` 协议：`demoTitle`、`demoSummary`、`runDemo`。
- 业务代码放在各自模块目录，不堆积到 `ViewController.m`。
- 首页只负责展示和调度；新增 Demo 时在 `buildSections` 中注册。
- 需要界面演示的模块可以创建子控制器，再在 `runDemo` 中展示。
- Demo 日志统一使用 `LabLog`，并带类名和场景标记，控制台和日志详情页都能看到。

## ARC 与 MRC

工程默认 `CLANG_ENABLE_OBJC_ARC = YES`。要做 MRC 实验时二选一：

1. 在 `ARCAndMRCDemo.m` 中用 `#if !__has_feature(objc_arc)` 包住 MRC 代码，再给该文件单独设置 `-fno-objc-arc`。
2. 新建独立的 MRC 实验 target 或文件分组，避免影响其他 Demo。

不要把 `retain`、`release`、`autorelease` 直接写进默认 ARC 文件。
