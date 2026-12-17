//
//  UIHomeViewController.m
//  iOSInterviewLab
//
//  UI Tab：生命周期、视图渲染、事件响应、布局列表、图片和主线程。
//  现有 ViewControllerLifecycle 和 MainThreadDemo 已经移动到本 Tab。
//

#import "UIHomeViewController.h"
#import "../00_Support/LabDemoItem.h"

#import "ViewControllerLifecycle.h"
#import "MainThreadDemo.h"

@implementation UIHomeViewController

- (NSString *)pageTitle {
    return @"UI";
}

- (NSString *)pageSubtitle {
    return @"生命周期 · 渲染 · 事件 · 布局 · 主线程";
}

- (NSArray<LabSection *> *)makeSections {
    return @[
        [LabSection sectionWithTitle:@"生命周期"
                               items:@[
            [LabDemoItem itemWithDemoClass:[ViewControllerLifecycle class]
                        questionReferences:@"Q118"],
            [LabDemoItem itemWithTitle:@"App 生命周期与 SceneDelegate"
                               summary:@"App / VC 生命周期区别、前后台状态、状态恢复"
                    questionReferences:@"Q155"],
        ]],

        [LabSection sectionWithTitle:@"视图与图层渲染"
                               items:@[
            [LabDemoItem itemWithTitle:@"UIView 与 CALayer 分工"
                               summary:@"view 管交互和布局，layer 管绘制和动画"
                    questionReferences:@"Q135"],
            [LabDemoItem itemWithTitle:@"离屏渲染与圆角"
                               summary:@"masksToBounds、shadowPath、组透明度与光栅化"
                    questionReferences:@"Q137"],
            [LabDemoItem itemWithTitle:@"界面渲染流程与 render server"
                               summary:@"提交、合成、显示与 render server 的职责"
                    questionReferences:@"Q151"],
        ]],

        [LabSection sectionWithTitle:@"事件与响应链"
                               items:@[
            [LabDemoItem itemWithTitle:@"事件传递与响应链"
                               summary:@"hitTest 从根往下、响应链从下往上、手势识别器优先级"
                    questionReferences:@"Q136"],
            [LabDemoItem itemWithTitle:@"hitTest / pointInside 完整调用链"
                               summary:@"点击穿透、扩大热区、返回 nil 的视图"
                    questionReferences:@"Q330"],
            [LabDemoItem itemWithTitle:@"Target-Action 与按钮点不动"
                               summary:@"响应链、userInteractionEnabled、手势冲突排查"
                    questionReferences:@"Q373"],
        ]],

        [LabSection sectionWithTitle:@"布局与列表性能"
                               items:@[
            [LabDemoItem itemWithTitle:@"UITableView 卡顿优化"
                               summary:@"cell 复用、行高缓存、图片异步解码、减少图层"
                    questionReferences:@"Q133"],
            [LabDemoItem itemWithTitle:@"Auto Layout 性能与 frame"
                               summary:@"约束求解成本、嵌套深度、高频动画用 frame"
                    questionReferences:@"Q138"],
            [LabDemoItem itemWithTitle:@"Auto Layout 约束求解流程"
                               summary:@"updateConstraints、layoutIfNeeded 与 layout pass"
                    questionReferences:@"Q331"],
            [LabDemoItem itemWithTitle:@"UITableView / UICollectionView 复用与预取"
                               summary:@"复用池、高度缓存、预取与可见性"
                    questionReferences:@"Q332"],
        ]],

        [LabSection sectionWithTitle:@"动画、图片与主线程"
                               items:@[
            [LabDemoItem itemWithTitle:@"UIView 动画与 Core Animation"
                               summary:@"UIView.animate 封装、显式动画与隐式动画"
                    questionReferences:@"Q329"],
            [LabDemoItem itemWithTitle:@"图片加载、解码与缓存"
                               summary:@"内存 / 磁盘缓存、异步解码与滚动取消"
                    questionReferences:@"Q153"],
            [LabDemoItem itemWithDemoClass:[MainThreadDemo class]
                        questionReferences:@"Q123 / Q365"],
        ]],
    ];
}

@end
