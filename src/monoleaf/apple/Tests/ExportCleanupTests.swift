// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: c9618369-6762-4d9f-b7ae-a87af7318a13
// COMPONENT: Conditional post-export cleanup contracts
// PURPOSE: Preserve unexported data, concurrent edits and reversible cleanup in actual SQLite.
import Foundation
import Testing
@testable import MonoleafCore

struct ExportCleanupTests
{
    private func store() throws -> AnnotationStore
    {
        try AnnotationStore(url: FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString).appendingPathComponent("annotations.sqlite"))
    }

    private func seed(_ store: AnnotationStore) async throws -> ReadingNotes
    {
        let mark = ReadingAnnotation(anchors: [TextAnchor(
            blockID: "a",
            quote: "A sentence",
            prefix: "",
            suffix: "",
            start: 0
        )])
        try await store.put(mark, document: "doc", path: "/example.md")
        try await store.writeNotes("Saved notes", format: "plain", expected: "", document: "doc", path: "/example.md")
        return try await store.load(document: "doc", path: "/example.md")
    }

    @Test func annotationsOnlyCleanupPreservesUnexportedNotes() async throws
    {
        let database = try store()
        let snapshot = try await seed(database)
        try await database.replaceExportedData(
            ReadingNotes(),
            expected: snapshot,
            includeAnnotations: true,
            includeNotes: false,
            document: "doc",
            path: "/example.md"
        )
        let saved = try await database.load(document: "doc", path: "/example.md")
        #expect(saved.annotations.isEmpty)
        #expect(saved.text == snapshot.text)
        #expect(saved.format == "plain")
    }

    @Test func notesOnlyCleanupPreservesUnexportedAnnotations() async throws
    {
        let database = try store()
        let snapshot = try await seed(database)
        try await database.replaceExportedData(
            ReadingNotes(format: "plain"),
            expected: snapshot,
            includeAnnotations: false,
            includeNotes: true,
            document: "doc",
            path: "/example.md"
        )
        let saved = try await database.load(document: "doc", path: "/example.md")
        #expect(saved.annotations == snapshot.annotations)
        #expect(saved.text.isEmpty)
    }

    @Test func concurrentNotesPreventPartialCleanup() async throws
    {
        let database = try store()
        let snapshot = try await seed(database)
        try await database.writeNotes(
            "New notes",
            format: "plain",
            expected: snapshot.text,
            document: "doc",
            path: "/example.md"
        )
        await #expect(throws: AnnotationFailure.notesConflict)
        {
            try await database.replaceExportedData(
                ReadingNotes(),
                expected: snapshot,
                includeAnnotations: true,
                includeNotes: true,
                document: "doc",
                path: "/example.md"
            )
        }
        let saved = try await database.load(document: "doc", path: "/example.md")
        #expect(saved.annotations == snapshot.annotations)
        #expect(saved.text == "New notes")
    }

    @Test func cleanupCanBeUndoneUntilNewDataIsWritten() async throws
    {
        let database = try store()
        let snapshot = try await seed(database)
        let empty = ReadingNotes(format: snapshot.format)
        try await database.replaceExportedData(
            empty,
            expected: snapshot,
            includeAnnotations: true,
            includeNotes: true,
            document: "doc",
            path: "/example.md"
        )
        #expect(try await database.load(document: "doc", path: "/example.md") == empty)
        try await database.replaceExportedData(
            snapshot,
            expected: empty,
            includeAnnotations: true,
            includeNotes: true,
            document: "doc",
            path: "/example.md"
        )
        #expect(try await database.load(document: "doc", path: "/example.md") == snapshot)
    }

    @Test func oldSettingsKeepNeverCleanupAndPolicyRoundTrips() throws
    {
        for (source, expected) in [("{}", "never"), (#"{"exportCleanup":"always"}"#, "always")]
        {
            let preferences = try JSONDecoder().decode(ReaderPreferences.self, from: Data(source.utf8))
            let object = try JSONSerialization.jsonObject(with: JSONEncoder().encode(preferences)) as? [String: Any]
            #expect(object?["exportCleanup"] as? String == expected)
        }
    }

    @MainActor private func controller() async throws -> AnnotationController
    {
        let model = AnnotationController(databaseURL: FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString).appendingPathComponent("annotations.sqlite"))
        model.open(document: "doc", path: "/example.md")
        await model.waitForLoad()
        model.editNotes("Saved notes")
        #expect(await model.drain())
        return model
    }

    @MainActor private func snapshot(_ model: AnnotationController) -> ReadingCleanupSnapshot
    {
        ReadingCleanupSnapshot(
            notes: model.currentNotes,
            includeAnnotations: true,
            includeNotes: true,
            documentToken: model.documentToken,
            filename: "example.md"
        )
    }

    @MainActor @Test func draftWrittenDuringCleanupSurvivesAndDisablesUndo() async throws
    {
        let model = try await controller()
        #expect(model.clearExportedData(snapshot(model)))
        model.editNotes("New draft after export")
        #expect(await model.drain())
        #expect(model.text == "New draft after export")
        #expect(!model.canUndoExportCleanup)
        #expect(try await model.store?.load(document: "doc", path: "/example.md").text == "New draft after export")
    }

    @MainActor @Test func newerDraftBeforeCleanupIsKept() async throws
    {
        let model = try await controller()
        let exported = snapshot(model)
        model.editNotes("New draft")
        #expect(!model.clearExportedData(exported))
        #expect(await model.drain())
        #expect(!model.clearExportedData(exported))
        #expect(model.text == "New draft")
    }

    @MainActor @Test func controllerCleanupAndUndoAreDurable() async throws
    {
        let model = try await controller()
        let exported = snapshot(model)
        #expect(model.clearExportedData(exported))
        #expect(await model.drain())
        #expect(model.text.isEmpty)
        #expect(model.canUndoExportCleanup)
        model.undoExportCleanup()
        #expect(await model.drain())
        #expect(model.text == exported.notes.text)
        #expect(!model.canUndoExportCleanup)
        #expect(try await model.store?.load(document: "doc", path: "/example.md").text == exported.notes.text)
    }

    @MainActor @Test func staleControllerCleanupKeepsConcurrentSavedDataAndLocalSnapshot() async throws
    {
        let model = try await controller()
        let exported = snapshot(model)
        try await model.store?.writeNotes(
            "Another writer",
            format: "markdown",
            expected: "Saved notes",
            document: "doc",
            path: "/example.md"
        )
        #expect(model.clearExportedData(exported))
        #expect(!(await model.drain()))
        #expect(model.text == exported.notes.text)
        #expect(!model.canUndoExportCleanup)
        #expect(try await model.store?.load(document: "doc", path: "/example.md").text == "Another writer")
    }
}
