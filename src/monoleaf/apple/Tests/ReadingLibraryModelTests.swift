// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: 056c75bb-7ed8-471b-a988-a46b15378edb
// COMPONENT: Live saved-reading library contracts
// PURPOSE: Verify cross-window badge refresh and independent file/workspace pagination in isolated stores.
import Foundation
import Testing
@testable import MonoleafCore

@MainActor struct ReadingLibraryModelTests
{
    @Test func conflictingFoldersNeverLookLikeAnEmptyLibrary() async
    {
        let base = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: base) }
        let workspaces = WorkspaceLibrary(databaseURL: base.appendingPathComponent("workspaces.sqlite"))
        let failure = ReadingDataFailure.conflictingLocations.localizedDescription
        let library = ReadingLibrary(store: nil, workspaces: workspaces, startupError: failure)
        #expect(library.error == failure)
        await library.refresh()
        #expect(library.error == failure)
        #expect(!library.canShowEmptyState)
        #expect(!library.canRetry)
    }

    @Test func pagingFilesDoesNotRepeatAnExhaustedWorkspaceList() async throws
    {
        let base = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        let annotations = try AnnotationStore(url: base.appendingPathComponent("annotations.sqlite"))
        let workspaces = WorkspaceLibrary(databaseURL: base.appendingPathComponent("workspaces.sqlite"))
        await workspaces.remember(WorkspaceRecord(folder: URL(fileURLWithPath: "/books")))
        for i in 0 ..< 207
        {
            try await annotations.writeNotes(
                "Note",
                format: "plain",
                expected: "",
                document: "id-\(i)",
                path: "/books/\(i).md"
            )
        }
        let library = ReadingLibrary(store: annotations, workspaces: workspaces)
        await library.refresh()
        #expect(library.files.count == 100 && library.workspaces.count == 1)
        await library.refresh(append: true)
        await library.refresh(append: true)
        #expect(library.files.count == 207)
        #expect(library.workspaces.count == 1)
        #expect(!library.moreWorkspaces && !library.moreFiles)
    }

    @Test func anotherConnectionRefreshesVisibleBadgesAfterDurableWrites() async throws
    {
        let base = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        let url = base.appendingPathComponent("annotations.sqlite")
        let store = try AnnotationStore(url: url)
        let other = try AnnotationStore(url: url)
        let workspaces = WorkspaceLibrary(databaseURL: base.appendingPathComponent("workspaces.sqlite"))
        let library = ReadingLibrary(store: store, workspaces: workspaces)
        #expect(!library.canShowEmptyState)
        await library.refresh()
        #expect(library.canShowEmptyState && library.files.isEmpty)
        await library.observeFiles(["/books/one.md"])
        #expect(library.badges.isEmpty)
        try await other.writeNotes("A note", format: "plain", expected: "", document: "one", path: "/books/one.md")
        for _ in 0 ..< 100 where library.badges["/books/one.md"]?.hasNotes != true
        {
            try await Task.sleep(for: .milliseconds(20))
        }
        #expect(library.badges["/books/one.md"]?.hasNotes == true)
        library.resetVisibleFiles()
        #expect(library.badges.isEmpty)
    }
}
