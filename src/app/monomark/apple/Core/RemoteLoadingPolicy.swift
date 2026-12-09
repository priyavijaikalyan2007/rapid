// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: 2c8303a7-d920-44b7-ade1-7723dd7fbd87
// COMPONENT: Remote reading policy
// PURPOSE: Separate permission to load remote content from cache-only offline operation.
import Foundation

struct RemoteLoadingPolicy: Codable, Equatable, Sendable
{
    var enabled = true
    var offline = false

    func requireEnabled() throws
    {
        guard enabled
        else
        {
            throw RemoteMarkdownFailure.disabled
        }
    }
}
