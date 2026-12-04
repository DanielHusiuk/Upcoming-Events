//
//  EventShareCode.swift
//  Upcoming Events
//
//  Created by Daniel Husiuk on 30.11.2026.
//

import Foundation

enum EventShareCode {
    private static let prefix = "UE1."

    static func encode(_ event: UpcomingEvent) throws -> String {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .secondsSince1970
        
        let data = try encoder.encode(event)
        return prefix + data.base64EncodedString()
    }

    static func decode(_ message: String) throws -> UpcomingEvent {
        let code = message.split(whereSeparator: \.isWhitespace).last
        guard let code, code.hasPrefix(prefix),
              let data = Data(base64Encoded: String(code.dropFirst(prefix.count))) else {
            throw EventImportError.invalidCode
        }

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .secondsSince1970
        
        guard let event = try? decoder.decode(UpcomingEvent.self, from: data),
              !event.id.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
              !event.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
              event.startDate >= .distantPast, event.endDate <= .distantFuture,
              event.startDate <= event.endDate else {
            throw EventImportError.invalidCode
        }
        return event
    }
}

enum EventImportError: LocalizedError {
    case invalidCode
    case ended

    var errorDescription: String? {
        switch self {
        case .invalidCode: "Use an event code shared by this version of Upcoming Events."
        case .ended: "This event has already ended."
        }
    }
}
