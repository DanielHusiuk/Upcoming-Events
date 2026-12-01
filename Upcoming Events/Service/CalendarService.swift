//
//  CalendarService.swift
//  Upcoming Events
//
//  Created by Daniel Husiuk on 28.11.2026.
//

import Foundation
import EventKit

protocol CalendarServiceProtocol: Sendable {
    func fetchEvents(from start: Date, to end: Date) async throws -> [UpcomingEvent]
}

final class CalendarService: CalendarServiceProtocol {

    private let store = EKEventStore()
    private var accessRequest: Task<Bool, Error>?

    func fetchEvents(from start: Date, to end: Date) async throws -> [UpcomingEvent] {
        guard try await hasCalendarAccess() else { throw CalendarAccessError() }

        var eventsByID: [String: UpcomingEvent] = [:]
        var queryStart = start
        
        while queryStart < end {
            try Task.checkCancellation()
            let nextYear = Calendar(identifier: .gregorian).date(byAdding: .year, value: 1, to: queryStart)
            let queryEnd = min(nextYear ?? end, end)
            let predicate = store.predicateForEvents(withStart: queryStart, end: queryEnd, calendars: nil)
            
            for event in store.events(matching: predicate) {
                let item = makeEvent(from: event)
                eventsByID[item.id] = item
            }
            queryStart = queryEnd
        }
        return Array(eventsByID.values)
    }

    private func hasCalendarAccess() async throws -> Bool {
        let status = EKEventStore.authorizationStatus(for: .event)
        if status == .denied || status == .restricted { return false }
        
        if #available(iOS 17.0, *) {
            if status == .fullAccess { return true }
        } else if status == .authorized {
            return true
        }

        if let accessRequest { return try await accessRequest.value }
        let request = Task {
            if #available(iOS 17.0, *) {
                return try await store.requestFullAccessToEvents()
            }
            return try await store.requestAccess(to: .event)
        }
        
        accessRequest = request
        defer { accessRequest = nil }
        return try await request.value
    }

    private func makeEvent(from event: EKEvent) -> UpcomingEvent {
        var id = event.calendarItemIdentifier
        if let occurrence = event.occurrenceDate {
            id += "/\(occurrence.timeIntervalSinceReferenceDate)"
        }
        
        return UpcomingEvent(
            id: id,
            title: event.title ?? "Untitled event",
            notes: event.notes ?? "",
            startDate: event.startDate,
            endDate: event.endDate
        )
    }
}

private struct CalendarAccessError: LocalizedError {

    var errorDescription: String? {
        "Calendar access is unavailable. Check calendar access for Upcoming Events in Settings."
    }
}
