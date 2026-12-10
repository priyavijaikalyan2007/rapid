<!-- SPDX-FileCopyrightText: 2026 Outcrop Inc -->
<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- File GUID: 3aeb2168-915c-48f6-b9cd-c3b5cfa6f841 -->
<!-- AGENT: Export cleanup and native navigation/read-library refinement plan. -->

# Reading-data cleanup and native library refinement

No pattern required - simple function/class suffices. Keep rendering, storage and UI responsibilities separate.

1. SidebarView retains the native text segmented picker when it fits. A two-column grid of native text buttons
   replaces icon-only and menu fallbacks. Keep selected traits, visible selection and native focus behavior.
2. Capture current Start, workspace selection and Reading Library through native CUA/XCTest screenshots.
   Use Apple file-browser patterns: bounded page width, workspace folder cards, native file rows, short path
   context, consistent badges and clear search. Keep all existing open, restore, paging and forget behavior.
3. Shared WorkspaceCard, ReaderFileRow and workspace-browser views compose the existing libraries and actions.
   ReaderStartView, ReadingLibraryView and WorkspaceMenu own presentation only. No custom icons or new backend.
4. ReaderPreferences gains a typed post-export policy with Never as the legacy/default behavior. Options are
   Always, Ask every time and Never. Settings > Annotations and export options share the saved per-file choice.
5. AnnotationStore clears selected exported fields in one conditional SQLite transaction. Compare the original
   snapshot, not enriched export locations. Reject concurrent edits. Copies, canceled writes and failures never clear.
6. AnnotationController applies cleanup using its existing ordered-write and conflict-preservation behavior.
   Keep an Undo snapshot until another edit. ReaderSession presents Ask after successful current-file export.
   AppDelegate+Export integrates only after the writer succeeds. Source reload must retain explicit tab positions.

Affected files include SidebarView, ReaderStartView, ReadingLibraryView, WorkspaceMenu, new shared card/row/browser
views and their Xcode membership; ReaderPreferences, export policy/cleanup snapshots, AnnotationStore/controller,
ReaderSession+Export, ReaderView, ReadingExportView, ReaderSettings+Annotations, AppDelegate+Export; relevant Core
and native tests; specs issue maps/results, README/help, CONVERSATION, CHANGELOG and knowledge history.

Write failing behavior tests first. Test conditional cleanup, selected fields, legacy/default policy, canceled or
failed exports, conflicts and Undo. Test visible sidebar text at narrow widths, actual folder/file navigation,
search/paging and current-reading restoration. Verify native layouts on Mac and compact/mobile displays, standard
and dark appearance, component tests/builds and source/repository checks. Commit verified scopes separately.
