// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// Repository: rapid
// File GUID: b114c5c1-af53-4e1c-b7d4-ed044260da8c
// Created: 2026
// COMPONENT: Window preference contracts
// PURPOSE: Keep independent window restoration choices app-wide and opt-in.
import Foundation
import Testing
@testable import MonoleafCore

@MainActor
struct WindowPlacementSettingsTests
{
    @Test func restorationDefaultsOff()
    {
        let settings = WindowPlacementSettings(defaults: nil)
        #expect(!settings.restorePosition && !settings.restoreSize)
    }

    @Test(arguments: [false, true], [false, true])
    func independentChoicesSurviveReopening(position: Bool, size: Bool) throws
    {
        let name = "Monoleaf-Window-Settings-QA-\(UUID())"
        let defaults = try #require(UserDefaults(suiteName: name))
        defer { defaults.removePersistentDomain(forName: name) }
        let settings = WindowPlacementSettings(defaults: defaults)
        settings.restorePosition = position
        settings.restoreSize = size
        let reopened = WindowPlacementSettings(defaults: try #require(UserDefaults(suiteName: name)))
        #expect(reopened.restorePosition == position && reopened.restoreSize == size)
    }

    @Test func temporarySettingsDoNotWriteStandardDefaults()
    {
        let before = UserDefaults.standard.object(forKey: "restore-window-position") as? Bool
        let settings = WindowPlacementSettings(defaults: nil)
        settings.restorePosition = true
        #expect(UserDefaults.standard.object(forKey: "restore-window-position") as? Bool == before)
    }

    @Test func changesRefreshOtherOpenSettings() async throws
    {
        let name = "Monoleaf-Window-Settings-QA-\(UUID())"
        let defaults = try #require(UserDefaults(suiteName: name))
        defer { defaults.removePersistentDomain(forName: name) }
        let first = WindowPlacementSettings(defaults: defaults)
        let second = WindowPlacementSettings(defaults: defaults)
        first.restorePosition = true
        for _ in 0 ..< 100
        {
            if second.restorePosition
            {
                break
            }
            try await Task.sleep(for: .milliseconds(5))
        }
        #expect(second.restorePosition && !second.restoreSize)
    }
}
