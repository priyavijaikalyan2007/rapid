// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// Repository: rapid
// File GUID: c6f40ddb-68c6-4530-9cac-f8f27485d4e2
// Created: 2026
// COMPONENT: App-wide Mac window preferences
// PURPOSE: Persist independent opt-in restoration choices without document overrides.
import Combine
import Foundation

@MainActor
final class WindowPlacementSettings: ObservableObject
{
    private static let didChange = Notification.Name("MonoleafWindowPlacementSettingsChanged")
    private let defaults: UserDefaults?
    private var changes: AnyCancellable?
    @Published var restorePosition: Bool
    {
        didSet { store(restorePosition, previous: oldValue, key: "restore-window-position") }
    }

    @Published var restoreSize: Bool
    {
        didSet { store(restoreSize, previous: oldValue, key: "restore-window-size") }
    }

    init(defaults: UserDefaults?)
    {
        self.defaults = defaults
        restorePosition = defaults?.bool(forKey: "restore-window-position") ?? false
        restoreSize = defaults?.bool(forKey: "restore-window-size") ?? false
        changes = NotificationCenter.default.publisher(for: Self.didChange).sink
        { [weak self] _ in
            Task
            { @MainActor [weak self] in
                self?.reload()
            }
        }
    }

    private func store(_ value: Bool, previous: Bool, key: String)
    {
        guard value != previous, let defaults
        else
        {
            return
        }
        defaults.set(value, forKey: key)
        NotificationCenter.default.post(name: Self.didChange, object: nil)
    }

    private func reload()
    {
        guard let defaults
        else
        {
            return
        }
        let position = defaults.bool(forKey: "restore-window-position")
        let size = defaults.bool(forKey: "restore-window-size")
        if restorePosition != position
        {
            restorePosition = position
        }
        if restoreSize != size
        {
            restoreSize = size
        }
    }
}
