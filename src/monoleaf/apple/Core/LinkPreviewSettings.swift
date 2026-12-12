// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: 5cc1870e-f602-4c9f-b43f-68c284e9e910
// COMPONENT: Local Markdown previews
// PURPOSE: Render bounded local content and preserve preferred preview dimensions.
import Combine
import Foundation

@MainActor
final class LinkPreviewSettings: ObservableObject
{
    private static let changed = Notification.Name("MonoleafLinkPreviewSettingsChanged")
    private let defaults: UserDefaults?
    private var changes: AnyCancellable?
    @Published var preferences: LinkPreviewPreferences
    {
        didSet
        {
            guard preferences != oldValue
            else
            {
                return
            }
            if let data = try? JSONEncoder().encode(preferences)
            {
                defaults?.set(data, forKey: "link-preview")
            }
            NotificationCenter.default.post(name: Self.changed, object: nil)
        }
    }

    init(defaults: UserDefaults?)
    {
        self.defaults = defaults
        preferences = Self.read(defaults)
        changes = NotificationCenter.default.publisher(for: Self.changed).sink
        { [weak self] _ in
            Task
            { @MainActor [weak self] in
                self?.reload()
            }
        }
    }

    func remember(width: Double, height: Double)
    {
        guard preferences.rememberLastSize, width.isFinite, height.isFinite,
              (240 ... 1200).contains(width), (180 ... 1000).contains(height)
        else
        {
            return
        }
        var value = preferences
        value.lastWidth = width
        value.lastHeight = height
        preferences = value
    }

    func resetSize()
    {
        var value = preferences
        value.lastWidth = nil
        value.lastHeight = nil
        preferences = value
    }

    private func reload()
    {
        guard let defaults
        else
        {
            return
        }
        let saved = Self.read(defaults)
        if saved != preferences
        {
            preferences = saved
        }
    }

    private static func read(_ defaults: UserDefaults?) -> LinkPreviewPreferences
    {
        var value = defaults?.data(forKey: "link-preview").flatMap
        {
            try? JSONDecoder().decode(LinkPreviewPreferences.self, from: $0)
        } ?? LinkPreviewPreferences()
        value.normalize()
        return value
    }
}
