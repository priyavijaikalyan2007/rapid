// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: 72c67d4f-5c96-4742-a16a-2c29e606ec01
// COMPONENT: App-wide remote content settings
// PURPOSE: Persist independent network choices and synchronize open document sessions.
import Foundation
import Combine

@MainActor
final class RemoteContentSettings: ObservableObject
{
    static let didChange = Notification.Name("MonoleafRemoteContentSettingsChanged")
    private let defaults: UserDefaults?
    private var changes: AnyCancellable?
    @Published var policy: RemoteLoadingPolicy
    {
        didSet
        {
            guard policy != oldValue
            else
            {
                return
            }
            if let data = try? JSONEncoder().encode(policy)
            {
                defaults?.set(data, forKey: "remote-content")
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

    private static func read(_ defaults: UserDefaults?) -> RemoteLoadingPolicy
    {
        defaults?.data(forKey: "remote-content").flatMap
        {
            try? JSONDecoder().decode(RemoteLoadingPolicy.self, from: $0)
        } ?? RemoteLoadingPolicy()
    }
}
