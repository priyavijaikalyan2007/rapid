<!-- SPDX-FileCopyrightText: 2026 Outcrop Inc -->
<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- File GUID: f09a7a3a-ea11-451d-94ed-0894139b7170 -->
<!-- AGENT: User-controlled independent Mac window restoration. -->

# Window restoration options

The owner supersedes automatic restoration from build 194. Add Restore Last Window Position and Restore
Last Window Size under Settings > Reading layout on Mac. Both default off, including upgrades with an
existing saved frame. Reader-setting resets do not alter these app-wide window choices.

No pattern required - simple function/class suffices. Reuse native AppKit frame storage. A small observable
WindowPlacementSettings owns two independent app-default booleans, separate from per-document preferences.
Its init(defaults:) supports isolated tests. ReaderSession owns it. A native WindowPlacementOptions view
binds the two controls. ReaderWindowController consumes the current choices when it creates a window.

With both off or no saved frame, maximize on the main display. Size only centers saved dimensions on the
main display. Position only maximizes on the remembered display. Both restore the constrained saved frame.
A missing display recovers onto an available display. Remember regular frames even with restoration off,
so enabling restoration uses the last regular placement. Keep existing full-screen/presentation guards.

Affected files: new Core/WindowPlacementSettings.swift, Tests/WindowPlacementSettingsTests.swift,
Mac/WindowPlacementOptions.swift, Shared/ReaderSession.swift, Shared/ReaderSettings+Sections.swift,
Mac/ReaderWindowController.swift, Mac/ReviewLifecycleSmoke.swift, Mac/ReviewSettingsRelaunchSmoke.swift,
Core/ReaderInformation.swift, Xcode project memberships and documentation/knowledge/issue records.

Write failing defaults/independent persistence tests and native behavior checks before implementation.
Verify all four combinations, old saved frames with defaults off, unavailable displays and presentation.
Extend the separate-process test to cover both preference flags as well as the restored visible frame.
Run component tests/builds, native lifecycle and separate-process suites, source style and repository checks.
Commit verified source to main. Keep the owner's unrelated UI-test scheme edit. Prepare a clean signed local
Mac test ZIP after validation. Upload, submission, notarization and owner app replacement remain separate.
