// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: b9737b9d-a7db-41c5-986f-60703033001c
// COMPONENT: Reader color roles
// PURPOSE: Name supported reader elements independently of native or CSS controls.
import Foundation

enum PaletteRole: String, CaseIterable, Sendable
{
    case heading1, heading2, heading3, heading4, heading5, heading6
    case caption, equation, calloutText, calloutBackground, calloutBorder
    case tableText, tableBackground, tableHeaderBackground, rowAlternate, columnAlternate
    case tableHeaderText, tableFooterText, tableFooterBackground
    case firstColumnText, firstColumnBackground, lastColumnText, lastColumnBackground, tableBorder
    case readerText, readerBackground, linkText
    case exportAnnotationBorder, exportAnnotationBackground, exportNotesBorder, exportNotesBackground

    var label: String
    {
        switch self
        {
        case .exportAnnotationBorder: "Annotation box border"
        case .exportAnnotationBackground: "Annotation box background"
        case .exportNotesBorder: "Notes box border"
        case .exportNotesBackground: "Notes box background"
        case .readerText: "Document text"
        case .readerBackground: "Document background"
        case .linkText: "Links"
        case .heading1: "Heading 1"
        case .heading2: "Heading 2"
        case .heading3: "Heading 3"
        case .heading4: "Heading 4"
        case .heading5: "Heading 5"
        case .heading6: "Heading 6"
        case .caption: "Captions"
        case .equation: "Equations"
        case .calloutText: "Callout text"
        case .calloutBackground: "Callout background"
        case .calloutBorder: "Callout border"
        case .tableText: "Table text"
        case .tableBackground: "Table background"
        case .tableHeaderBackground: "Table header background"
        case .rowAlternate: "Alternate rows"
        case .columnAlternate: "Alternate columns"
        case .tableHeaderText: "Header text"
        case .tableFooterText: "Footer text"
        case .tableFooterBackground: "Footer background"
        case .firstColumnText: "First-column text"
        case .firstColumnBackground: "First-column background"
        case .lastColumnText: "Last-column text"
        case .lastColumnBackground: "Last-column background"
        case .tableBorder: "Table borders"
        }
    }

    var isSurface: Bool
    {
        [
            .readerBackground,
            .exportAnnotationBackground,
            .exportNotesBackground,
            .calloutBackground,
            .tableBackground,
            .tableHeaderBackground,
            .rowAlternate,
            .columnAlternate,
            .tableFooterBackground,
            .firstColumnBackground,
            .lastColumnBackground
        ].contains(self)
    }

    static var tableRoles: [Self]
    {
        [
            .tableText,
            .tableBackground,
            .tableHeaderText,
            .tableHeaderBackground,
            .tableFooterText,
            .tableFooterBackground,
            .firstColumnText,
            .firstColumnBackground,
            .lastColumnText,
            .lastColumnBackground,
            .rowAlternate,
            .columnAlternate,
            .tableBorder
        ]
    }

    var defaultChoice: PaletteSwatch
    {
        switch self
        {
        case .exportAnnotationBorder, .exportAnnotationBackground: .orange
        case .exportNotesBorder, .exportNotesBackground: .blue
        case .linkText: .blue
        case .heading1, .heading4, .calloutBackground, .calloutBorder, .columnAlternate, .firstColumnBackground: .blue
        case .heading2, .equation: .purple
        case .heading3, .lastColumnBackground: .teal
        case .caption, .tableHeaderBackground, .tableFooterBackground, .rowAlternate, .tableBorder: .gray
        default: .neutral
        }
    }
}
