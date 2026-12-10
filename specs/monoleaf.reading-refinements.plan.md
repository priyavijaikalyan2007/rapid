<!-- SPDX-FileCopyrightText: 2026 Outcrop Inc -->
<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- File GUID: 4cdfba4d-6085-4d4b-b567-0b0645d42cf3 -->
<!-- AGENT: Extended table preferences, annotation controls and persistent reading-library workflow. -->

# Reader refinements

The owner requests eleven refinements. New feature groups #112 preferences, #113 annotations and #114 reading
library track child issues #115–#125. Existing completed feature records remain closed. Publication stays separate.
The owner selects a Start tab on bare launch while retaining/restoring all previous document tabs behind it.
Explicit file opens select that file. Comments currently store plain text. Notes store Markdown or plain text.
Expand/collapse-all and created/updated timestamps already exist. Improve their discoverability and configuration.

No new GoF pattern is required. Use small Codable values, actor-owned SQLite operations and native SwiftUI
composition. Keep UI entry points thin. Do not add browser editors, a collaboration service or a database ORM.
Preserve plain quoted source, native focus/undo, document grants, source files and unrelated owner scheme edits.
All QA uses synthetic stores and documents. Identity capture is opt-in and does not silently inspect accounts.

## Interfaces and behavior

- TableAppearance: Codable/Equatable/Sendable has bounded borderWidth, innerBorders, outerBorders,
  footerRow, firstColumn and lastColumn. ReaderPreferences decodes missing tableAppearance/characterSpacing
  with legacy defaults and normalizes values before the renderer bridge.
- PaletteRole gains independent header/footer/edge-column inks/surfaces and border color. Text remains
  contrast-checked against its actual surface. The final body row is a footer only when enabled.
  Split tables mark global first/last groups so footer and outside borders do not repeat at every chunk.
- applyTableAppearance(document, value) validates numeric/class inputs. Character tracking uses bounded em units.
  Math and authored diagram geometry keep normal tracking. Copy/source content remains unchanged.
- ReaderSession.openSettings(category:) selects the requested category, including when Settings is already open.
  The Mac Help command routes to that category and stops creating another Help window.
- InspectorAppearance: Codable/Equatable/Sendable has annotation/note family and size plus bounded comment height.
  Native editor updates change typing/display attributes without replacing the active draft or selection.
- AnnotationIdentity: Codable/Equatable/Sendable stores bounded entered author/device labels. New optional
  creation/update identity fields preserve old records. Timestamps already exist. Creation metadata is immutable.
  Display/export options control optional attribution. Default identity capture is off.
- AnnotationStore.removeAll(expected:document:path:) uses one transaction and compares the full current set.
  A concurrent difference rejects deletion. Notes/source remain untouched. restore uses all-or-nothing conflict checks.
  Controller bulk operations preserve drafts, support undo, and publish metadata changes after successful writes.
- ReadingDataSummary: Identifiable/Sendable returns document identity/path, annotation count and notes presence.
  AnnotationStore.summaries(query:limit:offset:) pages metadata, including unopened files. summaries(paths:)
  batches visible Files rows. Neither operation reads Markdown or decodes annotation payloads.
- ReadingLibraryView searches/paginates all app-owned saved-reading metadata and related known workspaces.
  Clear Viewing History does not remove notes/library entries. Opening uses existing bookmark/grant recovery.
- ReaderStartView offers recent files, workspaces, saved-reading library and native Open actions. A Start tab is
  selected at normal launch; previous document tabs remain restored and initially suspended until selected.
  Persisted mobile tab descriptors use existing ReadingState grants and keep note closure/drain semantics.

## Files

Modify apple/Core/ReaderPreferences.swift, PaletteRole.swift, ReaderPalette.swift, ReadingAnnotation.swift,
AnnotationStore.swift, AnnotationController.swift, AnnotationExporter.swift, ReaderInformation.swift,
WorkspaceStore.swift, WorkspaceLibrary.swift and relevant existing Core tests.
Create Core/TableAppearance.swift, InspectorAppearance.swift, AnnotationIdentity.swift, AnnotationAttributionSettings.swift,
ReadingDataSummary.swift, tab-restoration value/policy as required, and focused Core tests for each data boundary.
Modify Shared/ReaderSettings.swift, ReaderSettingsCategory.swift, ReaderSettings+Sections.swift,
ReaderSettings+Typography.swift, ReaderPaletteSettings.swift, ReaderSession.swift, ReaderSession+Preferences.swift,
ReaderView.swift, AnnotationInspector.swift, AnnotationRow.swift, NativeCommentEditor.swift, NativeNotesEditor.swift,
SidebarView.swift, FolderRow.swift and ReaderSession+Navigation.swift.
Create Shared/ReaderSettings+Tables.swift, ReaderSettings+Annotations.swift, reusable palette controls,
NativeEditorFont.swift, resizable comment view, ReadingDataBadges.swift, ReadingLibraryView.swift,
ReaderStartView.swift and ReaderSession+ReadingLibrary.swift as implementation requires.
Modify Mac/AppDelegate.swift, AppDelegate+Information.swift, ReaderWindowController.swift and mobile tab/view coordination.
Register new native files in apple/Monoleaf.xcodeproj/project.pbxproj. Preserve the owner's separate scheme delta.
Modify renderer/src/palette.mjs, host.mjs, parser.mjs, table-groups.mjs and reader.css.
Create renderer/src/table-appearance.mjs and table-appearance tests. Expand palette and grouped-table regressions.
Extend MobileSettingsUITests, MobileReaderUITests and focused annotation/library/start-page native tests.
Update component README, specs/monoleaf.issues.json, monoleaf.status.md, phase receipts, agentknowledge,
CHANGELOG.md and CONVERSATION.md. Add any further files to the inventory before introducing them.

## Sequence and validation

1. Establish baseline. Current 181 Core and 169 renderer cases pass.
2. Write failing Core/renderer tests for preferences, contrast, grouped-table/footer semantics and tracking.
   Implement table preferences and character spacing. Verify help routing with synthetic native UI.
3. Commit verified preference/Help changes with issue evidence.
4. Write failing annotation tests for old-record decoding, provenance, concurrent-safe bulk deletion/undo and font bounds.
   Improve cards, resizing, typography, bulk controls and attribution. Verify native multiline draft/focus behavior.
5. Commit verified annotation changes with issue evidence.
6. Write failing real SQLite tests for summary paging/search/badges, notes persistence after history clear and tab restoration.
   Implement start page and reading library. Restore all prior document tabs behind selected Start.
7. Run appropriate native phone/tablet and synthetic Mac checks, Core/renderer suites, all four builds, repository and style checks.
   Do not claim physical-device, VoiceOver or unavailable hardware acceptance from simulator checks.
8. Commit and push verified work in logical steps, close completed child issues before publication, and prepare a fresh local test build.
   Do not upload, submit, install over the owner app or publish a website as part of this implementation.

Annotation implementation also adds Core/AnnotationAttributionPolicy.swift, AnnotationMetadataOptions.swift,
AnnotationMetadataField.swift and AnnotationController+Inspector.swift. Shared/AnnotationMetadataView.swift and
CommentResizeHandle.swift render configurable metadata and an accessible bounded resize control. Optional export
metadata uses the same fields and remains off unless selected in ReadingExportView. Core tests live in
InspectorAppearanceTests.swift, AnnotationAttributionTests.swift and AnnotationBulkTests.swift.

Shared/AnnotationActions.swift provides labeled bulk actions, scoped native confirmation and Undo. Native editor
font updates preserve selected ranges. Per-card resize heights are transient inspector state; the default height
persists with InspectorAppearance. ReaderSettings+Annotations.swift and AnnotationAttributionOptions.swift expose
layout and independent app-wide metadata preferences. Metadata export stays off unless explicitly selected.

The library phase adds Core/AnnotationStore+Summaries.swift, ReadingDataSummary.swift, ReadingLibrary.swift,
WorkspaceStore+ReadingLibrary.swift and DocumentTabsStore.swift. File rows batch metadata requests and update
from committed-store notifications. Root changes reset the badge cache. Workspace discovery scans bounded
pages of all known roots and matches saved metadata with directory boundaries. Separate file/workspace cursors
prevent duplicate roots while loading more files. Metadata survives viewing-history deletion.
Shared/ReaderStartView.swift, ReadingLibraryView.swift, ReadingDataBadges.swift and ReaderSession+ReadingLibrary.swift
provide native navigation. Mac/AppDelegate+Tabs.swift and ReviewStartTabsSmoke.swift cover real native restored
tab order, selected Start and suspended renderers. MobileReaderTabs stores ordered ReadingState descriptors and
keeps Start transient. MobileUITests/ReadingLibraryUITests.swift verifies relaunch, notes, live badges and search.
Core tests are ReadingLibraryTests.swift and ReadingLibraryModelTests.swift.

Shared/ReaderSession+History.swift now owns existing checkpoint/history operations so ReaderSession remains
under 500 lines. iPad uses an inline right pane after real focus traces showed UIKit focus followed by modal
inspector dismissal. Phone keeps its compact inspector. Temporary focus probes were removed. The Mac smoke
also verifies that explicit restored positions take priority over a stale record in the same real history database.
