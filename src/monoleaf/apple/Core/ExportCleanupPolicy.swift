// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: 954cb98b-f493-44fb-8cc5-b2dbce3749af
// COMPONENT: Post-export reader policy
// PURPOSE: Keep cleanup explicit and preserve existing reading data by default.
enum ExportCleanupPolicy: String, Codable, CaseIterable, Identifiable, Sendable
{
    case always, ask, never
    var id: String
    {
        rawValue
    }

    var label: String
    {
        switch self
        {
        case .always: "Always"
        case .ask: "Ask every time"
        case .never: "Never"
        }
    }
}
