//
//  View+Util.swift
//  SoundML
//
//  Created by 백현진 on 6/8/26.
//

import SwiftUI

extension View {
    func pretendard(_ weight: PretendardWeight, size: CGFloat) -> some View {
        modifier(PretendardTextStyle(weight: weight, size: size))
    }
    
    
    func enableSwipeBack() -> some View {
        background(SwipeBackGestureEnabler())
    }
}

private struct SwipeBackGestureEnabler: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> UIViewController {
        UIViewController()
    }

    func updateUIViewController(_ uiViewController: UIViewController, context: Context) {
        DispatchQueue.main.async {
            guard let navigationController = uiViewController.navigationController else {
                return
            }

            navigationController.interactivePopGestureRecognizer?.isEnabled = true
            navigationController.interactivePopGestureRecognizer?.delegate = nil
        }
    }
}
