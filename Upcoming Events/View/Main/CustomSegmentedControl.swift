//
//  CustomSegmentedControl.swift
//  Upcoming Events
//
//  Created by Daniel Husiuk on 25.11.2026.
//

import UIKit

final class CustomSegmentedControl: UIView {

    private let stackView = UIStackView()
    private var buttons: [UIButton] = []
    private var selectedIndex = 0

    var onSelectionChanged: ((Int) -> Void)?

    init(titles: [String]) {
        super.init(frame: .zero)
        setupStackView()
        setupButtons(titles: titles)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func tintColorDidChange() {
        super.tintColorDidChange()
        updateAppearance()
    }
    
    // MARK: - Setup

    private func setupStackView() {
        addSubview(stackView)
        stackView.distribution = .fillEqually
        stackView.spacing = 8
        stackView.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: topAnchor),
            stackView.leadingAnchor.constraint(equalTo: leadingAnchor),
            stackView.trailingAnchor.constraint(equalTo: trailingAnchor),
            stackView.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
    }

    private func setupButtons(titles: [String]) {
        for (index, title) in titles.enumerated() {
            let button = UIButton(type: .system)
            
            button.setTitle(title, for: .normal)
            button.titleLabel?.font = .systemFont(ofSize: 16, weight: .semibold)
            button.titleLabel?.adjustsFontSizeToFitWidth = true
            button.titleLabel?.minimumScaleFactor = 0.8
            button.layer.cornerRadius = 12
            
            button.tag = index
            button.addTarget(self, action: #selector(segmentTapped(_:)), for: .touchUpInside)

            buttons.append(button)
            stackView.addArrangedSubview(button)
        }
        updateAppearance()
    }
    
    // MARK: - Actions
    
    func select(_ index: Int) {
        guard buttons.indices.contains(index) else { return }
        selectedIndex = index
        updateAppearance()
    }

    private func updateAppearance() {
        for (index, button) in buttons.enumerated() {
            let selected = index == selectedIndex
            button.backgroundColor = selected ? tintColor : .secondarySystemGroupedBackground
            button.setTitleColor(selected ? .white : .label, for: .normal)
        }
    }

    @objc private func segmentTapped(_ sender: UIButton) {
        select(sender.tag)
        onSelectionChanged?(selectedIndex)
    }
}
