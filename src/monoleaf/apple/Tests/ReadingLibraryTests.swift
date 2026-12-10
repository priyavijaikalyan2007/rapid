// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: b58d1e0f-abd8-4062-b576-c1380360f97b
// COMPONENT: Complete saved-reading library contracts
// PURPOSE: Page metadata without reading source and retain notes independently of viewing history.
import Foundation
import Testing
@testable import MonoleafCore

struct ReadingLibraryTests
{
    private func base() -> URL
    {
        FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    }

    private func annotation() -> ReadingAnnotation
    {
        ReadingAnnotation(anchors: [TextAnchor(
            blockID: "b",
            quote: "A source phrase",
            prefix: "",
            suffix: "",
            start: 0
        )])
    }

    @Test func summariesIncludeOnlySavedDataAndPageLiteralSearches() async throws
    {
        let store = try AnnotationStore(url: base().appendingPathComponent("annotations.sqlite"))
        _ = try await store.load(document: "empty", path: "/books/empty.md")
        for i in 0 ..< 207
        {
            try await store.put(annotation(), document: "id-\(i)", path: String(format: "/books/%03d.md", i))
        }
        try await store.writeNotes(
            "# A note",
            format: "markdown",
            expected: "",
            document: "note",
            path: "/books/100%.md"
        )
        let first = try await store.summaries(limit: 100)
        let second = try await store.summaries(limit: 100, offset: 100)
        let last = try await store.summaries(limit: 100, offset: 200)
        #expect(first.count == 100 && second.count == 100 && last.count == 8)
        #expect(Set((first + second + last).map(\.id)).count == 208)
        #expect(!(first + second + last).contains
        {
            $0.path.hasSuffix("empty.md")
        })
        let literal = try await store.summaries(query: "%")
        #expect(literal.count == 1 && literal[0].hasNotes && literal[0].annotationCount == 0)
        #expect(try await store.summaries(filter: .notes).map(\.id) == ["note"])
        #expect(try await store.summaries(query: "BOOKS/206").map(\.id) == ["id-206"])
    }

    @Test func visiblePathBadgesRefreshAfterDeleteAndPreserveNotesAfterHistoryClear() async throws
    {
        let root = base()
        let store = try AnnotationStore(url: root.appendingPathComponent("annotations.sqlite"))
        let mark = annotation()
        try await store.put(mark, document: "one", path: "/books/one.md")
        try await store.writeNotes("Keep note", format: "plain", expected: "", document: "one", path: "/books/one.md")
        var summaries = try await store.summaries(paths: ["/books/one.md", "/books/missing.md"])
        #expect(summaries.count == 1 && summaries[0].annotationCount == 1 && summaries[0].hasNotes)
        try await store.removeAll(expected: [mark], document: "one", path: "/books/one.md")
        let history = try HistoryStore(url: root.appendingPathComponent("history.sqlite"))
        try history.record(ReadingState(id: "one", path: "/books/one.md", accessedAt: 1))
        try history.clear()
        summaries = try await store.summaries(paths: ["/books/one.md"])
        #expect(summaries[0].annotationCount == 0 && summaries[0].hasNotes)
        #expect(try await store.summaries().count == 1)
    }

    @Test func workspaceLibraryIncludesOlderKnownRootsAndExcludesEmptyOnes() async throws
    {
        let root = base()
        let notes = try AnnotationStore(url: root.appendingPathComponent("annotations.sqlite"))
        let workspaces = try WorkspaceStore(url: root.appendingPathComponent("workspaces.sqlite"))
        for i in 0 ..< 230
        {
            let folder = URL(fileURLWithPath: "/books/work-\(i)")
            try await workspaces.remember(WorkspaceRecord(folder: folder, accessedAt: Double(i)))
        }
        try await notes.put(annotation(), document: "old", path: "/books/work-0/annotated.md")
        try await notes.writeNotes(
            "Note",
            format: "plain",
            expected: "",
            document: "new",
            path: "/books/work-229/note.md"
        )
        try await notes.writeNotes(
            "Not this root",
            format: "plain",
            expected: "",
            document: "prefix",
            path: "/books/work-00/other.md"
        )
        let page = try await workspaces.readingPage(using: notes, limit: 1)
        #expect(page.records.map(\.record.path) == ["/books/work-229"])
        let second = try await workspaces.readingPage(using: notes, offset: try #require(page.nextOffset), limit: 1)
        #expect(second.records.map(\.record.path) == ["/books/work-0"])
        #expect(second.records[0].annotationCount == 1)
        #expect(second.records[0].fileCount == 1)
        #expect(try await workspaces.readingPage(using: notes, query: "work-0").records.count == 1)
    }

    @Test func restoredTabsKeepOrderDuplicatesPositionsAndGrantsWithoutWritingStart() throws
    {
        let name = "monoleaf-tabs-\(UUID())"
        let defaults = try #require(UserDefaults(suiteName: name))
        defer { defaults.removePersistentDomain(forName: name) }
        let store = DocumentTabsStore(defaults: defaults)
        var first = ReadingState(id: "one", path: "/book.md", accessedAt: 1)
        first.offset = 128
        first.anchor = "section-2"
        first.bookmark = Data([1, 2, 3])
        var second = first
        second.offset = 900
        store.save([first, second])
        #expect(DocumentTabsStore(defaults: defaults).load() == [first, second])
        #expect(store.load().allSatisfy
        {
            !$0.path.isEmpty
        })
        store.save([])
        #expect(store.load().isEmpty)
    }
}
