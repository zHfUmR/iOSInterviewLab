//
//  AdvancedHomeViewController.m
//  iOSInterviewLab
//
//  进阶 Tab：按题库第 9 章中未在基础展开的内容、第 22 章和第 26 章重新归组。
//  这里先完成模块划分和索引，具体 Demo 逐题补充。
//

#import "AdvancedHomeViewController.h"
#import "../00_Support/LabDemoItem.h"

@implementation AdvancedHomeViewController

- (NSString *)pageTitle {
    return @"进阶";
}

- (NSString *)pageSubtitle {
    return @"底层机制 · 性能稳定性 · 网络与架构";
}

- (NSArray<LabSection *> *)makeSections {
    return @[
        [LabSection sectionWithTitle:@"Block 与异步引用"
                               items:@[
            [LabDemoItem itemWithTitle:@"Block 类型与栈拷贝"
                               summary:@"全局 / 栈 / 堆 Block，copy 时机与 __block forwarding"
                    questionReferences:@"Q318"],
            [LabDemoItem itemWithTitle:@"weakSelf / strongSelf 安全模板"
                               summary:@"异步 Block 中 weak-self-strong 的标准写法、长任务和嵌套 Block"
                    questionReferences:@"Q319"],
            [LabDemoItem itemWithTitle:@"Block / 单例 / Category 常见坑"
                               summary:@"循环引用、线程安全、覆盖方法等高频追问"
                    questionReferences:@"Q374"],
        ]],

        [LabSection sectionWithTitle:@"Runtime 进阶"
                               items:@[
            [LabDemoItem itemWithTitle:@"Category 方法列表合并"
                               summary:@"objc_catlist、attachMethodLists，为什么 Category 能“覆盖”原方法"
                    questionReferences:@"Q320"],
            [LabDemoItem itemWithTitle:@"关联对象 associatedObject"
                               summary:@"底层结构、内存管理策略与使用边界"
                    questionReferences:@"Q321"],
            [LabDemoItem itemWithTitle:@"+load 与 +initialize"
                               summary:@"调用时机、继承与重复调用、死锁风险"
                    questionReferences:@"Q322"],
            [LabDemoItem itemWithTitle:@"isa / 类对象 / 元类深入"
                               summary:@"方法查找为什么走元类，和基础篇对照"
                    questionReferences:@"Q323"],
            [LabDemoItem itemWithTitle:@"KVO 的 isa-swizzling"
                               summary:@"动态子类、手动 KVO、依赖键"
                    questionReferences:@"Q127 / Q324"],
            [LabDemoItem itemWithTitle:@"KVC 查找顺序与容器代理"
                               summary:@"getter → ivar → 异常，集合代理与键路径"
                    questionReferences:@"Q128 / Q325"],
            [LabDemoItem itemWithTitle:@"KVC / KVO 高频追问"
                               summary:@"移除观察者、线程安全、@objc dynamic"
                    questionReferences:@"Q372"],
        ]],

        [LabSection sectionWithTitle:@"RunLoop 与 GCD 进阶"
                               items:@[
            [LabDemoItem itemWithTitle:@"dispatch_sync 死锁全景"
                               summary:@"主队列、串行自 sync、A/B 互等、barrier 自等"
                    questionReferences:@"Q327 / Q363"],
            [LabDemoItem itemWithTitle:@"Group / Semaphore / Barrier"
                               summary:@"等完成、限并发、读写隔离及各自死锁点"
                    questionReferences:@"Q328 / Q364"],
            [LabDemoItem itemWithTitle:@"NSOperationQueue 并发数、依赖、取消"
                               summary:@"状态观察、依赖环、取消和最大并发数"
                    questionReferences:@"Q366"],
            [LabDemoItem itemWithTitle:@"线程爆炸与优先级反转"
                               summary:@"GCD 线程池、并发数控制、QoS 与优先级"
                    questionReferences:@"Q160"],
        ]],

        [LabSection sectionWithTitle:@"性能与稳定性"
                               items:@[
            [LabDemoItem itemWithTitle:@"崩溃类型与符号化定位"
                               summary:@"unrecognized selector、越界、KVO、野指针、OOM、dSYM"
                    questionReferences:@"Q134"],
            [LabDemoItem itemWithTitle:@"启动优化：pre-main → 首屏 → 首帧"
                               summary:@"动态库、+load、首屏构建、MetricKit 与二进制重排"
                    questionReferences:@"Q139"],
            [LabDemoItem itemWithTitle:@"卡顿监控：帧率 / RunLoop / watchdog"
                               summary:@"CADisplayLink、RunLoop Observer、子线程 ping 主线程"
                    questionReferences:@"Q140"],
            [LabDemoItem itemWithTitle:@"CPU、流量、耗电与发热排查"
                               summary:@"线上 CPU 高、页面流量度量、后台任务能耗"
                    questionReferences:@"Q156-Q158"],
            [LabDemoItem itemWithTitle:@"列表卡顿、启动慢的多线程优化"
                               summary:@"预取、异步解码、任务编排与主线程保护"
                    questionReferences:@"Q367"],
            [LabDemoItem itemWithTitle:@"线上多线程崩溃与 Swift 并发排查"
                               summary:@"线程栈、TSan、actor 隔离、Watchdog"
                    questionReferences:@"Q369"],
        ]],

        [LabSection sectionWithTitle:@"内存与 OOM"
                               items:@[
            [LabDemoItem itemWithTitle:@"内存泄漏检测与定位"
                               summary:@"Instruments Leaks / Allocations、Memory Graph、MLeaksFinder"
                    questionReferences:@"Q141"],
            [LabDemoItem itemWithTitle:@"weak 实现与自动置 nil"
                               summary:@"weak table、objc_loadWeakRetained、释放时清理"
                    questionReferences:@"Q159"],
            [LabDemoItem itemWithTitle:@"内存警告与 OOM"
                               summary:@"泄漏与峰值过高的区别、didReceiveMemoryWarning、jetsam"
                    questionReferences:@"Q161"],
            [LabDemoItem itemWithTitle:@"autoreleasepool Page 结构"
                               summary:@"Page、哨兵、push/pop 与循环中的内存峰值"
                    questionReferences:@"Q326"],
            [LabDemoItem itemWithTitle:@"Tagged Pointer"
                               summary:@"小对象如何存进指针，为什么能省内存"
                    questionReferences:@"Q150"],
            [LabDemoItem itemWithTitle:@"包体积优化"
                               summary:@"LinkMap、App Thinning、无用资源、LTO 与动态库合并"
                    questionReferences:@"Q142"],
        ]],

        [LabSection sectionWithTitle:@"网络、数据与组件化"
                               items:@[
            [LabDemoItem itemWithTitle:@"APNs 推送完整流程"
                               summary:@"设备 token、证书、APNs、静默推送与厂商通道"
                    questionReferences:@"Q145"],
            [LabDemoItem itemWithTitle:@"网络层设计与 HTTPS 防抓包"
                               summary:@"连接、序列化、重试、证书校验与中间人"
                    questionReferences:@"Q146 / Q149"],
            [LabDemoItem itemWithTitle:@"数据持久化方案怎么选"
                               summary:@"UserDefaults、文件、Keychain、FMDB / Core Data"
                    questionReferences:@"Q147"],
            [LabDemoItem itemWithTitle:@"组件化与路由"
                               summary:@"协议注册 vs URL Router、模块解耦与登录拦截"
                    questionReferences:@"Q148"],
            [LabDemoItem itemWithTitle:@"后台任务与 NSURLSession"
                               summary:@"后台下载、断点续传、后台执行时间"
                    questionReferences:@"Q152 / Q333"],
            [LabDemoItem itemWithTitle:@"图片加载与缓存设计"
                               summary:@"内存 / 磁盘缓存、解码、取消与复用"
                    questionReferences:@"Q153"],
        ]],

        [LabSection sectionWithTitle:@"架构与设计模式"
                               items:@[
            [LabDemoItem itemWithTitle:@"iOS 原生 8 个基础机制"
                               summary:@"Delegate / Notification / KVO / Block / Target-Action 等总览"
                    questionReferences:@"Q370"],
            [LabDemoItem itemWithTitle:@"Delegate / Notification / KVO / Block 怎么选"
                               summary:@"一对一、一对多、解耦、同步 / 异步"
                    questionReferences:@"Q371"],
            [LabDemoItem itemWithTitle:@"Target-Action 与响应链"
                               summary:@"按钮点不动排查、事件传递方向"
                    questionReferences:@"Q373"],
            [LabDemoItem itemWithTitle:@"MVC / MVVM / VIPER / Coordinator / Clean"
                               summary:@"Massive VC、依赖方向与可测试性"
                    questionReferences:@"Q375"],
            [LabDemoItem itemWithTitle:@"Coordinator 与登录拦截"
                               summary:@"页面跳转解耦、路由与拦截器"
                    questionReferences:@"Q376"],
            [LabDemoItem itemWithTitle:@"GoF 设计模式在 iOS 的落地"
                               summary:@"单例、工厂、适配器、观察者、组合等"
                    questionReferences:@"Q377"],
        ]],
    ];
}

@end
