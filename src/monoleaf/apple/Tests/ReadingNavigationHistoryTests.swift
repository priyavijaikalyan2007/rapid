// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// Repository: rapid
// File GUID: cc891d83-8645-48ad-9e88-5d1ba8152599
// Created: 2026
// COMPONENT: Unified reading navigation contracts
// PURPOSE: Preserve exact reading stops across headings and files without unbounded history.
import Foundation
import Testing
@testable import MonoleafCore

struct ReadingNavigationHistoryTests
{
    private func location(_ file: String, _ anchor: String, offset: Double = 0) -> ReadingState
    {
        var state = ReadingState(id: file, path: "/\(file).md", accessedAt: 1)
        state.anchor = anchor
        state.offset = offset
        state.rootPath = "/Workspace"
        state.bookmark = Data([1, 2])
        state.rootBookmark = Data([3, 4])
        return state
    }

    @Test func headingsAndFilesShareOneHistory()
    {
        var history = ReadingNavigationHistory()
        let start = location("A", "intro", offset: 37)
        let section = location("A", "chapter")
        let other = location("B", "table", offset: 12)
        history.record(start)
        history.record(section, from: start)
        history.record(other, from: section)
        #expect(history.move(-1, from: other) == section)
        #expect(history.move(-1, from: section) == start)
    }

    @Test func scrollingChangesTheDepartureWithoutAddingStops()
    {
        var history = ReadingNavigationHistory()
        history.record(location("A", "intro"))
        let scrolled = location("A", "paragraph", offset: 83)
        history.updateCurrent(scrolled)
        history.record(location("B", "top"), from: scrolled)
        #expect(history.count == 2 && history.move(-1, from: location("B", "top")) == scrolled)
    }

    @Test func newNavigationAfterBackReplacesForwardBranch()
    {
        var history = ReadingNavigationHistory()
        for anchor in ["one", "two", "three"]
        {
            history.record(location("A", anchor))
        }
        _ = history.move(-1, from: location("A", "three"))
        history.record(location("B", "replacement"))
        #expect(!history.canGoForward && history.count == 3)
    }

    @Test func repeatedLocationsAreCoalesced()
    {
        var history = ReadingNavigationHistory()
        history.record(location("A", "one"))
        history.record(location("A", "one"))
        #expect(history.count == 1 && !history.canGoBack)
    }

    @Test func boundedHistoryRetainsRecentStopsAndAccessReferences()
    {
        var history = ReadingNavigationHistory(capacity: 3)
        for anchor in ["one", "two", "three", "four"]
        {
            history.record(location("A", anchor))
        }
        _ = history.move(-1, from: location("A", "four"))
        let restored = history.move(-1, from: location("A", "three"))
        #expect(history.count == 3 && restored?.anchor == "two" && restored?.rootBookmark == Data([3, 4]))
    }

    @Test func candidateTraversalDoesNotMutateTheLiveHistoryOnFailure()
    {
        var live = ReadingNavigationHistory()
        live.record(location("A", "one"))
        live.record(location("B", "two"))
        var candidate = live
        _ = candidate.move(-1, from: location("B", "two"))
        #expect(live.canGoBack && !live.canGoForward && candidate.canGoForward)
    }
}
