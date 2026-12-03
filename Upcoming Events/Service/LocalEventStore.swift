//
//  LocalEventStore.swift
//  Upcoming Events
//
//  Created by Daniel Husiuk on 30.11.2026.
//

import Foundation

struct LocalEventStore {
    let directory: URL
    private let fileManagerService: FileManagerProtocol

    init(
        directory: URL = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0],
        fileManagerService: FileManagerProtocol = FileManagerService()
    ) {
        self.directory = directory
        self.fileManagerService = fileManagerService
    }

    func events(in list: EventList) throws -> [UpcomingEvent] {
        do {
            let data = try Data(contentsOf: file(for: list))
            return try JSONDecoder().decode([UpcomingEvent].self, from: data)
        } catch let error as CocoaError where error.code == .fileReadNoSuchFile {
            return []
        }
    }

    @discardableResult
    func save(_ event: UpcomingEvent, in list: EventList) throws -> [UpcomingEvent] {
        var events = try events(in: list)
        
        if let index = events.firstIndex(where: { $0.id == event.id }) {
            events[index] = event
        } else {
            events.append(event)
        }
        
        let data = try JSONEncoder().encode(events)
        try fileManagerService.createDirectory(at: directory)
        try data.write(to: file(for: list), options: .atomic)
        return events
    }

    private func file(for list: EventList) -> URL {
        directory.appendingPathComponent(list == .shared ? "shared-events.json" : "my-events.json")
    }
}
