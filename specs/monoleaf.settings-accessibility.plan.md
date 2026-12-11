<!-- SPDX-FileCopyrightText: 2026 Outcrop Inc -->
<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- File GUID: 19d297df-7a32-4995-bc6d-d062d95e322a -->
<!-- AGENT: Settings durability and accessible reader appearance repair plan. -->

# Settings durability and accessible appearance

Reproduce lost spacing, inspector, table and font preferences through actual session restoration. Store edits at
the session boundary, independently of whether the Settings sheet remains mounted. Restore saved data without
writing older values into app defaults. Compare restored tab preferences with the latest durable reading record. Preserve explicit per-tab positions and grants.
Keep existing document-specific choices. Do not replace user data or change published bundle identifiers.

No pattern required - simple function/class suffices. Keep the existing observable session and typed Core values.
ReaderSession applies preferences. ReadingState merges fresh preferences into explicit tab snapshots. ReaderPalette resolves
bounded color choices. Native controls show named presets, explanations and the actual app icon in About.

## Interfaces and affected files

- Shared/ReaderSession.swift and ReaderSession+Preferences.swift: model-owned automatic edit persistence and
  restorePreferences(_ value: ReaderPreferences), which applies saved data without updating defaults.
- Core/ReadingState.swift: latestForRestore(snapshot:stored:) compares the same document's durable timestamps.
- Shared/ReaderSettings.swift removes view-owned saves. ReaderSession+History.swift keeps checkpoint ownership.
- Tests/ReaderPreferencesPersistenceTests.swift expands new-field coverage. Reading-state tests cover freshness.
- Mac/ReviewSmoke.swift exercises actual session edit, stale-tab restore and unchanged app defaults.
- Core/ReaderPalette.swift and PaletteRole.swift/PaletteSwatch.swift as needed: accessible presets, 7:1 enhanced
  contrast, explicit body/link colors and checks against all relevant backgrounds. Legacy choices still decode.
- Shared/ReaderPaletteSettings.swift, ReaderPaletteRolePicker.swift and ReaderSettings+Sections.swift:
  named Standard, Blue/Amber, Grayscale and High Contrast presets, clear preview/help and readable labels.
- renderer/src/palette.mjs, reader.css and related tests: body/link roles, non-color link cues, system enhanced
  contrast response and visible table structure. Preserve author diagram colors and syntax semantics.
- Shared/ReaderAboutContent.swift plus existing Mac/Mobile asset catalogs: actual app icon and a matching
  slab-serif wordmark. Preserve scalable native metadata and accessible product naming.
- Native MobileUITests/MobileSettingsUITests.swift verifies newer controls and relaunch with isolated data.
- Specs issue map/receipt, README/help, CONVERSATION.md, CHANGELOG.md and agentknowledge/history.jsonl
  record scope and direct evidence. Preserve the owner's existing UI-test scheme edit.

## Standards and verification

Use Apple's color/accessibility guidance and WCAG 2.2 1.4.1, 1.4.3, 1.4.6 and 1.4.12 as measurable guidance.
Normal text targets at least 4.5:1. Enhanced presets target at least 7:1. Links retain underlines and table headers
retain semantics and weight, so hue alone does not carry meaning. Offer a blue/amber scheme and grayscale.
No claim of universal color-vision suitability or full WCAG conformance follows from color-ratio tests alone.
Test light/dark, every table region, system increased contrast, legacy decoding and spacing reflow.

Write and run failing regressions first. Then run Core/renderer suites, all four native builds, affected native
phone/tablet checks, exact Mac smoke, source checks and repository checks. Commit and push each verified scope.
Close implementation issues after evidence. Archive, upload, publication and broader device gates stay separate.

## Follow-up: clipped table guidance

The owner's Mac shows the last table help paragraph behind the Reset/Done bar at the scroll limit. Replace
ReaderSettings' outer safeAreaInset with a VStack containing the NavigationSplitView and a separately measured
footer. ReaderSettings+Tables gives both explanatory Text rows full vertical size. A native mobile geometry
case checks the paragraph stays above Done. Verify the compact Mac sheet through CUA using a synthetic app
instance, without changing the owner's reader preferences. Rebuild the final candidate after this correction.
