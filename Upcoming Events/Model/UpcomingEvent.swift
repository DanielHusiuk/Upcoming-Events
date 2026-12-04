//
//  UpcomingEvent.swift
//  Upcoming Events
//
//  Created by Daniel Husiuk on 25.11.2026.
//

import Foundation

struct UpcomingEvent: Codable, Equatable, Sendable {
    let id: String
    let title: String
    let notes: String
    let startDate: Date
    let endDate: Date
}

enum EventList: String, CaseIterable {
    case mine = "My Events"
    case shared = "Shared Events"
}

enum EventRange: String, CaseIterable {
    case week = "Week"
    case month = "Month"
    case year = "Year"
    case custom = "Custom"
}
