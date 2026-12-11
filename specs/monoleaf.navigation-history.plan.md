<!-- SPDX-FileCopyrightText: 2026 Outcrop Inc -->
<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- File GUID: 297ebfa6-8b34-4ddb-aef8-9cf730bc87cb -->
<!-- AGENT: One bounded history for explicit reading-location navigation. -->

# Unified reading navigation

Use the existing Back/Forward controls for explicit section jumps and document changes. Ordinary scrolling
updates the current location without adding stops. Restore the prior anchor, offset and zoom. New navigation
after Back discards the forward branch. Keep a bounded in-memory history per tab. A linked new tab inherits
the originating trail, while independent blank tabs start fresh. Do not change existing link/new-tab policy.

No pattern required - simple function/class suffices. ReadingNavigationHistory stores bounded ReadingState
snapshots, which already carry positions and scoped access references. Expose record(target:from:),
updateCurrent(_:), move(_:from:) and canGoBack/canGoForward. Copy a candidate history during traversal and
commit it only after a cross-file open succeeds. Within-file traversal restores the viewport without reopening.

The renderer exposes readingPosition() and restorePosition commands. Explicit jump commands emit a
navigationJump message with source/target positions. Restoration suppresses new history entries. Link events
include the immediate source viewport so the 250ms position debounce cannot lose the departure location.
Cancel stale position timers during jumps. Preserve epoch guards and reject stale native snapshots.

Affected files: new Core/ReadingNavigationHistory.swift and Tests/ReadingNavigationHistoryTests.swift;
Shared/ReaderSession.swift, ReaderSession+Navigation.swift; Mac/ReaderWindowController.swift;
Mobile/MobileReaderTabs.swift; renderer/src/host.mjs, renderer/test/host.test.mjs;
Mac/ReviewLifecycleSmoke.swift and a new ReviewNavigationSmoke.swift; Xcode memberships and records.

Write failing Core contracts and bridge tests first. Verify in-file and cross-file Back/Forward, nonzero
positions, forward-branch replacement, duplicate stops, bounded storage, new-tab trails and failed opens.
Retain access through captured bookmarks/roots. Restore the old renderer epoch when a failed open leaves
the old document visible. Run component/platform, native, mobile, source-style and repository checks.
Commit this work before the separate same-file export improvement. No publication or owner app replacement.
