// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: f7adc370-36c7-41d3-82b4-5aa64b5f19b7
// COMPONENT: Reading-data directory migration contracts
// PURPOSE: Preserve real SQLite data, cached files and restored paths during the product rename.
import Foundation
import Testing
@testable import MonoleafCore

struct ReadingDataDirectoryTests
{
    @Test func freshInstallCreatesOnlyTheCanonicalDirectory() throws
    {
        let support = temporarySupport()
        defer { try? FileManager.default.removeItem(at: support) }
        let result = try ReadingDataDirectory.prepare(in: support)
        #expect(result.lastPathComponent == "Monoleaf")
        #expect(FileManager.default.fileExists(atPath: result.path))
        #expect(!FileManager.default.fileExists(atPath: support.appendingPathComponent("MonoMark").path))
    }

    @Test func migratingMovesCompleteFilesWithoutChangingDocumentIdentity() throws
    {
        let support = temporarySupport()
        defer { try? FileManager.default.removeItem(at: support) }
        let legacy = try makeLegacy(in: support)
        let file = legacy.appendingPathComponent("Imported Documents/book.md")
        let identity = try DocumentAccess.identity(file)
        let result = try ReadingDataDirectory.prepare(in: support)
        let moved = result.appendingPathComponent("Imported Documents/book.md")
        #expect(try DocumentAccess.identity(moved) == identity)
        #expect(try String(contentsOf: moved, encoding: .utf8) == "# Synthetic imported document\n")
        #expect(try Data(contentsOf: result.appendingPathComponent("Remote Images/public.bin")) == Data([1, 2, 3]))
        #expect(!FileManager.default.fileExists(atPath: legacy.path))
    }

    @Test func historyAnnotationsAndWorkspacesSurviveWithRelocatedImportedPaths() async throws
    {
        let support = temporarySupport()
        defer { try? FileManager.default.removeItem(at: support) }
        let legacy = try makeLegacy(in: support)
        let original = try await seedStores(in: legacy)
        let result = try ReadingDataDirectory.prepare(in: support)
        let moved = original.relocated(from: legacy, to: result)
        let history = try HistoryStore(url: result.appendingPathComponent("history.sqlite"))
        #expect(try history.state(id: original.id) == moved)
        let annotations = try AnnotationStore(url: result.appendingPathComponent("annotations.sqlite"))
        let notes = try await annotations.load(document: "replacement-identity", path: moved.path)
        #expect(notes.text == "Synthetic note\nSecond paragraph")
        #expect(notes.annotations.first?.comment == "Synthetic comment")
        let workspaces = try WorkspaceStore(url: result.appendingPathComponent("workspaces.sqlite"))
        let record = try #require(await workspaces.recent().first)
        #expect(record.path == result.appendingPathComponent("Imported Documents").path)
        #expect(record.lastDocument == moved)
        #expect(moved.bookmark == original.bookmark)
    }

    @Test func preparingAgainPreservesDataAndDoesNotRecreateTheLegacyDirectory() async throws
    {
        let support = temporarySupport()
        defer { try? FileManager.default.removeItem(at: support) }
        let legacy = try makeLegacy(in: support)
        _ = try await seedStores(in: legacy)
        let first = try ReadingDataDirectory.prepare(in: support)
        let second = try ReadingDataDirectory.prepare(in: support)
        #expect(first == second)
        #expect(try HistoryStore(url: second.appendingPathComponent("history.sqlite"))
            .page(query: "", offset: 0, limit: 10).count == 1)
        #expect(!FileManager.default.fileExists(atPath: legacy.path))
    }

    @Test func conflictingFoldersFailWithoutOverwritingEitherCopy() throws
    {
        let support = temporarySupport()
        defer { try? FileManager.default.removeItem(at: support) }
        let legacy = try makeLegacy(in: support)
        let canonical = support.appendingPathComponent("Monoleaf")
        try FileManager.default.createDirectory(at: canonical, withIntermediateDirectories: true)
        try Data("Existing canonical copy".utf8).write(to: canonical.appendingPathComponent("keep.txt"))
        #expect(throws: ReadingDataFailure.conflictingLocations)
        {
            try ReadingDataDirectory.prepare(in: support)
        }
        #expect(try String(contentsOf: canonical.appendingPathComponent("keep.txt"), encoding: .utf8)
            == "Existing canonical copy")
        #expect(FileManager.default
            .fileExists(atPath: legacy.appendingPathComponent("Imported Documents/book.md").path))
    }

    @Test func settingAsideARecreatedLegacyFolderRestoresAccessToCurrentRecords() async throws
    {
        let support = temporarySupport()
        defer { try? FileManager.default.removeItem(at: support) }
        let current = ReadingDataDirectory.canonical(in: support)
        try FileManager.default.moveItem(at: makeLegacy(in: support), to: current)
        let saved = try await seedStores(in: current)
        let legacy = try makeLegacy(in: support)
        let previous = try await seedStores(in: legacy)
        #expect(throws: ReadingDataFailure.conflictingLocations)
        {
            try ReadingDataDirectory.prepare(in: support)
        }
        let backup = support.appendingPathComponent("Legacy backup")
        try FileManager.default.moveItem(at: legacy, to: backup)
        let reopened = try ReadingDataDirectory.prepare(in: support)
        #expect(reopened == current)
        let history = try HistoryStore(url: reopened.appendingPathComponent("history.sqlite"))
        #expect(try history.state(id: saved.id) == saved)
        let annotations = try AnnotationStore(url: reopened.appendingPathComponent("annotations.sqlite"))
        let notes = try await annotations.load(document: saved.id, path: saved.path)
        #expect(notes.text == "Synthetic note\nSecond paragraph")
        #expect(notes.annotations.first?.comment == "Synthetic comment")
        let archived = try HistoryStore(url: backup.appendingPathComponent("history.sqlite"))
        #expect(try archived.state(id: previous.id) == previous)
    }

    @Test func failedMetadataMigrationCanResumeAfterTheStoreIsRepaired() throws
    {
        let support = temporarySupport()
        defer { try? FileManager.default.removeItem(at: support) }
        let legacy = try makeLegacy(in: support)
        try Data("Invalid SQLite fixture".utf8).write(to: legacy.appendingPathComponent("history.sqlite"))
        #expect(throws: (any Error).self)
        {
            try ReadingDataDirectory.prepare(in: support)
        }
        let canonical = support.appendingPathComponent("Monoleaf")
        #expect(FileManager.default
            .fileExists(atPath: canonical.appendingPathComponent("Imported Documents/book.md").path))
        try FileManager.default.removeItem(at: canonical.appendingPathComponent("history.sqlite"))
        _ = try HistoryStore(url: canonical.appendingPathComponent("history.sqlite"))
        #expect(try ReadingDataDirectory.prepare(in: support) == canonical)
    }

    @Test func relocationKeepsExternalPathsAndPrefixLookalikesUnchanged() throws
    {
        let legacy = URL(fileURLWithPath: "/synthetic/MonoMark")
        let canonical = URL(fileURLWithPath: "/synthetic/Monoleaf")
        let external = ReadingState(id: "outside", path: "/book.md", accessedAt: 1)
        let lookalike = ReadingState(id: "similar", path: "/synthetic/MonoMark Backup/book.md", accessedAt: 2)
        #expect(external.relocated(from: legacy, to: canonical) == external)
        #expect(lookalike.relocated(from: legacy, to: canonical) == lookalike)
    }

    @Test func invalidDirectoryDoesNotBecomeANewEmptyStore() throws
    {
        let support = temporarySupport()
        defer { try? FileManager.default.removeItem(at: support) }
        try FileManager.default.createDirectory(at: support, withIntermediateDirectories: true)
        let canonical = support.appendingPathComponent("Monoleaf")
        try Data("Keep this fixture".utf8).write(to: canonical)
        #expect(throws: ReadingDataFailure.invalidDirectory)
        {
            try ReadingDataDirectory.prepare(in: support)
        }
        #expect(try String(contentsOf: canonical, encoding: .utf8) == "Keep this fixture")
        #expect(ReadingDataFailure.invalidDirectory.localizedDescription.contains("permissions"))
    }

    @MainActor @Test func migrationFailurePreventsAnnotationStoreCreation()
    {
        let support = temporarySupport()
        defer { try? FileManager.default.removeItem(at: support) }
        let file = support.appendingPathComponent("annotations.sqlite")
        let controller = AnnotationController(
            databaseURL: file,
            initializationError: ReadingDataFailure.conflictingLocations
        )
        #expect(controller.error == ReadingDataFailure.conflictingLocations.localizedDescription)
        #expect(!FileManager.default.fileExists(atPath: file.path))
    }

    @Test func futureDatabaseVersionIsPreservedForRecovery() throws
    {
        let support = temporarySupport()
        defer { try? FileManager.default.removeItem(at: support) }
        let legacy = try makeLegacy(in: support)
        try seedFutureVersion(in: legacy)
        #expect(throws: (any Error).self)
        {
            try ReadingDataDirectory.prepare(in: support)
        }
        let canonical = support.appendingPathComponent("Monoleaf")
        let database = try SQLiteDatabase(url: canonical.appendingPathComponent("history.sqlite"))
        #expect(try database.execute("PRAGMA user_version").first?.first == "99")
    }

    @Test func historyRelocationProcessesSeveralBatchesAndPreservesExternalRecords() throws
    {
        let support = temporarySupport()
        defer { try? FileManager.default.removeItem(at: support) }
        let legacy = try makeLegacy(in: support)
        try seedHistoryBatch(in: legacy)
        let canonical = try ReadingDataDirectory.prepare(in: support)
        let history = try HistoryStore(url: canonical.appendingPathComponent("history.sqlite"))
        let first = try history.page(query: "", offset: 0, limit: 200)
        let rest = try history.page(query: "", offset: 200, limit: 200)
        #expect(first.count + rest.count == 261)
        #expect(try history.state(id: "entry-259")?.path == canonical
            .appendingPathComponent("Imported Documents/259.md").path)
        #expect(try history.state(id: "external")?.path == "/synthetic/external.md")
    }

    private func seedFutureVersion(in folder: URL) throws
    {
        let database = try SQLiteDatabase(url: folder.appendingPathComponent("history.sqlite"))
        try database.execute("PRAGMA user_version=99")
    }

    private func seedHistoryBatch(in folder: URL) throws
    {
        let store = try HistoryStore(url: folder.appendingPathComponent("history.sqlite"))
        for index in 0 ..< 260
        {
            let path = folder.appendingPathComponent("Imported Documents/\(index).md").path
            try store.record(ReadingState(id: "entry-\(index)", path: path, accessedAt: Double(index + 1)))
        }
        try store.record(ReadingState(id: "external", path: "/synthetic/external.md", accessedAt: 300))
    }

    @Test func userHelpNamesTheCanonicalReadingDataFolder()
    {
        let help = ReaderInformation.help.first
        {
            $0.title == "Where reading data is stored"
        }?.detail ?? ""
        #expect(help.contains("Monoleaf folder"))
        #expect(!help.contains("MonoMark folder"))
    }

    private func temporarySupport() -> URL
    {
        FileManager.default.temporaryDirectory.appendingPathComponent("monoleaf-migration-\(UUID())")
    }

    private func makeLegacy(in support: URL) throws -> URL
    {
        let legacy = support.appendingPathComponent("MonoMark")
        let imported = legacy.appendingPathComponent("Imported Documents")
        let images = legacy.appendingPathComponent("Remote Images")
        try FileManager.default.createDirectory(at: imported, withIntermediateDirectories: true)
        try FileManager.default.createDirectory(at: images, withIntermediateDirectories: true)
        try Data("# Synthetic imported document\n".utf8).write(to: imported.appendingPathComponent("book.md"))
        try Data([1, 2, 3]).write(to: images.appendingPathComponent("public.bin"))
        return legacy
    }

    private func seedStores(in folder: URL) async throws -> ReadingState
    {
        let file = folder.appendingPathComponent("Imported Documents/book.md")
        var state = ReadingState(id: try DocumentAccess.identity(file), path: file.path, accessedAt: 10)
        state.anchor = "section-two"
        state.progress = 0.6
        state.offset = 24
        state.zoom = 1.25
        state.bookmark = Data([4, 5, 6])
        state.rootPath = file.deletingLastPathComponent().path
        state.preferences = ReaderPreferences()
        try HistoryStore(url: folder.appendingPathComponent("history.sqlite")).record(state)
        try await seedNotes(state, in: folder)
        let workspaces = try WorkspaceStore(url: folder.appendingPathComponent("workspaces.sqlite"))
        try await workspaces.remember(WorkspaceRecord(folder: file.deletingLastPathComponent(), document: state))
        return state
    }

    private func seedNotes(_ state: ReadingState, in folder: URL) async throws
    {
        let annotations = try AnnotationStore(url: folder.appendingPathComponent("annotations.sqlite"))
        var mark = ReadingAnnotation(anchors: [TextAnchor(
            blockID: "section-two", quote: "Synthetic", prefix: "", suffix: "", start: 0
        )])
        mark.comment = "Synthetic comment"
        try await annotations.put(mark, document: state.id, path: state.path)
        try await annotations.writeNotes(
            "Synthetic note\nSecond paragraph", format: "markdown", expected: "", document: state.id, path: state.path
        )
    }
}
