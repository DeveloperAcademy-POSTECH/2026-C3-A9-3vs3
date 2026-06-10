//
//  TranslatorInput.swift
//  SoundML
//
//  Created by 한민주 on 6/9/26.
//

import SwiftUI
import UIKit

struct TranslatorInput: UIViewRepresentable {
    @Binding var text: String
    @Binding var isFocused: Bool

    let placeholder: String
    let textColor: UIColor
    let placeholderColor: UIColor
    let onReturn: () -> Void

    func makeUIView(context: Context) -> UITextView {
        let textView = UITextView()
        textView.delegate = context.coordinator
        textView.backgroundColor = .clear
        textView.textColor = textColor
        textView.font = font
        textView.typingAttributes = inputTextAttributes(color: textColor)
        textView.textContainerInset = textContainerInset
        textView.textContainer.lineFragmentPadding = 0
        textView.contentInset = .zero
        textView.contentInsetAdjustmentBehavior = .never
        textView.scrollIndicatorInsets = .zero
        textView.returnKeyType = .done
        textView.isScrollEnabled = true

        let placeholderLabel = UILabel()
        placeholderLabel.attributedText = NSAttributedString(
            string: placeholder,
            attributes: textAttributes(color: placeholderColor)
        )
        placeholderLabel.textColor = placeholderColor
        placeholderLabel.numberOfLines = 3
        placeholderLabel.translatesAutoresizingMaskIntoConstraints = false
        placeholderLabel.tag = Coordinator.placeholderTag
        textView.addSubview(placeholderLabel)

        NSLayoutConstraint.activate([
            placeholderLabel.leadingAnchor.constraint(equalTo: textView.leadingAnchor),
            placeholderLabel.topAnchor.constraint(equalTo: textView.topAnchor, constant: placeholderTopInset),
            placeholderLabel.trailingAnchor.constraint(lessThanOrEqualTo: textView.trailingAnchor)
        ])

        return textView
    }

    func updateUIView(_ textView: UITextView, context: Context) {
        context.coordinator.parent = self

        if textView.text != text {
            textView.attributedText = NSAttributedString(
                string: text,
                attributes: inputTextAttributes(color: textColor)
            )
        }

        textView.typingAttributes = inputTextAttributes(color: textColor)
        textView.textColor = textColor
        textView.font = font
        textView.textContainerInset = textContainerInset
        textView.contentInset = .zero

        if let placeholderLabel = textView.viewWithTag(Coordinator.placeholderTag) as? UILabel {
            placeholderLabel.isHidden = !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            placeholderLabel.attributedText = NSAttributedString(
                string: placeholder,
                attributes: textAttributes(color: placeholderColor)
            )
            placeholderLabel.textColor = placeholderColor
        }

        if isFocused, !textView.isFirstResponder {
            textView.becomeFirstResponder()
        } else if !isFocused, textView.isFirstResponder {
            textView.resignFirstResponder()
        }
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }

    private var font: UIFont {
        UIFont(name: PretendardWeight.medium.rawValue, size: 20) ?? .systemFont(ofSize: 20)
    }

    private var textContainerInset: UIEdgeInsets {
        UIEdgeInsets(top: -4, left: 0, bottom: 0, right: 0)
    }

    private var placeholderTopInset: CGFloat {
        -4
    }

    private func inputTextAttributes(color: UIColor) -> [NSAttributedString.Key: Any] {
        var attributes = textAttributes(color: color)
        attributes[.baselineOffset] = 4
        return attributes
    }

    private func textAttributes(color: UIColor) -> [NSAttributedString.Key: Any] {
        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.minimumLineHeight = 28
        paragraphStyle.maximumLineHeight = 28

        return [
            .font: font,
            .foregroundColor: color,
            .kern: -0.5,
            .paragraphStyle: paragraphStyle
        ]
    }

    final class Coordinator: NSObject, UITextViewDelegate {
        static let placeholderTag = 1209

        var parent: TranslatorInput

        init(parent: TranslatorInput) {
            self.parent = parent
        }

        func textViewDidBeginEditing(_ textView: UITextView) {
            parent.isFocused = true
        }

        func textViewDidEndEditing(_ textView: UITextView) {
            parent.isFocused = false
        }

        func textViewDidChange(_ textView: UITextView) {
            parent.text = textView.text
        }

        func textView(
            _ textView: UITextView,
            shouldChangeTextIn range: NSRange,
            replacementText text: String
        ) -> Bool {
            guard text == "\n" else {
                return true
            }

            parent.onReturn()
            return false
        }
    }
}
