//
//  MainViewModel.swift
//  Upcoming Events
//
//  Created by Daniel Husiuk on 25.11.2026.
//

import UIKit
import EventKit

struct EventRow: Equatable {
    let event: UpcomingEvent
    let countdown: String
    let shareText: String
}

struct EventSection: Equatable {
    let title: String
    let rows: [EventRow]
}

enum MainViewModelNotification {
    case calendarChanged
    case didEnterBackground
}

final class MainViewModel {

    let list: EventList
    private let store: LocalEventStore
    private let calendarService: CalendarServiceProtocol
    private let calendar: Calendar
    private let headerFormatter: DateIntervalFormatter
    
    private var calendarEvents: [UpcomingEvent] = []
    private var localEvents: [UpcomingEvent] = []
    private var events: [UpcomingEvent] { calendarEvents + localEvents }

    private(set) var range: EventRange = .week
    private(set) var customDate: Date
    private(set) var loadErrorMessage: String?
    
    var onEvent: ((MainViewModelNotification) -> Void)?
    private var notificationObservers: [NSObjectProtocol] = []

    init(
        list: EventList,
        calendarService: CalendarServiceProtocol,
        store: LocalEventStore,
        now: Date = Date(),
        calendar: Calendar = .autoupdatingCurrent
    ) {
        self.list = list
        self.store = store
        self.calendarService = calendarService
        self.calendar = calendar
        customDate = calendar.dateInterval(of: .minute, for: now.addingTimeInterval(3_600))?.start ?? now

        headerFormatter = DateIntervalFormatter()
        headerFormatter.locale = .autoupdatingCurrent
        headerFormatter.calendar = calendar
        headerFormatter.timeZone = calendar.timeZone
        headerFormatter.dateTemplate = "MMMdyyyy"
    }
    
    deinit {
        notificationObservers.forEach(NotificationCenter.default.removeObserver)
    }

    func select(_ range: EventRange) {
        self.range = range
    }

    func selectCustomDate(_ date: Date) {
        customDate = date
    }

    func defaultEventDate(now: Date = Date()) -> Date {
        range == .custom ? customDate : now.addingTimeInterval(3_600)
    }

    func add(_ event: UpcomingEvent) throws {
        localEvents = try store.save(event, in: list)
    }

    func importEvent(_ event: UpcomingEvent, at now: Date = Date()) throws {
        guard event.endDate > now else { throw EventImportError.ended }
        try add(event)
    }

    func loadEvents(at now: Date = Date()) async {
        let today = calendar.startOfDay(for: now)
        loadErrorMessage = nil
        do {
            localEvents = try store.events(in: list)
        } catch {
            loadErrorMessage = "Saved events could not be loaded."
        }
        guard list == .mine else { return }
        
        guard let end = rangeEnd(from: today), end > now else {
            calendarEvents = []
            return
        }

        do {
            let result = try await calendarService.fetchEvents(from: today, to: end)
            guard !Task.isCancelled else { return }
            calendarEvents = result
        } catch {
            guard !Task.isCancelled else { return }
            calendarEvents = []
            loadErrorMessage = error.localizedDescription
        }
    }

    func sections(at now: Date = Date()) -> [EventSection] {
        let today = calendar.startOfDay(for: now)
        guard let end = rangeEnd(from: today), end > now else { return [] }

        let visibleEvents = events.filter { $0.endDate > now && $0.startDate < end }
            .sorted { $0.startDate < $1.startDate }
        
        let weeks = Dictionary(grouping: visibleEvents) { event in
            let day = calendar.startOfDay(for: max(today, event.startDate))
            let offset = calendar.dateComponents([.day], from: today, to: day).day ?? 0
            return offset / 7
        }

        return weeks.keys.sorted().compactMap { week in
            guard let start = calendar.date(byAdding: .day, value: week * 7, to: today),
                  let lastDay = calendar.date(byAdding: .day, value: 6, to: start),
                  let events = weeks[week] else { return nil }

            return EventSection(
                title: headerFormatter.string(from: start, to: lastDay),
                rows: events.map { makeRow(for: $0, at: now) }
            )
        }
    }

    func nextUpdate(after now: Date) -> Date {
        let today = calendar.startOfDay(for: now)
        let midnight = calendar.dateInterval(of: .day, for: now)?.end ?? now.addingTimeInterval(60)
        guard let filterEnd = rangeEnd(from: today), filterEnd > now else { return midnight }

        return events.reduce(midnight) { next, event in
            guard event.startDate < filterEnd, event.endDate > now else { return next }
            
            let target = event.startDate > now ? event.startDate : event.endDate
            let remaining = target.timeIntervalSince(now)
            let precision: TimeInterval = remaining >= 86_400 ? 3_600 : 60
            let delay = remaining < 60 ? remaining : remaining.truncatingRemainder(dividingBy: precision)
            return min(next, now.addingTimeInterval(delay + 0.05), filterEnd)
        }
    }

    private func rangeEnd(from today: Date) -> Date? {
        switch range {
        case .week:
            return calendar.date(byAdding: .day, value: 7, to: today)
        case .month:
            return calendar.date(byAdding: .month, value: 1, to: today)
        case .year:
            return calendar.date(byAdding: .year, value: 1, to: today)
        case .custom:
            return calendar.dateInterval(of: .minute, for: customDate)?.end
        }
    }

    private func makeRow(for event: UpcomingEvent, at now: Date) -> EventRow {
        let started = event.startDate <= now
        let remaining = (started ? event.endDate : event.startDate).timeIntervalSince(now)
        let duration = countdownText(for: remaining)

        return EventRow(
            event: event,
            countdown: started ? "Ends in \(duration)" : duration,
            shareText: started
                ? "My event: “\(event.title)” ends in \(duration)."
                : "I have “\(event.title)” in \(duration)."
        )
    }

    private func countdownText(for interval: TimeInterval) -> String {
        let minutes = max(0, Int(interval / 60))
        let hours = minutes / 60
        let days = hours / 24

        if days > 0 {
            let remainder = hours % 24
            return remainder == 0 ? "\(days) day\(days == 1 ? "" : "s")" : "\(days)d \(remainder)h"
        }
        if hours > 0 {
            let remainder = minutes % 60
            return remainder == 0 ? "\(hours) hour\(hours == 1 ? "" : "s")" : "\(hours)h \(remainder)m"
        }
        if minutes > 0 {
            return "\(minutes) min"
        }
        return "less than a min"
    }
    
    func observeCalendarChanges() {
        let center = NotificationCenter.default
        var notifications: [Notification.Name] = [
            .NSCalendarDayChanged,
            UIApplication.didBecomeActiveNotification,
            UIApplication.significantTimeChangeNotification
        ]
        if list == .mine {
            notifications.append(.EKEventStoreChanged)
        }
        
        for name in notifications {
            let observer = center.addObserver(
                forName: name,
                object: nil,
                queue: .main
            ) { [weak self] _ in
                self?.onEvent?(.calendarChanged)
            }
            notificationObservers.append(observer)
        }
        
        let backgroundObserver = center.addObserver(
            forName: UIApplication.didEnterBackgroundNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.onEvent?(.didEnterBackground)
        }
        notificationObservers.append(backgroundObserver)
    }
}
