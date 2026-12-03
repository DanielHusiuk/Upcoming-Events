//
//  FileManagerService.swift
//  Upcoming Events
//
//  Created by Daniel Husiuk on 03.12.2026.
//

import Foundation

protocol FileManagerProtocol {
    func createDirectory(at url: URL) throws
}

struct FileManagerService: FileManagerProtocol {
    private let fileManager: FileManager

    init(fileManager: FileManager = .default) {
        self.fileManager = fileManager
    }

    func createDirectory(at url: URL) throws {
        try fileManager.createDirectory(at: url, withIntermediateDirectories: true)
    }
}
