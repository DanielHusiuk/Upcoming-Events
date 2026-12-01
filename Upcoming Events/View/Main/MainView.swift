//
//  MainView.swift
//  Upcoming Events
//
//  Created by Daniel Husiuk on 25.11.2026.
//

import UIKit

final class MainView: UIView {
    
    let segmentedControl = CustomSegmentedControl(titles: EventRange.allCases.map(\.rawValue))
    let eventList = EventCollectionView()
    let calendarCard: CalendarCardView
    
    private let calendarScrollView = UIScrollView()
    private let contentStack = UIStackView()
    
    init(customDate: Date) {
        calendarCard = CalendarCardView(date: customDate)
        super.init(frame: .zero)
        
        backgroundColor = .systemGroupedBackground
        setupCalendarScrollView()
        setupSegmentedControl()
        setupContentStack()
        calendarScrollView.isHidden = true
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func updateSelectedRange(_ range: EventRange) {
        if range != .custom {
            endEditing(true)
        }
        calendarScrollView.isHidden = range != .custom
        if let index = EventRange.allCases.firstIndex(of: range) {
            segmentedControl.select(index)
        }
    }
    
    // MARK: - Setup
    
    private func setupCalendarScrollView() {
        calendarScrollView.addSubview(calendarCard)
        calendarScrollView.contentInsetAdjustmentBehavior = .never
        calendarScrollView.showsHorizontalScrollIndicator = false
        calendarCard.translatesAutoresizingMaskIntoConstraints = false
        
        let content = calendarScrollView.contentLayoutGuide
        let frame = calendarScrollView.frameLayoutGuide
        let preferredHeight = frame.heightAnchor.constraint(equalTo: content.heightAnchor)
        preferredHeight.priority = .defaultLow
        
        NSLayoutConstraint.activate([
            calendarCard.topAnchor.constraint(equalTo: content.topAnchor, constant: 8),
            calendarCard.bottomAnchor.constraint(equalTo: content.bottomAnchor, constant: -10),
            calendarCard.leadingAnchor.constraint(equalTo: content.leadingAnchor, constant: 16),
            calendarCard.trailingAnchor.constraint(equalTo: content.trailingAnchor, constant: -16),
            
            content.widthAnchor.constraint(equalTo: frame.widthAnchor),
            preferredHeight
        ])
    }
    
    private func setupSegmentedControl() {
        segmentedControl.translatesAutoresizingMaskIntoConstraints = false
        addSubview(segmentedControl)
        
        let safeArea = safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            segmentedControl.topAnchor.constraint(equalTo: safeArea.topAnchor, constant: 12),
            segmentedControl.leadingAnchor.constraint(equalTo: safeArea.leadingAnchor, constant: 16),
            segmentedControl.trailingAnchor.constraint(equalTo: safeArea.trailingAnchor, constant: -16),
            segmentedControl.heightAnchor.constraint(equalToConstant: 48)
        ])
    }
    
    private func setupContentStack() {
        contentStack.axis = .vertical
        contentStack.translatesAutoresizingMaskIntoConstraints = false
        
        contentStack.addArrangedSubview(calendarScrollView)
        contentStack.addArrangedSubview(eventList)
        addSubview(contentStack)
        
        let safeArea = safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            contentStack.topAnchor.constraint(equalTo: segmentedControl.bottomAnchor, constant: 8),
            contentStack.leadingAnchor.constraint(equalTo: safeArea.leadingAnchor),
            contentStack.trailingAnchor.constraint(equalTo: safeArea.trailingAnchor),
            contentStack.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
    }
    
}
