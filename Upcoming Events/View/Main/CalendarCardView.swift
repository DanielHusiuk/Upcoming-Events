//
//  CalendarCardView.swift
//  Upcoming Events
//
//  Created by Daniel Husiuk on 25.11.2026.
//

import UIKit

final class CalendarCardView: UIView {

    private let card = ShadowView()
    private let datePicker = UIDatePicker()

    var onDateChanged: ((Date) -> Void)?

    init(date: Date) {
        super.init(frame: .zero)
        setupDatePicker(date: date)
        setupLayout()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Setup

    private func setupDatePicker(date: Date) {
        datePicker.translatesAutoresizingMaskIntoConstraints = false
        datePicker.datePickerMode = .dateAndTime
        datePicker.preferredDatePickerStyle = .inline
        datePicker.minimumDate = Calendar.current.startOfDay(for: Date())
        datePicker.date = date
        datePicker.addTarget(self, action: #selector(dateChanged), for: .valueChanged)
    }

    private func setupLayout() {
        card.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(datePicker)
        addSubview(card)

        NSLayoutConstraint.activate([
            card.leadingAnchor.constraint(equalTo: leadingAnchor),
            card.trailingAnchor.constraint(equalTo: trailingAnchor),
            card.topAnchor.constraint(equalTo: topAnchor, constant: 12),
            card.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -12),
            
            datePicker.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 12),
            datePicker.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -12),
            datePicker.topAnchor.constraint(equalTo: card.topAnchor, constant: -6),
            datePicker.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -6)
        ])
    }

    @objc private func dateChanged() {
        onDateChanged?(datePicker.date)
    }

    func selectDate(_ date: Date) {
        datePicker.setDate(date, animated: false)
    }
}
