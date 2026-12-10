// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: ae6b949b-565c-4eae-958b-2408ddc39527
// COMPONENT: Atomic annotation bulk-operation contracts
// PURPOSE: Clear and restore one document without losing notes or concurrent edits.
import Foundation
import Testing
@testable import MonoleafCore

@MainActor
struct AnnotationBulkTests
{
    private func database() -> URL
    {
        FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
            .appendingPathComponent("annotations.sqlite")
    }

    private func annotation() -> ReadingAnnotation
    {
        ReadingAnnotation(anchors: [TextAnchor(
            blockID: "b",
            quote: "Selected source",
            prefix: "",
            suffix: "",
            start: 0
        )])
    }

    @Test func clearAndRestoreKeepNotesAndOtherFilesUnchanged() async throws
    {
        let store = try AnnotationStore(url: database())
        let mark = annotation()
        let other = annotation()
        try await store.put(mark, document: "one", path: "/one.md")
        try await store.put(other, document: "two", path: "/two.md")
        try await store.writeNotes(
            "# Retain this note",
            format: "markdown",
            expected: "",
            document: "one",
            path: "/one.md"
        )
        try await store.removeAll(expected: [mark], document: "one", path: "/one.md")
        let cleared = try await store.load(document: "one", path: "/one.md")
        #expect(cleared.annotations.isEmpty)
        #expect(cleared.text == "# Retain this note")
        #expect(try await store.load(document: "two", path: "/two.md").annotations == [other])
        try await store.restoreAll([mark], document: "one", path: "/one.md")
        #expect(try await store.load(document: "one", path: "/one.md").annotations == [mark])
    }

    @Test func aConcurrentEditRejectsTheWholeClear() async throws
    {
        let url = database()
        let store = try AnnotationStore(url: url)
        let second = try AnnotationStore(url: url)
        let mark = annotation()
        try await store.put(mark, document: "one", path: "/one.md")
        var edited = mark
        edited.comment = "Another reader changed this"
        try await second.put(edited, document: "one", path: "/one.md")
        await #expect(throws: AnnotationFailure.notesConflict)
        {
            try await store.removeAll(expected: [mark], document: "one", path: "/one.md")
        }
        #expect(try await store.load(document: "one", path: "/one.md").annotations == [edited])
    }

    @Test func undoCannotOverwriteNewAnnotations() async throws
    {
        let store = try AnnotationStore(url: database())
        let old = annotation()
        let new = annotation()
        try await store.put(new, document: "one", path: "/one.md")
        await #expect(throws: AnnotationFailure.notesConflict)
        {
            try await store.restoreAll([old], document: "one", path: "/one.md")
        }
        #expect(try await store.load(document: "one", path: "/one.md").annotations == [new])
    }

    @Test func controllerOffersUndoAfterTheDurableClear() async throws
    {
        let url = database()
        let model = AnnotationController(databaseURL: url)
        model.open(document: "one", path: "/one.md")
        await model.waitForLoad()
        model.update(annotation())
        model.editNotes("Keep notes")
        #expect(await model.drain())
        let saved = model.records
        model.clearAllAnnotations()
        #expect(await model.drain())
        #expect(model.records.isEmpty)
        #expect(model.canUndoClear)
        model.undoClearAnnotations()
        #expect(await model.drain())
        #expect(model.records == saved)
        #expect(!model.canUndoClear)
        #expect(try await AnnotationStore(url: url).load(document: "one", path: "/one.md").text == "Keep notes")
    }

    @Test func staleControllerClearPreservesItsDraftAndReportsConflict() async throws
    {
        let url = database()
        let model = AnnotationController(databaseURL: url)
        model.open(document: "one", path: "/one.md")
        await model.waitForLoad()
        model.update(annotation())
        #expect(await model.drain())
        let snapshot = model.records
        var changed = try #require(snapshot.first)
        changed.comment = "Concurrent review"
        try await AnnotationStore(url: url).put(changed, document: "one", path: "/one.md")
        model.clearAllAnnotations()
        #expect(!(await model.drain()))
        #expect(model.records == snapshot)
        #expect(!model.canUndoClear)
        #expect(!model.bulkOperation)
        #expect(try await AnnotationStore(url: url).load(document: "one", path: "/one.md").annotations == [changed])
    }
}
