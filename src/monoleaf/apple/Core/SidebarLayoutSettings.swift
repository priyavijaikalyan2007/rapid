// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// Repository: rapid
// File GUID: c35bbe6c-a810-426d-9c65-ffeb15127336
// Created: 2026
// COMPONENT: App-wide sidebar restoration preference
// PURPOSE: Allow sidebar restoration to be disabled independently of reader appearance.
import Combine
import Foundation

@MainActor
final class SidebarLayoutSettings: ObservableObject
{
    private static let didChange = Notification.Name("MonoleafSidebarLayoutSettingsChanged")
    private let defaults: UserDefaults?
    private var changes: AnyCancellable?
    @Published var rememberLayout: Bool
    {
        didSet
        {
            guard rememberLayout != oldValue, let defaults
            else
            {
                return
            }
            defaults.set(rememberLayout, forKey: "remember-sidebar-layout")
            NotificationCenter.default.post(name: Self.didChange, object: nil)
        }
    }

    init(defaults: UserDefaults?)
    {
        self.defaults = defaults
        rememberLayout = defaults?.object(forKey: "remember-sidebar-layout") as? Bool ?? true
        changes = NotificationCenter.default.publisher(for: Self.didChange).sink
        { [weak self] _ in
            Task
            { @MainActor [weak self] in
                self?.reload()
            }
        }
    }

    private func reload()
    {
        let saved = defaults?.object(forKey: "remember-sidebar-layout") as? Bool ?? true
        if rememberLayout != saved
        {
            rememberLayout = saved
        }
    }
}
