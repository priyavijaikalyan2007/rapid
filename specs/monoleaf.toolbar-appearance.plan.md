<!-- SPDX-FileCopyrightText: 2026 Outcrop Inc -->
<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- File GUID: 9cf3a243-d5a3-4b2a-ab9f-527a1134cf1b -->
<!-- AGENT: Direct native appearance toolbar control plan. -->

# Reader toolbar appearance control

Use one shared SwiftUI Menu with a primary action for direct Light/Dark switching. Its native secondary menu
retains System, Light and Dark. Bind the existing appearance-mode AppStorage setting, so Settings and every
reader window stay consistent. Resolve System from the native color-scheme environment. Keep readable action
labels, a stable accessibility identifier and a visible sun/moon symbol. Add no custom shortcut or new storage.

No pattern required - simple function/class suffices. This view composes existing appearance behavior.

Files: Shared/ReaderAppearanceControl.swift, Shared/ReaderView.swift, Mobile/MobileReaderToolbar.swift,
Monoleaf.xcodeproj/project.pbxproj, MobileUITests/MobileToolbarUITests.swift, ReaderInformation.swift, README,
issue map/receipt, CONVERSATION.md, CHANGELOG.md and agentknowledge/history.jsonl.

The shared view owns only UI state binding and native interaction. Existing ReaderView and WebKit appearance
handling apply colors without reparsing or changing reader preferences. The control stays visible on Mac and
expanded iPad top toolbars, and on compact phone bottom toolbars. Verify this geometry on phone and tablet.
Write a failing native case for the absent control. Then verify direct switching, persisted selection and the
System menu on phone/tablet, native Mac interaction, Core/renderer tests, four builds and source/repository checks.
Commit/push this feature separately from the completed Settings repairs. Prepare a fresh signed candidate.
