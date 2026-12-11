// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: 7264e68c-1e1b-4ca5-9e8a-371e879994ca
// COMPONENT: Canonical reading-data location
// PURPOSE: Move legacy app data once and finish resumable metadata relocation before stores open.
// FLOW: App startup -> directory preparation -> bounded metadata migration -> normal stores.
import Foundation

enum ReadingDataDirectory
{
    private static let lock = NSLock()
    private static let markerName = ".monoleaf-migration-pending"

    static func canonical(in support: URL) -> URL
    {
        support.appendingPathComponent("Monoleaf", isDirectory: true)
    }

    /// This spelling is retained only to find data from published installations.
    static func legacy(in support: URL) -> URL
    {
        support.appendingPathComponent("MonoMark", isDirectory: true)
    }

    /// Complete migration before any normal store opens. Failures preserve data and keep the retry marker.
    static func prepare(in support: URL) throws -> URL
    {
        try lock.withLock
        {
            let directory = canonical(in: support)
            let previous = legacy(in: support)
            let manager = FileManager.default
            guard !(manager.fileExists(atPath: directory.path) && manager.fileExists(atPath: previous.path))
            else
            {
                throw ReadingDataFailure.conflictingLocations
            }
            try prepareDirectory(directory, previous: previous)
            let marker = directory.appendingPathComponent(markerName)
            if manager.fileExists(atPath: marker.path)
            {
                try ReadingDataRelocator.relocate(in: directory, from: previous, to: directory)
                try manager.removeItem(at: marker)
            }
            return directory
        }
    }

    private static func prepareDirectory(_ directory: URL, previous: URL) throws
    {
        let manager = FileManager.default
        if manager.fileExists(atPath: directory.path)
        {
            try requireDirectory(directory)
            return
        }
        if manager.fileExists(atPath: previous.path)
        {
            try requireDirectory(previous)
            // A crash after the atomic rename leaves this marker available for the next startup.
            try Data("1".utf8).write(to: previous.appendingPathComponent(markerName), options: .atomic)
            try manager.moveItem(at: previous, to: directory)
            return
        }
        try manager.createDirectory(at: directory, withIntermediateDirectories: true)
    }

    private static func requireDirectory(_ url: URL) throws
    {
        guard try url.resourceValues(forKeys: [.isDirectoryKey]).isDirectory == true
        else
        {
            throw ReadingDataFailure.invalidDirectory
        }
    }

    static func relocatedPath(_ path: String, from previous: URL, to directory: URL) -> String
    {
        let old = previous.standardizedFileURL.path
        guard path == old || path.hasPrefix(old + "/")
        else
        {
            return path
        }
        return directory.standardizedFileURL.path + path.dropFirst(old.count)
    }
}
