// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// Repository: rapid
// File GUID: 5df60162-2707-4584-9bfb-7c004b8c0d89
// Created: 2026
// COMPONENT: Durable reading layout
// PURPOSE: Preserve pane visibility and tabs without storing document content.
import Foundation

struct SidebarLayout: Codable, Equatable, Sendable
{
    var leftShown = true
    var leftTab = "Files"
    var rightShown = false
    var rightTab = "Annotations"
    var updatedAt = 0.0
    var leftWidth: Double?
    var rightWidth: Double?

    func normalized() -> Self
    {
        var value = self
        if !["Files", "Contents", "Links", "History"].contains(leftTab)
        {
            value.leftTab = "Files"
        }
        if !["Annotations", "Notes"].contains(rightTab)
        {
            value.rightTab = "Annotations"
        }
        value.leftWidth = leftWidth.flatMap
        {
            $0.isFinite ? min(420, max(250, $0)) : nil
        }
        value.rightWidth = rightWidth.flatMap
        {
            $0.isFinite ? min(480, max(260, $0)) : nil
        }
        if !updatedAt.isFinite
        {
            value.updatedAt = 0
        }
        return value
    }

    static func latest(file: Self?, workspace: Self?) -> Self?
    {
        guard let file, let workspace
        else
        {
            return (file ?? workspace)?.normalized()
        }
        return (workspace.updatedAt >= file.updatedAt ? workspace : file).normalized()
    }
}
