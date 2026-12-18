// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: a131cb0a-9a32-4ddb-9cd4-0fe970c9ee63
// COMPONENT: Reading layout settings
// PURPOSE: Configure detection independently from numbering and show a live six-level sample.
import SwiftUI

struct SectionNumberingSettings: View
{
    @Binding var settings: SectionNumbering
    @Binding var automatic: Bool
    @State private var level = 0

    var body: some View
    {
        Section("Section numbering")
        {
            Toggle("Hide existing section numbers", isOn: $settings.hide)
                .accessibilityIdentifier("hide-section-numbers")
            Toggle("Show automatic section numbers", isOn: $automatic)
                .accessibilityIdentifier("show-section-numbers")
            Text("Changes affect the reader and Contents. The Markdown and your annotations keep the original text.")
                .font(.caption).foregroundStyle(.secondary)
            if settings.hide || automatic
            {
                detection
            }
            if automatic
            {
                format
            }
        }
        if automatic
        {
            if settings.scheme == "Custom"
            {
                custom
            }
            appendices
            preview
        }
    }

    @ViewBuilder private var detection: some View
    {
        Picker("Detect existing numbers", selection: $settings.detection)
        {
            Text("Conservative").tag("conservative")
            Text("Standard").tag("standard")
            Text("Custom").tag("custom")
        }
        if settings.detection == "custom"
        {
            TextField("Patterns", text: $settings.patterns, axis: .vertical)
                .lineLimit(2 ... 6).autocorrectionDisabled()
            Text(
                "Add one pattern per line, such as [Part {n}]. Use {n} once for the number. Standard rules still apply."
            )
            .font(.caption).foregroundStyle(.secondary)
            if settings.hasInvalidPatterns
            {
                Text("Monoleaf skips patterns without exactly one {n}.").font(.caption).foregroundStyle(.orange)
            }
        }
        else
        {
            Text(settings.detection == "standard"
                ? "Recognize common labels. Bare numbers need a matching sequence."
                : "Only recognize numbers that match nearby sections.")
                .font(.caption).foregroundStyle(.secondary)
        }
    }

    @ViewBuilder private var format: some View
    {
        Picker("Numbering scheme", selection: $settings.scheme)
        {
            ForEach(SectionNumbering.schemes, id: \.self)
            {
                Text($0)
            }
        }
        .accessibilityIdentifier("section-scheme")
        Picker("Placement", selection: $settings.inline)
        {
            Text("Inline").tag(true)
            Text("Gutter").tag(false)
        }
        .accessibilityIdentifier("section-placement")
        Text("A single leading level-one heading stays unnumbered. The first section below it starts at level 1.")
            .font(.caption).foregroundStyle(.secondary)
    }

    private var custom: some View
    {
        Section("Custom numbering")
        {
            Picker("Edit level", selection: $level)
            {
                ForEach(0 ..< SectionNumbering.count, id: \.self)
                { index in
                    Text("Level \(index + 1)").tag(index)
                }
            }
            let rule = $settings.custom[level]
            Picker("Number format", selection: rule.style)
            {
                styles
            }
            if level > 0
            {
                Toggle("Include parent numbers", isOn: rule.parents)
                if rule.wrappedValue.parents
                {
                    literal("Separator", rule.separator)
                }
            }
            literal("Prefix", rule.prefix)
            literal("Suffix", rule.suffix)
        }
    }

    private func literal(_ name: String, _ text: Binding<String>) -> some View
    {
        LabeledContent(name)
        {
            TextField(name, text: text).labelsHidden().autocorrectionDisabled()
                .multilineTextAlignment(.trailing)
        }
    }

    @ViewBuilder private var styles: some View
    {
        Text("1, 2, 3").tag("1")
        Text("A, B, C").tag("A")
        Text("a, b, c").tag("a")
        Text("I, II, III").tag("I")
        Text("i, ii, iii").tag("i")
    }

    private var appendices: some View
    {
        Section("Appendices")
        {
            Picker("Appendix numbering", selection: $settings.appendix)
            {
                Text("Use section scheme").tag("off")
                styles
            }
            if settings.appendix != "off"
            {
                literal("Appendix prefix", $settings.appendixPrefix)
                Text("Recognize Appendix, Annex and sections under Appendices.")
                    .font(.caption).foregroundStyle(.secondary)
            }
        }
    }

    private var preview: some View
    {
        Section("Numbering preview")
        {
            let numbers = previewNumbers
            let width = numbers.map(\.count).max() ?? 0
            let gutter = settings.inline ? "" : NavigationEntry.gutterSample(length: width)
            ForEach(numbers.indices, id: \.self)
            { index in
                let title = index < SectionNumbering.count ? "Level \(index + 1)" : "References"
                ContentsEntryLabel(title: title, number: numbers[index], gutterSample: gutter)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(numbers[index] + " " + title)
            }
        }
    }

    private var previewNumbers: [String]
    {
        guard settings.appendix != "off"
        else
        {
            return settings.samples
        }
        return settings.samples + [settings.appendixPrefix + settings.appendix]
    }
}
