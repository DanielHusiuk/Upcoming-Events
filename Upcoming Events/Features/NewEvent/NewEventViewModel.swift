//
//  NewEventViewModel.swift
//  Upcoming Events
//
//  Created by Daniel Husiuk on 25.11.2026.
//

import Foundation

final class NewEventViewModel {

    private let startDate: Date
    var title = ""
    var notes = ""

    var canAdd: Bool {
        !trimmedTitle.isEmpty
    }

    private var trimmedTitle: String {
        title.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    init(startDate: Date) {
        self.startDate = startDate
    }

    func makeEvent() -> UpcomingEvent? {
        guard canAdd else { return nil }
        return UpcomingEvent(
            id: UUID().uuidString,
            title: trimmedTitle,
            notes: notes,
            startDate: startDate,
            endDate: startDate.addingTimeInterval(3_600)
        )
    }
}
