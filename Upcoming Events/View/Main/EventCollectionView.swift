//
//  EventCollectionView.swift
//  Upcoming Events
//
//  Created by Daniel Husiuk on 25.11.2026.
//

import UIKit

final class EventCollectionView: UICollectionView {
    
    private var sections: [EventSection] = []
    private let emptyLabel = CustomLabel(
        text: "Loading calendar events…",
        fontWeight: .regular,
        textColor: .secondaryLabel,
        numberOfLines: 0
    )
    
    private let cellIdentifier = "EventCell"
    private let headerIdentifier = "WeekHeader"
    var onShare: ((EventRow) -> Void)?
    
    init() {
        super.init(frame: .zero, collectionViewLayout: Self.makeLayout())
        setupCollectionView()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Setup
    
    private func setupCollectionView() {
        register(UICollectionViewListCell.self, forCellWithReuseIdentifier: cellIdentifier)
        register(
            UICollectionViewListCell.self,
            forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader,
            withReuseIdentifier: headerIdentifier
        )
        
        backgroundColor = .systemGroupedBackground
        showsHorizontalScrollIndicator = false
        keyboardDismissMode = .interactive
        dataSource = self
        delegate = self
        backgroundView = emptyLabel
    }
    
    func display(_ sections: [EventSection], emptyMessage: String?) {
        emptyLabel.text = emptyMessage ?? "No events in this period"
        emptyLabel.isHidden = !sections.isEmpty
        guard self.sections != sections else { return }
        
        let previous = self.sections
        self.sections = sections
        let sameLayout = previous.count == sections.count && zip(previous, sections).allSatisfy {
            $0.title == $1.title && $0.rows.count == $1.rows.count
        }
        guard sameLayout else {
            reloadData()
            return
        }
        
        let changed = indexPathsForVisibleItems.filter { path in
            guard sections.indices.contains(path.section),
                  sections[path.section].rows.indices.contains(path.item) else { return false }
            
            return previous[path.section].rows[path.item] != sections[path.section].rows[path.item]
        }
        reconfigureItems(at: changed)
    }
    
    func visibleCell(for eventID: String) -> UICollectionViewCell? {
        for (sectionIndex, section) in sections.enumerated() {
            if let itemIndex = section.rows.firstIndex(where: { $0.event.id == eventID }) {
                return cellForItem(at: IndexPath(item: itemIndex, section: sectionIndex))
            }
        }
        return nil
    }
    
    private static func makeLayout() -> UICollectionViewLayout {
        var configuration = UICollectionLayoutListConfiguration(appearance: .insetGrouped)
        configuration.headerMode = .supplementary
        return UICollectionViewCompositionalLayout.list(using: configuration)
    }
}

// MARK: - Extensions

extension EventCollectionView: UICollectionViewDataSource, UICollectionViewDelegate {
    
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        sections.count
    }
    
    func collectionView(
        _ collectionView: UICollectionView,
        numberOfItemsInSection section: Int
    ) -> Int {
        sections[section].rows.count
    }
    
    func collectionView(
        _ collectionView: UICollectionView,
        cellForItemAt indexPath: IndexPath
    ) -> UICollectionViewCell {
        
        let row = sections[indexPath.section].rows[indexPath.item]
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: cellIdentifier, for: indexPath)
        
        var content = UIListContentConfiguration.valueCell()
        content.text = row.event.title
        content.secondaryText = row.countdown
        content.secondaryTextProperties.color = tintColor
        cell.contentConfiguration = content
        return cell
    }
    
    func collectionView(
        _ collectionView: UICollectionView,
        viewForSupplementaryElementOfKind kind: String,
        at indexPath: IndexPath
    ) -> UICollectionReusableView {
        
        let header = collectionView.dequeueReusableSupplementaryView(
            ofKind: kind,
            withReuseIdentifier: headerIdentifier,
            for: indexPath
        )
        
        if let headerCell = header as? UICollectionViewListCell {
            var content = headerCell.defaultContentConfiguration()
            content.text = sections[indexPath.section].title
            headerCell.contentConfiguration = content
        }
        return header
    }
    
    func collectionView(
        _ collectionView: UICollectionView,
        didSelectItemAt indexPath: IndexPath
    ) {
        deselectItem(at: indexPath, animated: true)
        onShare?(sections[indexPath.section].rows[indexPath.item])
    }
}
