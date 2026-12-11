<!-- SPDX-FileCopyrightText: 2026 Outcrop Inc -->
<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- File GUID: 12c859b1-26c7-4298-9c17-1ab94e7e4cdd -->
<!-- AGENT: Durable file/workspace sidebar layout and adaptive presentation. -->

# Sidebar restoration

Remember left visibility/tab and right visibility/tab. Workspace layout follows folder navigation. Standalone
files retain independent layouts. Restore closed panes too. Add an app-wide Remember Sidebar Layout option,
on by default. Keep layout metadata local and outside source Markdown. Older payloads remain readable.

No pattern required - simple function/class suffices. Use a Codable SidebarLayout value in existing history,
tab and workspace payloads. Timestamp layouts to choose the latest durable file/workspace state without
promoting stale tab snapshots. Normalize unknown tabs. Keep AppKit window restoration settings independent.
A SidebarLayoutSettings observable object owns the app-wide opt-out. Existing native bindings remain intact.

New files: Core/SidebarLayout.swift, Core/SidebarLayoutSettings.swift, Tests/SidebarLayoutTests.swift,
Shared/SidebarRestorationOptions.swift, Shared/ReaderSession+Sidebars.swift, Mac/ReviewSidebarSmoke.swift.
Modify Core/ReadingState.swift, WorkspaceRecord.swift, WorkspaceStore.swift, WorkspaceLibrary.swift,
AnnotationController.swift, ReaderInformation.swift; Shared/ReaderSession.swift, ReaderSession+History.swift,
ReaderSession+Workspaces.swift, ReaderSettings+Sections.swift, ReaderView.swift; Mobile/MobileReaderTabs.swift,
MobileReaderView.swift; Mac/ReaderWindowController.swift, ReviewLifecycleSmoke.swift, ReviewSettingsRelaunchSmoke.swift;
MobileUITests/ReadingLibraryUITests.swift, MobileReaderUITests.swift; Xcode memberships;
status, issue, changelog, conversation, help and knowledge records.

Checkpoint user layout changes immediately into session state and durable history/workspace metadata.
Suppress checkpoint feedback while restoring or hiding inactive/compact presentations. Mobile tab switches
must not turn temporary pane dismissal into a saved closed layout. Compact navigation uses a transient sheet
without replacing the remembered desktop/tablet layout. Resetting reader appearance does not reset this app option.

Write failing Core payload/precedence/normalization/persistence contracts and a native reopen regression.
Verify standalone files, open/closed panes, selected tabs, workspace switches, setting opt-out and separate
processes. Run complete component tests/platform builds, native lifecycle, style and repository checks.
Prepare a clean signed local Mac test ZIP. Preserve the owner's scheme edit. Publication remains separate.
