<!-- SPDX-FileCopyrightText: 2026 Outcrop Inc -->
<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Repository: rapid -->
<!-- File GUID: 893d43c9-9dce-487d-a3de-591cfa398e71 -->
<!-- Created: 2026 -->
<!-- AGENT: Plan export grouping, appearance persistence and display-only section numbering. -->

# Export boxes and gutter numbering

Implement issue154 first, then the activated issue53. Investigate repeated export authorization separately
when the owner clarifies whether the request repeats after approval or only occurs on first export.
One first-use macOS write grant can be necessary because ordinary reader bookmarks are read-only.
Do not change sandbox entitlements or broaden ordinary document access.

No pattern required - simple function/class suffices. Extend the existing pure export functions and
preference value type. Keep native Settings as bindings. The parser labels generated blockquotes,
and the renderer maps bounded appearance choices to CSS. No arbitrary source HTML is enabled.

Export interface: AnnotationExporter.box(_ lines: [String]) -> [String]. Wrap each complete annotation
and the notes entry in standard Markdown blockquotes, in both layouts and sidecars. Keep canonical
replacement markers outside the quotes. Existing source-hash, source-line translation and literal
escaping remain in force. parseDocument identifies exported annotation/notes blockquotes only inside
recognized generated regions. Generated headings do not replace original source section context.

Settings interface: ReaderPreferences.exportBorderWidth: Double defaults to1, bounded0...6. Four
PaletteRole choices cover annotation/notes border/background, independently for light/dark. Add native
controls under Annotations, using existing palette and automatic persistence. The reader text contrast
guard includes the new surfaces. Existing records inherit defaults. Settings are view preferences, not
embedded styling instructions for other Markdown readers.

Numbering interface: saved showSectionNumbers defaults off. Compute deterministic heading numbers once
per parse, excluding generated headings. A sole document H1 title is unnumbered. Respect authored numeric
prefixes and avoid a duplicate gutter label for those headings. Other headings receive hierarchy labels
with skipped levels compressed. Display labels only beside headings, independently of source-line labels.
Never alter source, heading IDs, copy text, links or source maps. Persist through the existing preferences path.

Files for154: Core/AnnotationExporter.swift, Core/InlineAnnotationExporter.swift,
Core/ReaderPreferences.swift, Core/PaletteRole.swift, Core/ReaderPalette.swift,
Shared/ReaderSettings.swift, Shared/ReaderSettings+Annotations.swift, Core/ReaderInformation.swift,
Mac/ReviewExportSmoke.swift, Mac/ReviewSettingsRelaunchSmoke.swift,
Tests/ExportBoxTests.swift, Tests/AnnotationExporterTests.swift, renderer/src/parser.mjs,
renderer/src/export-appearance.mjs, renderer/src/palette.mjs, renderer/src/host.mjs,
renderer/src/implicit-links.mjs (generated headings must not reserve source heading IDs),
renderer/reader.css, renderer/test/export-boxes.test.mjs, and any affected export expectation tests.
Files for53: Core/ReaderPreferences.swift, Shared/ReaderSettings+Sections.swift,
Core/ReaderInformation.swift, Mac/ReviewSettingsRelaunchSmoke.swift,
renderer/src/section-numbering.mjs, renderer/src/parser.mjs, renderer/src/source-lines.mjs,
renderer/src/host.mjs, renderer/reader.css, renderer/test/section-numbering.test.mjs,
Tests/ReaderPreferencesPersistenceTests.swift.
Update plan, evidence, issues, status, changelog, conversation and knowledge records per verified commit.

Write and run failing Core/renderer tests before production edits. Verify exports and replacement safety,
old/new persisted records, source contexts and hostile text. Then run component tests, all four Apple
builds, native export/WebKit appearance checks, cross-process settings, source style and repository checks.
Retain unexecuted hardware/provider gates. Preserve the owner-edited UI-test scheme. Commit/push each
logical source change. Prepare a clean signed combined candidate only after source verification. Keep
submitted204 artifacts unchanged until a concrete release replacement decision.
