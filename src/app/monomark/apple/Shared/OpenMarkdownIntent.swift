// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: 220d5727-5f60-4cdd-a21d-20c2ec5bd4a8
// COMPONENT: Shortcuts share-sheet entry point
// PURPOSE: Send an explicitly shared Markdown URL to Monoleaf's foreground document router.
import AppIntents
#if os(macOS)
import AppKit
#else
import UIKit
#endif

struct OpenMarkdownIntent: AppIntent
{
    static let title: LocalizedStringResource = "Open Markdown in Monoleaf"
    static let description = IntentDescription("Open a public Markdown or GitHub file URL in Monoleaf.")
    static var openAppWhenRun: Bool
    {
        true
    }

    @available(macOS 26.0, iOS 26.0, *)
    static var supportedModes: IntentModes
    {
        .foreground
    }

    @Parameter(title: "Markdown URL") var url: URL

    @MainActor func perform() async throws -> some IntentResult
    {
        let source = try RemoteMarkdownLocation.resolve(url.absoluteString)
        let incoming = try RemoteMarkdownLocation.openURL(source)
        #if os(macOS)
        guard NSWorkspace.shared.open(incoming)
        else
        {
            throw RemoteMarkdownFailure.response
        }
        #else
        guard await UIApplication.shared.open(incoming)
        else
        {
            throw RemoteMarkdownFailure.response
        }
        #endif
        return .result()
    }
}
