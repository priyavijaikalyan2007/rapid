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
        let author = normalized.author.trimmingCharacters(in: .whitespacesAndNewlines)
        let device = normalized.device.trimmingCharacters(in: .whitespacesAndNewlines)
        guard normalized.captureIdentity, !author.isEmpty || !device.isEmpty
        else
        {
            return nil
        }
        return AnnotationIdentity(author: author, device: device)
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
            .prefix(128))
    }
}
