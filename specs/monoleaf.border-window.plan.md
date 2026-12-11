<!-- SPDX-FileCopyrightText: 2026 Outcrop Inc -->
<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- File GUID: b4d9d7c7-f3fb-4604-ad7f-b52da8581398 -->
<!-- AGENT: Honor explicit border widths and restore regular Mac window placement. -->

# Table borders and window placement

The automatic window choice below is superseded by [window restoration options](monoleaf.window-options.plan.md).

The owner confirms that build 191 retains note/annotation fonts, first-column emphasis, table colors,
character spacing, document width and Ask Every Time cleanup across quit/relaunch. Close persistence
acceptance 136 with that evidence. Track the ineffective 0.5 px table border separately.

No pattern required - simple function/class suffices. Preserve native platform behavior and owner data.
Keep the uncommitted owner UI-test scheme edit. Commit the border correction before window persistence.

## Explicit table borders

Affected files: renderer/reader.css, renderer/test/table-appearance.test.mjs, Mac/ReviewTableSmoke.swift,
application status/help/evidence records and the GitHub issue map.

Write failing computed-style tests for 0, 0.5 and 3 px with enhanced contrast active, including virtual table
boundaries. Verify the real WebKit styles and unchanged epoch. Remove only the silent enhanced-contrast
width minimum. Preserve enhanced colors, header semantics, non-color highlight cues and border switches.
Keep font/math/diagram appearance unchanged. Verify the complete renderer suite and native table review.

## Native regular-window restoration

Affected files: Mac/ReaderWindowController.swift, Mac/ReviewLifecycleSmoke.swift, application help/status,
knowledge and issue records. Reuse AppKit saveFrame(usingName:) and setFrameUsingName(_:).

Define init(application:windowPlacementName:) with an optional explicit acceptance name. Normal windows use
one application frame name. Temporary smoke/demo windows do not read or write owner frame preferences.
The controller restores a saved regular frame, otherwise maximizes inside the usable screen. Constrain
restoration to a currently available screen. Native move/resize delegates save visible selected regular windows.
Custom single-display presentation, native full-screen transitions and minimized state must not replace it.
No additional preference is needed for normal remembered window behavior.

Write failing native round-trip checks first. Verify first launch, saved size/position, multiple tabs sharing
placement, presentation exclusion and recovery from an unavailable display. Add a separate-process frame
probe using a unique test-only AppKit frame name. Avoid a hand-built geometry store or a new schema.

Run component tests/builds and source/repository checks. Prepare a signed local test build after verified
commits. App Store upload/submission, owner app replacement and operating-system setting changes remain separate.
The independent filename screenshot check in issue 145 remains a release gate until investigated.
