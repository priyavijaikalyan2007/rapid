// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: aef835fd-3de4-4f0f-adca-7bb6c5e22a4f
// COMPONENT: Link preview regression coverage
// PURPOSE: Verify bounded rendering, geometry and saved user choices.
import Foundation
import Testing
@testable import MonoleafCore

struct LinkPreviewTests
{
    @Test func loaderRetainsMarkdownAndBoundsSource() throws
    {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: root) }
        let file = root.appendingPathComponent("preview.md")
        let source = "# Heading\n\n**bold** `code`\n\n" + String(repeating: "body\n", count: 5000)
        try source.write(to: file, atomically: true, encoding: .utf8)
        let preview = try PreviewLoader.load(file, root: root)
        #expect(preview.hasPrefix("# Heading\n\n**bold** `code`"))
        #expect(preview.utf8.count <= 16384)
        #expect(throws: (any Error).self) { _ = try PreviewLoader.load(URL(fileURLWithPath: "/etc/hosts"), root: root) }
    }

    @Test @MainActor func savesIndependentDefaultsAndLastSize() throws
    {
        let name = "MonoleafPreviewTests-" + UUID().uuidString
        let defaults = try #require(UserDefaults(suiteName: name))
        defer { defaults.removePersistentDomain(forName: name) }
        let settings = LinkPreviewSettings(defaults: defaults)
        settings.preferences.width = 600
        settings.preferences.height = 420
        settings.remember(width: 740, height: 510)
        let restored = LinkPreviewSettings(defaults: defaults)
        #expect(restored.preferences.width == 600)
        #expect(restored.preferences.effectiveWidth == 740)
        #expect(restored.preferences.effectiveHeight == 510)
        restored.preferences.rememberLastSize = false
        #expect(restored.preferences.effectiveWidth == 600)
        restored.remember(width: 800, height: 600)
        #expect(restored.preferences.lastWidth == 740)
        restored.preferences.rememberLastSize = true
        restored.resetSize()
        #expect(restored.preferences.effectiveWidth == 600)
        #expect(LinkPreviewSettings(defaults: defaults).preferences.lastWidth == nil)
    }

    @Test @MainActor func invalidResizeCannotReplaceSavedDimensions()
    {
        let settings = LinkPreviewSettings(defaults: nil)
        settings.remember(width: 700, height: 500)
        settings.remember(width: .infinity, height: 1)
        #expect(settings.preferences.effectiveWidth == 700)
        #expect(settings.preferences.effectiveHeight == 500)
    }
}
