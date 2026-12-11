// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: c70ac88b-487b-4a9a-b2d7-65584c6127b6
// COMPONENT: Restored document tab descriptors
// PURPOSE: Remember document order, positions and access grants while keeping Start transient.
import Foundation

struct DocumentTabsStore
{
    let defaults: UserDefaults?
    private let key = "open-documents"

    func load() -> [ReadingState]
    {
        guard let data = defaults?.data(forKey: key),
              let records = try? JSONDecoder().decode([ReadingState].self, from: data)
        else
        {
            return []
        }
        return records.filter
        {
            $0.path.hasPrefix("/") && $0.accessedAt.isFinite
        }
    }

    func save(_ records: [ReadingState])
    {
        if let data = try? JSONEncoder().encode(records)
        {
            defaults?.set(data, forKey: key)
        }
    }
}
