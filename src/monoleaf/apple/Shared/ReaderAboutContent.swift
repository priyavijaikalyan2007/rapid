// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: cddf326f-6471-4802-9c66-51c9073956f8
// COMPONENT: Shared native About sections
// PURPOSE: Present product, build, publisher, license and support details in either information surface.
import SwiftUI

/// Form sections are shared without a nested sheet or scroll container.
struct ReaderAboutContent: View
{
    private var information: ReaderInformation
    {
        var metadata = Bundle.main.infoDictionary ?? [:]
        if let url = Bundle.main.url(forResource: "build-info", withExtension: "json", subdirectory: "Renderer"),
           let data = try? Data(contentsOf: url),
           let build = try? JSONSerialization.jsonObject(with: data) as? [String: String]
        {
            metadata["MonoleafGitSHA"] = build["gitSHA"]
        }
        return ReaderInformation(metadata: metadata)
    }

    var body: some View
    {
        Section
        {
            HStack(spacing: 16)
            {
                Image("MonoleafBrand").resizable().scaledToFit().frame(width: 72, height: 72)
                    .accessibilityHidden(true)
                // The icon uses slab serifs. Keep the wordmark in the same typographic family.
                Text("Monoleaf").font(.custom("AmericanTypewriter-Bold", size: 32, relativeTo: .largeTitle))
            }.accessibilityIdentifier("about-monoleaf-brand")
            Text(information.versionDescription).textSelection(.enabled)
            Text(information.copyright).textSelection(.enabled)
            Text("A local Markdown reader with highlights, comments, and reading notes.")
        }
        Section("Privacy")
        {
            Text(
                """
                Documents and reading data stay on this device. There are no accounts or analytics. External links \
                open in your browser.
                """
            )
        }
        Section("License")
        {
            Text(
                """
                GNU General Public License, version 3 or later. Bundled libraries retain their own licenses and \
                notices.
                """
            )
            Link("View the GNU GPL", destination: URL(string: "https://www.gnu.org/licenses/gpl-3.0.html")!)
        }
        Section("Support")
        {
            Link(
                "Report an Issue",
                destination: URL(string: "https://github.com/priyavijaikalyan2007/rapid/issues/new/choose")!
            )
        }
    }
}
