// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// Repository: rapid
// File GUID: 66f20c5b-b7ae-44bf-ac77-f555e9409dca
// Created: 2026
// COMPONENT: Sidebar persistence contracts
// PURPOSE: Preserve independent file/workspace layouts across current and legacy payloads.
import Foundation
import Testing
@testable import MonoleafCore

struct SidebarLayoutTests
{
    @Test func legacyDocumentNeedsNoLayout() throws
    {
        let json = Data(#"{"id":"a","path":"/a.md","accessedAt":1,"anchor":"","offset":0,"progress":0,"zoom":1}"#.utf8)
        let state = try JSONDecoder().decode(ReadingState.self, from: json)
        #expect(state.sidebarLayout == nil)
    }

    @Test func newestLayoutWinsWithoutLosingTabPosition()
    {
        var snapshot = ReadingState(id: "a", path: "/a.md", accessedAt: 1)
        snapshot.offset = 123
        snapshot.sidebarLayout = SidebarLayout(
            leftShown: true,
            leftTab: "Contents",
            rightShown: true,
            rightTab: "Notes",
            updatedAt: 2
        )
        var stored = snapshot
        stored.offset = 999
        stored.sidebarLayout = SidebarLayout(
            leftShown: false,
            leftTab: "Links",
            rightShown: false,
            rightTab: "Annotations",
            updatedAt: 3
        )
        let restored = ReadingState.latestForRestore(snapshot: snapshot, stored: stored)
        #expect(restored?.offset == 123 && restored?.sidebarLayout == stored.sidebarLayout)
    }

    @Test func workspaceLayoutSurvivesReopeningStore() async throws
    {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        let database = root.appendingPathComponent("workspaces.sqlite")
        let store = try WorkspaceStore(url: database)
        var layout = SidebarLayout(
            leftShown: true,
            leftTab: "History",
            rightShown: true,
            rightTab: "Notes",
            updatedAt: 4
        )
        layout.leftWidth = 365
        layout.rightWidth = 430
        var record = WorkspaceRecord(folder: root)
        record.sidebarLayout = layout
        try await store.remember(record)
        let reopened = try WorkspaceStore(url: database)
        #expect(try await reopened.find(folder: root)?.sidebarLayout == layout)
    }

    @Test func unknownTabsRecoverToKnownDefaults() throws
    {
        let data = Data(#"{"leftShown":false,"leftTab":"broken","rightShown":true,"rightTab":"broken","updatedAt":1}"#
            .utf8)
        let layout = try JSONDecoder().decode(SidebarLayout.self, from: data).normalized()
        #expect(layout.leftTab == "Files" && layout.rightTab == "Annotations" && !layout.leftShown && layout.rightShown)
    }

    @MainActor @Test func rememberDefaultsOnAndOptOutPersists() throws
    {
        let name = "Monoleaf-Sidebar-QA-\(UUID())"
        let defaults = try #require(UserDefaults(suiteName: name))
        defer { defaults.removePersistentDomain(forName: name) }
        let settings = SidebarLayoutSettings(defaults: defaults)
        #expect(settings.rememberLayout)
        settings.rememberLayout = false
        #expect(!SidebarLayoutSettings(defaults: try #require(UserDefaults(suiteName: name))).rememberLayout)
    }

    @Test func historyRoundTripKeepsClosedPanesAndSelectedTabs() throws
    {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        let database = root.appendingPathComponent("history.sqlite")
        let store = try HistoryStore(url: database)
        var state = ReadingState(id: "a", path: "/a.md", accessedAt: 1)
        state.sidebarLayout = SidebarLayout(
            leftShown: false,
            leftTab: "Contents",
            rightShown: false,
            rightTab: "Notes",
            updatedAt: 1
        )
        try store.record(state)
        let reopened = try HistoryStore(url: database)
        #expect(try reopened.state(id: "a")?.sidebarLayout == state.sidebarLayout)
    }

    @Test func newerWorkspaceWinsAndOlderFileCannotReplaceIt()
    {
        let file = SidebarLayout(
            leftShown: false,
            leftTab: "Files",
            rightShown: false,
            rightTab: "Annotations",
            updatedAt: 1
        )
        let workspace = SidebarLayout(
            leftShown: true,
            leftTab: "Links",
            rightShown: true,
            rightTab: "Notes",
            updatedAt: 2
        )
        #expect(SidebarLayout.latest(file: file, workspace: workspace) == workspace)
    }

    @Test func tabSnapshotRetainsLayoutThroughEncoding() throws
    {
        let name = "Monoleaf-Sidebar-Tabs-QA-\(UUID())"
        let defaults = try #require(UserDefaults(suiteName: name))
        defer { defaults.removePersistentDomain(forName: name) }
        var state = ReadingState(id: "a", path: "/a.md", accessedAt: 1)
        state.sidebarLayout = SidebarLayout(
            leftShown: true,
            leftTab: "Contents",
            rightShown: true,
            rightTab: "Notes",
            updatedAt: 1
        )
        DocumentTabsStore(defaults: defaults).save([state])
        #expect(DocumentTabsStore(defaults: defaults).load().first?.sidebarLayout == state.sidebarLayout)
    }
}
