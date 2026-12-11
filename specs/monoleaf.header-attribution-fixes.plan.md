<!-- SPDX-FileCopyrightText: 2026 Outcrop Inc -->
<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- File GUID: e07cc54d-1785-4be3-b3ad-2f6783d10437 -->
<!-- AGENT: Header-row controls and editable attribution settings regression plan. -->

# Header and attribution settings fixes

The owner reports no header-row style switch and disabled author/device labels in Settings > Annotations.
Expose an independent header-row switch, with existing header colors clearly labeled. Keep header semantics
when styling is off. Existing settings decode header styling as enabled so current documents retain their look.
Allow label editing while identity recording is off. Recording remains opt-in and existing creation identity
stays unchanged. Preserve spaces while typing labels. Trim labels only when creating the recorded identity.

No pattern required - simple function/class suffices. Existing typed preferences, native controls and renderer
boundary remain in use. UI binds preferences. Core owns decoding and identity policy. Renderer applies CSS classes.

## Interfaces and files

- Core/TableAppearance.swift adds headerRow: Bool, default true, with legacy decoding support.
- Shared/ReaderSettings+Tables.swift adds the header toggle and labels the existing header color section clearly.
- renderer/src/table-appearance.mjs maps headerRow to monoleaf-table-header, default true.
- renderer/reader.css uses table body colors for unstyled headers and header colors when enabled. Print stays readable.
- Shared/AnnotationAttributionOptions.swift keeps labels enabled and explains the separate capture switch.
- Core/AnnotationAttributionPolicy.swift preserves draft whitespace and trims recorded identity values.
- Tests/TableAppearanceTests.swift and AnnotationAttributionTests.swift cover persistence and editing/capture boundaries.
- renderer/test/table-appearance.test.mjs covers header on/off/default and actual CSS color precedence.
- MobileUITests/MobileSettingsUITests.swift covers reachable header control, editable labels, spaces and relaunch.
- specs/monoleaf.issues.json, task receipt/status, README/help as needed, CONVERSATION.md, CHANGELOG.md and
  agentknowledge/history.jsonl record the fixes and evidence. Existing owner scheme edits stay untouched.

## Verification

Write failing Core, renderer and native UI cases first. Implement fixes, then run Core/renderer suites and
four native builds. Verify affected native settings on phone and tablet with isolated test data. Run repository
and source checks. Commit/push verified changes and close the new bug issues before publication. Prepare a
fresh clean-source signed local Mac test candidate, without replacing the owner app or publishing a release.
