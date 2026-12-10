// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: b3a527d9-e626-464a-9da0-08ea9f250ef3
// Created: 2026
// COMPONENT: App-owned document scope tests
// PURPOSE: Resolve sibling documents only within existing app-owned or explicit folder access.
import Foundation
import Testing
@testable import MonoleafCore

struct DocumentScopeTests
{
    @Test func anAppOwnedSingleFileUsesItsContainingFolder()
    {
        let documents = URL(fileURLWithPath: "/synthetic/Documents", isDirectory: true)
        let file = documents.appendingPathComponent("Examples/Welcome.md")
        #expect(DocumentAccess.readerRoot(for: file, grantedFolder: nil, appDocuments: documents)
            == file.deletingLastPathComponent())
    }

    @Test func anExternalSingleFileDoesNotGainParentFolderAccess()
    {
        let documents = URL(fileURLWithPath: "/synthetic/Documents", isDirectory: true)
        let file = URL(fileURLWithPath: "/external/Welcome.md")
        #expect(DocumentAccess.readerRoot(for: file, grantedFolder: nil, appDocuments: documents) == file)
    }

    @Test func anExplicitWorkspaceRetainsItsScope()
    {
        let folder = URL(fileURLWithPath: "/external/Granted", isDirectory: true)
        let file = folder.appendingPathComponent("nested/Welcome.md")
        #expect(DocumentAccess.readerRoot(for: file, grantedFolder: folder, appDocuments: nil) == folder)
    }

    @Test func platformsWithoutAnAppDocumentsRootKeepSingleFileAccess()
    {
        let file = URL(fileURLWithPath: "/external/Welcome.md")
        #expect(DocumentAccess.readerRoot(for: file, grantedFolder: nil, appDocuments: nil) == file)
    }
}
