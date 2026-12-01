//
//  MultilineInputView.swift
//  Upcoming Events
//
//  Created by Daniel Husiuk on 25.11.2026.
//

import UIKit

final class MultilineInputView: UITextView {

    private let placeholderLabel: CustomLabel
    private let lineLimit: Int

    var onTextChanged: ((String) -> Void)?

    init(placeholder: String, lineLimit: Int) {
        self.lineLimit = lineLimit
        placeholderLabel = CustomLabel(
            text: placeholder,
            fontSize: 16,
            fontWeight: .regular,
            textColor: .placeholderText,
            textAlignment: .left
        )
        super.init(frame: .zero, textContainer: nil)
        
        setupStyle()
        setupPlaceholder()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Setup

    private func setupStyle() {
        delegate = self
        isScrollEnabled = false
        
        backgroundColor = .clear
        textColor = .label
        font = .systemFont(ofSize: 16)
        
        textContainer.lineFragmentPadding = 0
        textContainerInset = UIEdgeInsets(top: 6, left: 0, bottom: 6, right: 0)
        textContainer.maximumNumberOfLines = lineLimit
    }

    private func setupPlaceholder() {
        placeholderLabel.translatesAutoresizingMaskIntoConstraints = false
        addSubview(placeholderLabel)
        
        NSLayoutConstraint.activate([
            placeholderLabel.topAnchor.constraint(
                equalTo: frameLayoutGuide.topAnchor, constant: textContainerInset.top
            ),
            placeholderLabel.leadingAnchor.constraint(equalTo: frameLayoutGuide.leadingAnchor)
        ])
    }

    private func fitsLineLimit(_ text: String) -> Bool {
        let width = bounds.width - textContainerInset.left - textContainerInset.right
        guard width > 0, let font else { return true }

        let sample = text.hasSuffix("\n") ? text + " " : text
        let storage = NSTextStorage(string: sample, attributes: [.font: font])
        let layout = NSLayoutManager()
        let container = NSTextContainer(size: CGSize(width: width, height: .greatestFiniteMagnitude))
        
        container.lineFragmentPadding = textContainer.lineFragmentPadding
        storage.addLayoutManager(layout)
        layout.addTextContainer(container)
        layout.ensureLayout(for: container)
        
        var count = 0
        layout.enumerateLineFragments(forGlyphRange: layout.glyphRange(for: container)) { _, _, _, _, stop in
            count += 1
            stop.pointee = ObjCBool(count > self.lineLimit)
        }
        return count <= lineLimit
    }
}

// MARK: - Extensions

extension MultilineInputView: UITextViewDelegate {

    func textView(
        _ textView: UITextView,
        shouldChangeTextIn range: NSRange,
        replacementText replacement: String
    ) -> Bool {
        guard let range = Range(range, in: text) else { return false }
        return replacement.isEmpty || fitsLineLimit(text.replacingCharacters(in: range, with: replacement))
    }

    func textViewDidChange(_ textView: UITextView) {
        placeholderLabel.isHidden = !text.isEmpty
        invalidateIntrinsicContentSize()
        onTextChanged?(text)
    }
}
