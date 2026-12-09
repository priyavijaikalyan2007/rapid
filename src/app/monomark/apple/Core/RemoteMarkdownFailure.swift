// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: a53d2535-348d-4a1c-a9b0-85e1e5145621
// COMPONENT: Explicit Markdown import failures
// PURPOSE: Explain recoverable download failures without exposing source content or credentials.
import Foundation

enum RemoteMarkdownFailure: LocalizedError
{
    case invalidURL, response, content, oversized, encoding, disabled, offline, image
    var errorDescription: String?
    {
        switch self
        {
        case .disabled: "Remote loading is off. Enable Load remote content in Settings."
        case .offline: "This content is not cached. Turn off Offline mode to download it."
        case .image: "The remote image format or dimensions are unsupported."
        case .invalidURL: "Enter an HTTPS Markdown URL or a GitHub Markdown file link."
        case .response: "The download failed. Check that the Markdown file is public and available."
        case .content: "The URL returned a webpage or unsupported data. Use its Raw Markdown link."
        case .oversized: "Remote content exceeds the download size limit. Use a smaller file."
        case .encoding: "The downloaded Markdown is not valid UTF-8. Use a UTF-8 source document."
        }
    }
}
