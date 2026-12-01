//
//  NewEventView.swift
//  Upcoming Events
//
//  Created by Daniel Husiuk on 25.11.2026.
//

import UIKit

final class NewEventView: UIView {

    let titleInput = MultilineInputView(
        placeholder: "Title",
        lineLimit: 1
    )
    let notesInput = MultilineInputView(
        placeholder: "Notes",
        lineLimit: 4
    )

    private let fieldsStackView = UIStackView()
    private let separator = UIView()
    private let card = ShadowView()
    private let scrollView = UIScrollView()

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .systemGroupedBackground
        setupCard()
        setupFields()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Setup

    private func setupCard() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.keyboardDismissMode = .interactive
        addSubview(scrollView)
        
        card.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(card)

        let content = scrollView.contentLayoutGuide
        let safeArea = safeAreaLayoutGuide
        
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: safeArea.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: safeArea.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: safeArea.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: keyboardLayoutGuide.topAnchor),
            content.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor),
            
            card.leadingAnchor.constraint(equalTo: content.leadingAnchor, constant: 16),
            card.trailingAnchor.constraint(equalTo: content.trailingAnchor, constant: -16),
            card.topAnchor.constraint(equalTo: content.topAnchor, constant: 24),
            card.bottomAnchor.constraint(equalTo: content.bottomAnchor, constant: -16)
        ])
    }

    private func setupFields() {
        separator.backgroundColor = .systemGray5
        fieldsStackView.addArrangedSubview(titleInput)
        fieldsStackView.addArrangedSubview(separator)
        fieldsStackView.addArrangedSubview(notesInput)
        
        fieldsStackView.axis = .vertical
        fieldsStackView.spacing = 8
        fieldsStackView.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(fieldsStackView)

        NSLayoutConstraint.activate([
            fieldsStackView.topAnchor.constraint(equalTo: card.topAnchor, constant: 12),
            fieldsStackView.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            fieldsStackView.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16),
            fieldsStackView.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -12),
            
            separator.heightAnchor.constraint(equalToConstant: 1),
            notesInput.heightAnchor.constraint(greaterThanOrEqualToConstant: 72)
        ])
    }
}
