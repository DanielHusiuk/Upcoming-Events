//
//  CustomLabel.swift
//  Upcoming Events
//
//  Created by Daniel Husiuk on 25.11.2026.
//

import UIKit

final class CustomLabel: UILabel {

    init(
        text: String,
        fontSize: CGFloat = 18,
        fontWeight: UIFont.Weight = .bold,
        textColor: UIColor = .label,
        textAlignment: NSTextAlignment = .center,
        numberOfLines: Int = 1
    ) {
        super.init(frame: .zero)

        self.text = text
        font = .systemFont(ofSize: fontSize, weight: fontWeight)
        self.textColor = textColor
        self.textAlignment = textAlignment
        self.numberOfLines = numberOfLines
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
