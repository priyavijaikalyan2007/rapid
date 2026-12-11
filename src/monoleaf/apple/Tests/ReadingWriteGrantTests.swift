// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: ba2d2b0c-6a56-4bae-ae83-aa1b24690ab6
// COMPONENT: Explicit export grant persistence contracts
// PURPOSE: Preserve approved write access without changing reader grants or tab positions.
import Foundation
import Testing
@testable import MonoleafCore

struct ReadingWriteGrantTests
{
    @Test func oldReadingMetadataNeedsNoWriteGrant() throws
    {
        let data = Data(#"{"id":"one","path":"/tmp/A.md","accessedAt":1,"anchor":"","offset":0,"progress":0,"zoom":1}"#
            .utf8)
        let restored = try JSONDecoder().decode(ReadingState.self, from: data)
        #expect(restored.writeBookmark == nil)
    }

    @Test func writeGrantSurvivesMetadataRoundTrip() throws
    {
        var state = ReadingState(id: "one", path: "/tmp/A.md", accessedAt: 1)
        state.writeBookmark = Data([1, 2, 3])
        let restored = try JSONDecoder().decode(ReadingState.self, from: JSONEncoder().encode(state))
        #expect(restored.writeBookmark == state.writeBookmark)
    }

    @Test func newerDurableWriteGrantSurvivesStaleTabRestoration()
    {
        var tab = ReadingState(id: "one", path: "/tmp/A.md", accessedAt: 1)
        tab.anchor = "chapter"
        tab.offset = 34
        var stored = tab
        stored.updatedAt = 2
        stored.anchor = ""
        stored.writeBookmark = Data([7])
        let restored = ReadingState.latestForRestore(snapshot: tab, stored: stored)
        #expect(restored?.writeBookmark == stored.writeBookmark && restored?.anchor == "chapter" && restored?
            .offset == 34)
    }

    @Test func newerTabGrantWinsAndMissingGrantsDoNotEraseExistingAccess()
    {
        var tab = ReadingState(id: "one", path: "/tmp/A.md", accessedAt: 2)
        tab.writeBookmark = Data([8])
        var stored = tab
        stored.accessedAt = 1
        stored.writeBookmark = Data([7])
        #expect(ReadingState.latestForRestore(snapshot: tab, stored: stored)?.writeBookmark == Data([8]))
        stored.updatedAt = 3
        stored.writeBookmark = nil
        #expect(ReadingState.latestForRestore(snapshot: tab, stored: stored)?.writeBookmark == Data([8]))
    }

    @Test func unrelatedDocumentCannotSupplyWriteGrant()
    {
        let tab = ReadingState(id: "one", path: "/tmp/A.md", accessedAt: 1)
        var stored = ReadingState(id: "two", path: "/tmp/B.md", accessedAt: 2)
        stored.writeBookmark = Data([9])
        #expect(ReadingState.latestForRestore(snapshot: tab, stored: stored)?.writeBookmark == nil)
    }

    @Test func anotherTabsNewerCheckpointKeepsApprovedWriteAccess() throws
    {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        let store = try HistoryStore(url: root.appendingPathComponent("history.sqlite"))
        var approved = ReadingState(id: "one", path: "/tmp/A.md", accessedAt: 1)
        approved.writeBookmark = Data([7])
        try store.record(approved)
        var otherTab = ReadingState(id: "one", path: "/tmp/A.md", accessedAt: 2)
        otherTab.anchor = "later"
        try store.record(otherTab)
        let restored = try store.state(id: "one")
        #expect(restored?.writeBookmark == approved.writeBookmark && restored?.anchor == "later")
    }
}
