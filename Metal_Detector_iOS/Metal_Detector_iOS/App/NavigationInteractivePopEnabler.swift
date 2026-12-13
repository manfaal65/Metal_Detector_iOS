//
//  NavigationInteractivePopEnabler.swift
//  Metal_Detector_iOS
//

import SwiftUI
import UIKit

/// Re-enables UIKit's native edge swipe-to-go-back gesture when a pushed screen
/// hides the default system back button to render a custom leading toolbar icon.
private struct InteractivePopGestureEnabler: UIViewControllerRepresentable {
    final class Coordinator: NSObject, UIGestureRecognizerDelegate {
        weak var navigationController: UINavigationController?

        func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
            (navigationController?.viewControllers.count ?? 0) > 1
        }
    }

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeUIViewController(context: Context) -> UIViewController {
        UIViewController()
    }

    func updateUIViewController(_ uiViewController: UIViewController, context: Context) {
        DispatchQueue.main.async {
            guard let nav = uiViewController.navigationController else { return }
            context.coordinator.navigationController = nav
            nav.interactivePopGestureRecognizer?.isEnabled = true
            nav.interactivePopGestureRecognizer?.delegate = context.coordinator
        }
    }
}

extension View {
    /// Preserves Apple's native interactive swipe-back gesture on pushed `NavigationStack` views.
    func mdEnableInteractivePop() -> some View {
        background(InteractivePopGestureEnabler())
    }
}
