// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// Repository: rapid
// File GUID: 15dc743e-a030-4834-9509-4a2f8e326403
// Created: 2026
// COMPONENT: Mobile share handoff tests
// PURPOSE: Exercise the file boundary between the extension and the app.
// RELATES: ShareInbox.swift
// FLOW: Provider input -> private queue -> one reader tab per item.
import Foundation
import Testing
@testable import MonoleafCore

struct ShareInboxTests
{
    private let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    private var inbox: ShareInbox
    {
        ShareInbox(directory: root.appendingPathComponent("Incoming"))
    }

    private var documents: URL
    {
        root.appendingPathComponent("Documents")
    }

    @Test func browserLinkIsNormalizedAndConsumedOnlyOnce() throws
    {
        defer { try? FileManager.default.removeItem(at: root) }
        try inbox.enqueue(link: "https://github.com/org/docs/blob/main/Read%20Me.md#details")
        let url = try inbox.takeNext(documents: documents)
        #expect(url?.absoluteString == "https://raw.githubusercontent.com/org/docs/main/Read%20Me.md")
        #expect(try inbox.takeNext(documents: documents) == nil)
    }

    @Test func sameNamesSurviveProviderCleanupWithoutOverwriting() throws
    {
        defer { try? FileManager.default.removeItem(at: root) }
        try inbox.enqueue(name: "Guide.MD", data: Data("one".utf8))
        try inbox.enqueue(name: "Guide.MD", data: Data("two".utf8))
        let first = try #require(try inbox.takeNext(documents: documents))
        let second = try #require(try inbox.takeNext(documents: documents))
        #expect(first.lastPathComponent == "Guide.MD")
        #expect(DocumentAccess.contains(first, in: documents))
        #expect(try Set([Data(contentsOf: first), Data(contentsOf: second)]) == [Data("one".utf8), Data("two".utf8)])
    }

    @Test func unsupportedItemsLeaveNoPendingImport() throws
    {
        defer { try? FileManager.default.removeItem(at: root) }
        for input in ["http://example.org/a.md", "file:///a.md", "https://github.com/org/repo", "ordinary text"]
        {
            #expect(throws: (any Error).self) { try inbox.enqueue(link: input) }
        }
        for name in ["../a.md", "sub/a.md", "a.html", "a.txt", "/a.md"]
        {
            #expect(throws: (any Error).self) { try inbox.enqueue(name: name, data: Data()) }
        }
        #expect(throws: (any Error).self) { try inbox.enqueue(name: "file.md", data: Data([0xff])) }
        #expect(throws: (any Error).self) { try inbox.enqueue(name: "file.md", data: Data(count: 16777217)) }
        #expect(try inbox.takeNext(documents: documents) == nil)
    }

    @Test func failedLocalTransferIsRetryable() throws
    {
        defer { try? FileManager.default.removeItem(at: root) }
        try inbox.enqueue(name: "Guide.mdown", data: Data("# Heading".utf8))
        try Data().write(to: documents)
        #expect(throws: (any Error).self) { try inbox.takeNext(documents: documents) }
        try FileManager.default.removeItem(at: documents)
        #expect(try inbox.takeNext(documents: documents)?.lastPathComponent == "Guide.mdown")
    }

    @Test func aFullInboxPreservesEarlierSelections() throws
    {
        defer { try? FileManager.default.removeItem(at: root) }
        for index in 0 ..< 8
        {
            try inbox.enqueue(link: "https://example.org/doc-\(index).md")
        }
        #expect(throws: ReaderFailure.self) { try inbox.enqueue(link: "https://example.org/extra.md") }
        var names = Set<String>()
        while let item = try inbox.takeNext(documents: documents)
        {
            names.insert(item.lastPathComponent)
        }
        #expect(names == Set((0 ..< 8).map
            {
                "doc-\($0).md"
            }))
    }

    @Test func browserProviderPrefersTheLinkOverThePageTitle() async throws
    {
        let item = NSExtensionItem()
        let url = try #require(URL(string: "https://github.com/org/docs/blob/main/Guide.md"))
        item.attachments = [NSItemProvider(object: "Title" as NSString), NSItemProvider(object: url as NSURL)]
        let input = try await ShareInput.load([item])
        #expect(input.title == "Guide.md")
    }

    @Test func providerCopiesTheMarkdownFileBeforeAccessExpires() async throws
    {
        defer { try? FileManager.default.removeItem(at: root) }
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        let file = root.appendingPathComponent("Example.md")
        let content = Data("# Example".utf8)
        try content.write(to: file)
        let item = NSExtensionItem()
        item.attachments = [NSItemProvider(object: file as NSURL)]
        let input = try await ShareInput.load([item])
        try FileManager.default.removeItem(at: file)
        guard case .file(let name, let data) = input
        else
        {
            Issue.record("Expected a local document.")
            return
        }
        #expect(name == "Example.md" && data == content)
    }
}
