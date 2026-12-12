// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: cd79f749-a9e9-48b7-828d-ab1ddca0d7d1
// COMPONENT: Native annotation inspector preferences
// PURPOSE: Expose comment layout and app-wide metadata choices in one focused category.
import SwiftUI

extension ReaderSettings
{
    @ViewBuilder var annotationsSection: some View
    {
        Section("Comment layout")
        {
            Stepper(
                "Default comment height: \(Int(session.preferences.inspectorAppearance.commentHeight)) pt",
                value: $session.preferences.inspectorAppearance.commentHeight,
                in: 96 ... 600,
                step: 20
            )
            Text("Drag the handle below a comment to resize that editor. Fonts and sizes are in Fonts and Text size.")
                .font(.caption).foregroundStyle(.secondary)
            Text("Comments use plain text. Notes can be stored as Markdown or plain text.")
                .font(.caption).foregroundStyle(.secondary)
        }
        Section("After writing reading data to this file")
        {
            Picker("Clear exported app data", selection: $session.preferences.exportCleanup)
            {
                ForEach(ExportCleanupPolicy.allCases)
                {
                    Text($0.label).tag($0)
                }
            }.accessibilityIdentifier("export-cleanup-policy")
            Text(
                """
                Clear only exported notes and annotations after a successful write-back. Copies keep app data. \
                Ask every time asks about clearing app data. File permission is separate.
                """
            )
            .font(.caption).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
        }
        exportedBoxesSection
        AnnotationAttributionOptions(settings: session.attributionSettings)
    }

    private var exportedBoxesSection: some View
    {
        Section("Exported annotation and notes boxes")
        {
            Stepper(
                "Border width: \(session.preferences.exportBorderWidth.formatted()) px",
                value: $session.preferences.exportBorderWidth, in: 0 ... 6, step: 0.5
            ).accessibilityIdentifier("export-box-border-width")
            Picker("Edit palette", selection: $exportPaletteDark)
            {
                Text("Light").tag(false)
                Text("Dark").tag(true)
            }.pickerStyle(.segmented)
            ForEach([
                PaletteRole.exportAnnotationBorder,
                .exportAnnotationBackground,
                .exportNotesBorder,
                .exportNotesBackground
            ], id: \.rawValue)
            {
                ReaderPaletteRolePicker(session: session, role: $0, dark: exportPaletteDark)
            }
            Text(
                "Each exported entry uses a Markdown quotation. These colors and borders apply when viewed in Monoleaf."
            )
            .font(.caption).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
        }
    }
}
