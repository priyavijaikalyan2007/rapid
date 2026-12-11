// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: a503e9a8-d8ca-43e6-b0de-98593ffebc46
// COMPONENT: App-wide annotation metadata settings
// PURPOSE: Persist opt-in entered attribution labels and synchronize open document sessions.
import Foundation
import Combine

@MainActor
final class AnnotationAttributionSettings: ObservableObject
{
    static let didChange = Notification.Name("MonoleafAnnotationAttributionSettingsChanged")
    private let defaults: UserDefaults?
    private var changes: AnyCancellable?
    @Published var policy: AnnotationAttributionPolicy
    {
        didSet
        {
            guard policy != oldValue
            else
            {
                return
            }
            var normalized = policy
            normalized.normalize()
            if let data = try? JSONEncoder().encode(normalized)
            {
                defaults?.set(data, forKey: "annotation-attribution")
            }
            NotificationCenter.default.post(name: Self.didChange, object: nil)
        }
    }

    init(defaults: UserDefaults?)
    {
        self.defaults = defaults
        policy = Self.read(defaults)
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
        guard let defaults
        else
        {
            return
        }
        let saved = Self.read(defaults)
        if saved != policy
        {
            policy = saved
        }
    }

    private static func read(_ defaults: UserDefaults?) -> AnnotationAttributionPolicy
    {
        defaults?.data(forKey: "annotation-attribution").flatMap
        {
            try? JSONDecoder().decode(AnnotationAttributionPolicy.self, from: $0)
        } ?? AnnotationAttributionPolicy()
    }
}
