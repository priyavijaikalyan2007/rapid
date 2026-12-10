// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// Repository: rapid
// File GUID: d65fcd82-03dc-4d61-b41d-23d1477552c7
// Created: 2026
// COMPONENT: Monoleaf native UI
// PURPOSE: Configure native reading preferences without editing source documents.
// RELATES: ReaderSession.swift
// FLOW: Native view -> validated session -> document surface.

import SwiftUI

extension ReaderSettings
{
    var fontsSection: some View
    {
        Section("Fonts")
        {
            Picker("Body font", selection: $session.preferences.fontFamily)
            {
                Text("System Monospace").tag("ui-monospace")
                fontOptions(current: session.preferences.fontFamily)
            }
            font("Headings font", value: $session.preferences.headingFontFamily)
            font("Code font", value: $session.preferences.codeFontFamily)
            font("Table font", value: $session.preferences.tableFontFamily)
            font("Caption font", value: $session.preferences.captionFontFamily)
            inspectorFont("Annotation font", value: $session.preferences.inspectorAppearance.annotationFontFamily)
            inspectorFont("Notes font", value: $session.preferences.inspectorAppearance.notesFontFamily)
        }
    }

    var textSizeSection: some View
    {
        Section("Text size")
        {
            size("Body", value: $session.preferences.bodySize)
            ForEach(0 ..< 6, id: \.self)
            { index in
                size("Heading \(index + 1)", value: $session.preferences.headingSizes[index])
            }
            size("Code", value: $session.preferences.codeSize)
            size("Tables", value: $session.preferences.tableSize)
            size("Captions", value: $session.preferences.captionSize)
            Stepper(
                "Annotations: \(Int(session.preferences.inspectorAppearance.annotationSize)) pt",
                value: $session.preferences.inspectorAppearance.annotationSize,
                in: 9 ... 40
            )
            Stepper(
                "Notes: \(Int(session.preferences.inspectorAppearance.notesSize)) pt",
                value: $session.preferences.inspectorAppearance.notesSize,
                in: 9 ... 40
            )
            Stepper(
                """
                Character spacing: \
                \(session.preferences.characterSpacing.formatted(.number.precision(.fractionLength(2)))) em
                """,
                value: $session.preferences.characterSpacing,
                in: -0.05 ... 0.25,
                step: 0.01
            ).accessibilityIdentifier("character-spacing")
            Slider(value: $session.preferences.lineHeight, in: 1.1 ... 2.5)
            {
                Text("Line spacing")
            }.accessibilityIdentifier("line-spacing")
            Slider(value: $session.preferences.pageWidth, in: 320 ... 1800)
            {
                Text("Document width")
            }.accessibilityIdentifier("document-width")
        }
    }

    private func inspectorFont(_ title: String, value: Binding<String>) -> some View
    {
        Picker(title, selection: value)
        {
            Text("System Monospace").tag("ui-monospace")
            fontOptions(current: value.wrappedValue)
        }
    }

    func font(_ title: String, value: Binding<String>) -> some View
    {
        Picker(title, selection: value)
        {
            Text(title == "Code font" ? "System Monospace" : "Use body font").tag("")
            fontOptions(current: value.wrappedValue)
        }
    }

    @ViewBuilder func fontOptions(current: String) -> some View
    {
        let groups = FontChoices.grouped(
            installed: InstalledFonts.families, monospaced: InstalledFonts.monospacedFamilies, current: current
        )
        Section("Monospaced fonts")
        {
            ForEach(groups.monospaced, id: \.self)
            {
                Text($0).tag($0)
            }
        }
        Section("Other fonts")
        {
            ForEach(groups.other, id: \.self)
            {
                Text($0).tag($0)
            }
        }
    }

    func size(_ title: String, value: Binding<Double>) -> some View
    {
        Stepper("\(title): \(Int(value.wrappedValue)) pt", value: value, in: 9 ... 80)
    }
}
