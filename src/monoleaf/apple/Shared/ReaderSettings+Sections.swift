// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// Repository: rapid
// File GUID: adba6fc3-8720-4185-9785-bc368750da06
// Created: 2026
// COMPONENT: Monoleaf native UI
// PURPOSE: Configure native reading preferences without editing source documents.
// RELATES: ReaderSession.swift
// FLOW: Native view -> validated session -> document surface.

import SwiftUI

extension ReaderSettings
{
    var appearanceSection: some View
    {
        Section("Appearance")
        {
            Text("Settings save automatically on this device. Documents keep their saved reader settings.")
                .font(.caption).foregroundStyle(.secondary)
            Picker("Mode", selection: $appearance)
            {
                Text("System").tag("system")
                Text("Light").tag("light")
                Text("Dark").tag("dark")
            }
        }
    }

    var colorsSection: some View
    {
        Section("Reader colors")
        {
            Button("Customize Colors…")
            {
                palette = true
            }
            Text(
                """
                Light and dark palettes for document text, links, headings and tables. Includes Blue / Amber, \
                Grayscale and High Contrast.
                """
            )
            .font(.caption).foregroundStyle(.secondary)
        }
    }

    @ViewBuilder var readingLayoutSection: some View
    {
        #if os(macOS)
        WindowPlacementOptions(settings: session.windowPlacementSettings)
        #endif
        SidebarRestorationOptions(settings: session.sidebarSettings)
        Section("Reading layout")
        {
            Toggle("Automatically reload changed files", isOn: $session.preferences.autoReload)
            Toggle("Show source line numbers", isOn: $session.preferences.showLineNumbers)
            Text("The gutter marks each block's starting source line. Hover for its source range.")
                .font(.caption).foregroundStyle(.secondary)
            Toggle("Show automatic section numbers in gutters", isOn: $session.preferences.showSectionNumbers)
                .accessibilityIdentifier("show-section-numbers")
            Text("Display only. A sole document title stays unnumbered. Existing authored numbers are not repeated.")
                .font(.caption).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
            Toggle("Preserve source line breaks", isOn: $session.preferences.preserveLineBreaks)
            Picker("View", selection: $session.preferences.layoutMode)
            {
                Text("Pageless").tag("pageless")
                Text("Pages").tag("pages")
            }
            Picker("Paper size", selection: $session.preferences.paperSize)
            {
                Text("System default").tag("system")
                Text("A4").tag("a4")
                Text("US Letter").tag("letter")
                Text("US Legal").tag("legal")
            }
            Text("Page counts are estimates. Large objects remain on an expanded sheet. Printed breaks can differ.")
                .font(.caption).foregroundStyle(.secondary)
        }
    }

    @ViewBuilder var navigationSection: some View
    {
        LinkPreviewOptions(settings: session.previewSettings)
        Section("Navigation")
        {
            Toggle("Resolve Markdown file references", isOn: $session.preferences.implicitFileLinks)
            Toggle("Link numbered section references", isOn: $session.preferences.implicitSectionLinks)
            Text(
                """
                Unique .md/.markdown names and relative paths open in new tabs. Open a folder to enable file \
                lookup for external documents. Files in Monoleaf's local Documents can resolve siblings. \
                Refresh updates the index.
                """
            )
            .font(.caption).foregroundStyle(.secondary)
            Text(
                """
                Section references such as §9, #9, or $9 link only when one numbered heading matches. Code and \
                math remain literal.
                """
            )
            .font(.caption).foregroundStyle(.secondary)
            if session.referenceIndexTruncated
            {
                Text("The workspace reference index reached its limit. Use explicit links for missing files.")
                    .font(.caption).foregroundStyle(.secondary)
            }
        }
    }

    var historySection: some View
    {
        Section("History")
        {
            Button("Clear Viewing History", role: .destructive)
            {
                session.clearHistory()
            }
            Text("Highlights, comments, and reading notes are kept separately.")
                .font(.caption).foregroundStyle(.secondary)
        }
    }
}
