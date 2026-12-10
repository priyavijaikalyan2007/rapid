// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: 095475f6-663f-4ce9-961b-17d7e4bcfbcc
// COMPONENT: Local annotation metadata choices
// PURPOSE: Keep identity capture explicit and display controls separate from recorded timestamps.
import Foundation

struct AnnotationAttributionPolicy: Codable, Equatable, Sendable
{
    var captureIdentity = false
    var showTimestamps = true
    var showIdentity = true
    var author = ""
    var device = ""

    var identity: AnnotationIdentity?
    {
        var normalized = self
        normalized.normalize()
        guard normalized.captureIdentity, !normalized.author.isEmpty || !normalized.device.isEmpty
        else
        {
            return nil
        }
        return AnnotationIdentity(author: normalized.author, device: normalized.device)
    }

    mutating func normalize()
    {
        author = Self.label(author)
        device = Self.label(device)
    }

    private static func label(_ value: String) -> String
    {
        String(String(value.unicodeScalars.filter
            {
                !CharacterSet.controlCharacters.contains($0)
            })
            .trimmingCharacters(in: .whitespacesAndNewlines).prefix(128))
    }
}
