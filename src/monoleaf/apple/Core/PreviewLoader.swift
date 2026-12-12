// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// Repository: rapid
// File GUID: f65d3bb2-32ec-4adc-ac23-4eb252f86125
// Created: 2026
// COMPONENT: Monoleaf core
// PURPOSE: Produce a bounded local preamble without rendering or navigation side effects.
// RELATES: MonoleafCoreTests
// FLOW: Validated input -> local processing -> typed result.

import Foundation

enum PreviewLoader
{
    /// Keep Markdown intact. The preview parser omits metadata and comments after the bounded read.
    static func load(_ file: URL, root: URL) throws -> String
    {
        guard DocumentAccess.contains(file, in: root)
        else
        {
            throw ReaderFailure.denied
        }
        return try DocumentAccess.prefix(file)
    }
}
