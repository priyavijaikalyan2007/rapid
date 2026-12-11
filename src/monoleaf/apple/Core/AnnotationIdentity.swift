// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: b48a039d-7595-4b24-8550-11455e0965fc
// COMPONENT: Optional annotation attribution snapshot
// PURPOSE: Store entered labels with an annotation without inspecting system accounts.
import Foundation

struct AnnotationIdentity: Codable, Equatable, Sendable
{
    var author: String
    var device: String

    var isValid: Bool
    {
        [author, device].allSatisfy
        {
            $0.utf8.count <= 512 && !$0.unicodeScalars.contains(where: CharacterSet.controlCharacters.contains)
        }
    }
}
