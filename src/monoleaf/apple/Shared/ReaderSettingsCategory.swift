// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// Repository: rapid
// File GUID: 070048fa-5307-4b82-b75d-18651a08488e
// Created: 2026
// COMPONENT: Monoleaf native UI
// PURPOSE: Configure native reading preferences without editing source documents.
// RELATES: ReaderSession.swift
// FLOW: Native view -> validated session -> document surface.

/// One category per focused native Settings page.
enum ReaderSettingsCategory: String, CaseIterable, Identifiable
{
    case appearance = "Appearance"
    case readingLayout = "Reading layout"
    case fonts = "Fonts"
    case textSize = "Text size"
    case navigation = "Navigation"
    case tables = "Tables"
    case remoteContent = "Remote content"
    case history = "History"
    case annotations = "Annotations"
    case help = "Help"
    case about = "About"

    var id: Self
    {
        self
    }

    var symbol: String
    {
        switch self
        {
        case .appearance: "circle.lefthalf.filled"
        case .readingLayout: "doc.richtext"
        case .fonts: "textformat"
        case .textSize: "textformat.size"
        case .navigation: "link"
        case .tables: "tablecells"
        case .remoteContent: "network"
        case .history: "clock"
        case .annotations: "highlighter"
        case .help: "questionmark.circle"
        case .about: "info.circle"
        }
    }
}
