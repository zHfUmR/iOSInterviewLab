//
//  LabSwiftUISupport.swift
//  iOSInterviewLab
//
//  SwiftUI 页面的统一呈现方式：sheet + 底部关闭按钮 + UIHostingController。
//
//  面试名词：
//  - UIHostingController：UIKit 承载 SwiftUI 的桥。
//  - pageSheet：系统模态卡片；由 UIKit 呈现，可下滑关闭。
//  - Coordinator / 闭包：这里用闭包回调关闭 sheet，controller 用 weak 引用避免循环。
//

import SwiftUI
import UIKit

@MainActor
private final class LabSheetDismissCoordinator {
    // 只弱持有被呈现的控制器：coordinator 被关闭闭包持有，控制器持有闭包，必须避免强环。
    weak var controller: UIViewController?

    func dismiss() {
        controller?.dismiss(animated: true)
    }
}

@MainActor
private struct LabDemoSheet<Content: View>: View {
    let content: Content
    let onClose: () -> Void

    var body: some View {
        content
            // 撑满 sheet，保证关闭条固定在底部；safeAreaInset 会自动避开安全区。
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .safeAreaInset(edge: .bottom, spacing: 0) {
                Button("关闭") {
                    onClose()
                }
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(.regularMaterial)
            }
    }
}

@MainActor
enum LabSwiftUIPresenter {

    static func present<Content: View>(_ content: Content) {
        // UIKit 负责弹 sheet，UIHostingController 负责把 SwiftUI 页面塞进去。
        let coordinator = LabSheetDismissCoordinator()
        let sheet = LabDemoSheet(content: content, onClose: { coordinator.dismiss() })
        let controller = UIHostingController(rootView: sheet)
        coordinator.controller = controller
        controller.modalPresentationStyle = .pageSheet
        controller.sheetPresentationController?.prefersGrabberVisible = true
        topViewController()?.present(controller, animated: true)
    }

    private static func topViewController() -> UIViewController? {
        let windows = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap(\.windows)
        guard let window = windows.first(where: \.isKeyWindow) else {
            return nil
        }
        return topViewController(from: window.rootViewController)
    }

    private static func topViewController(from controller: UIViewController?) -> UIViewController? {
        // 沿导航栈、TabBar、已呈现页面找到当前最上层控制器，避免 present 到不可见的 VC。
        guard let controller = controller else {
            return nil
        }

        if let navigation = controller as? UINavigationController,
           let visible = navigation.visibleViewController {
            return topViewController(from: visible)
        }
        if let tabs = controller as? UITabBarController,
           let selected = tabs.selectedViewController {
            return topViewController(from: selected)
        }
        if let presented = controller.presentedViewController {
            return topViewController(from: presented)
        }
        return controller
    }
}
