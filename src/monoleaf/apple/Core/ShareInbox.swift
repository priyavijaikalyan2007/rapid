// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// Repository: rapid
// File GUID: 5bf4b81a-4f6b-4415-b04f-2927659b886a
// Created: 2026
// COMPONENT: Monoleaf shared Markdown inbox
// PURPOSE: Keep user-selected files and links available after the provider revokes its temporary grant.
// RELATES: ShareViewController.swift, MobileReaderTabs.swift
// FLOW: Validated item -> atomic publication in the app group -> one foreground reader.
import Foundation

struct ShareInbox: Sendable
{
    let directory: URL
    static let limit = 16 * 1024 * 1024
    private static let linkName = "source.url"
    static let linkLimit = 8192

    static var shared: ShareInbox?
    {
        guard let root = FileManager.default.containerURL(
            forSecurityApplicationGroupIdentifier: "group.us.outcrop.MonoMark"
        ) else
        {
            return nil
        }
        return ShareInbox(directory: root.appendingPathComponent("Incoming"))
    }

    static func accepts(_ name: String) -> Bool
    {
        !name.isEmpty && !name.contains("/") && !name.contains("\\") && !name.utf8.contains(0) &&
            name.utf8.count <= 255 && ["md", "markdown", "mdown"]
            .contains((name as NSString).pathExtension.lowercased())
    }

    func enqueue(link: String) throws
    {
        guard link.utf8.count <= Self.linkLimit
        else
        {
            throw RemoteMarkdownFailure.invalidURL
        }
        let source = try RemoteMarkdownLocation.resolve(link)
        let data = Data(source.absoluteString.utf8)
        guard data.count <= Self.linkLimit
        else
        {
            throw RemoteMarkdownFailure.invalidURL
        }
        try publish(Self.linkName, data: data)
    }

    func enqueue(name: String, data: Data) throws
    {
        guard Self.accepts(name), data.count <= Self.limit, String(data: data, encoding: .utf8) != nil
        else
        {
            throw ReaderFailure.unavailable
        }
        try publish(name, data: data)
    }

    /// A reader sees either a complete directory or no item, even when the app is active beside Safari.
    private func publish(_ name: String, data: Data) throws
    {
        let manager = FileManager.default
        let id = UUID().uuidString
        let staging = directory.appendingPathComponent("." + id)
        try manager.createDirectory(at: directory, withIntermediateDirectories: true)
        guard try pending().count < 8
        else
        {
            throw ReaderFailure.invalidStore
        }
        try manager.createDirectory(at: staging, withIntermediateDirectories: false)
        do
        {
            try data.write(to: staging.appendingPathComponent(name), options: .completeFileProtection)
            try manager.moveItem(at: staging, to: directory.appendingPathComponent(id))
        }
        catch
        {
            try? manager.removeItem(at: staging)
            throw error
        }
    }

    private func pending() throws -> [URL]
    {
        let entries = try FileManager.default.contentsOfDirectory(
            at: directory, includingPropertiesForKeys: [.creationDateKey]
        )
        return try entries.filter
        {
            UUID(uuidString: $0.lastPathComponent) != nil
        }.sorted
        {
            let left = try $0.resourceValues(forKeys: [.creationDateKey]).creationDate ?? .distantPast
            let right = try $1.resourceValues(forKeys: [.creationDateKey]).creationDate ?? .distantPast
            return left < right
        }
    }

    /// The app serializes consumption across windows. Never treat a provider string as a local path.
    func takeNext(documents: URL) throws -> URL?
    {
        let manager = FileManager.default
        guard manager.fileExists(atPath: directory.path), let item = try pending().first
        else
        {
            return nil
        }
        let files = try manager.contentsOfDirectory(at: item, includingPropertiesForKeys: [.isRegularFileKey])
        guard files.count == 1, let file = files.first, DocumentAccess.contains(file, in: directory),
              try file.resourceValues(forKeys: [.isRegularFileKey]).isRegularFile == true
        else
        {
            throw ReaderFailure.unavailable
        }
        if file.lastPathComponent == Self.linkName
        {
            let bytes = try DocumentAccess.boundedRead(file, limit: Self.linkLimit)
            let source = try RemoteMarkdownLocation.resolve(String(decoding: bytes, as: UTF8.self))
            try manager.removeItem(at: item)
            return source
        }
        guard Self.accepts(file.lastPathComponent)
        else
        {
            throw ReaderFailure.unavailable
        }
        let folder = documents.appendingPathComponent("Shared")
        try manager.createDirectory(at: folder, withIntermediateDirectories: true)
        let target = folder.appendingPathComponent(item.lastPathComponent)
        try manager.moveItem(at: item, to: target)
        return target.appendingPathComponent(file.lastPathComponent)
    }
}
