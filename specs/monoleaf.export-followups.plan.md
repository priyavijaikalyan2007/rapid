<!-- SPDX-FileCopyrightText: 2026 Outcrop Inc -->
<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Repository: rapid -->
<!-- File GUID: a570c31f-804a-4a8f-a4dd-83f61db5de24 -->
<!-- Created: 2026 -->
<!-- AGENT: Separate retained export choices from explicit file-write authorization and cleanup. -->

# Export follow-up bugs

The owner confirms repeated current-file authorization155 and forgotten export choices156. Cleanup
Ask controls local data removal only. It does not select destinations or authorize file writes.
Finish and commit156 separately, then reproduce155 in the actual sandboxed reader. Do not broaden
ordinary reading permissions, change system security controls or inspect owner document contents.

No pattern required - simple function/class suffices. Reuse existing ReaderPreferences persistence,
ReadingExportOptions and destination enums. Expose bindings in the export sheet, not temporary @State.
Remember content, metadata, layout and destination. Keep dataOnly derived from the chosen destination.
On mobile, map an unavailable Mac current-file destination to an annotated copy. Quick current-file and
copy menu commands use the saved options while preserving their explicit destination meanings.

156 interfaces: ReadingExportOptions adopts Codable with missing-field defaults. Persist
ReaderPreferences.exportOptions and exportDestination with backward-compatible defaults.
ReadingExportDestination.available(isMac: Bool) -> Self normalizes platform availability.
ReadingExportView receives Binding<ReadingExportOptions>, Binding<ReadingExportDestination> and the
existing cleanup-policy binding. Edits use existing automatic preference saves. Opening/cancelling
exports does not write files or clear app data.

156 files: Core/ReadingExportOptions.swift, Core/ReadingExportLayout.swift,
Core/ReadingExportDestination.swift, Core/AnnotationMetadataOptions.swift, Core/ReaderPreferences.swift,
Shared/ReadingExportView.swift, Shared/ReaderView.swift, Mac/AppDelegate+Export.swift,
Mac/ReviewSettingsRelaunchSmoke.swift, Core/ReaderInformation.swift,
Tests/ExportChoicePersistenceTests.swift, MobileUITests/MobileSettingsUITests.swift and verification records.

155 investigation: an isolated signed sandbox probe reused an approved external synthetic file across
atomic replacements and fresh processes, including a stale bookmark. Platform access can persist.
The CUA service timed out for almost three hours while the probe's picker was open. Do not repeat that
host call. Reuse only that test application's approved synthetic bookmark for actual-reader regression.
Require its separate QA bundle ID before reading probe defaults. Verify read-only viewing plus retained
write access, current memory versus durable state, fresh authorization, and restart. Add a failing
production-boundary regression before changing grant selection or persistence.

Run failing tests before implementation, then component/platform builds, exact native checks,
two-process settings and applicable phone/iPad controls. Keep provider/hardware and unexecuted checks
separate. Preserve the owner scheme and already submitted204 artifacts. Commit/push verified changes.

155 concrete files after investigation: Mac/ReviewExportAccessSmoke.swift,
Mac/ReviewSettingsRelaunchSmoke.swift, apple/Monoleaf.xcodeproj/project.pbxproj,
Shared/ReaderSession+Bookmarks.swift, Shared/ReaderSession+Export.swift, Mac/AppDelegate+Export.swift,
Shared/ReaderSettings+Annotations.swift, Shared/ReadingExportView.swift, Core/ReaderInformation.swift,
and plan/evidence/issue/status/change/conversation/knowledge records. The regression is gated to a
separate QA bundle ID and uses only the synthetic file's previously approved app-scoped bookmarks.
Test an active read-only reader with a durable write grant, two writes, a fresh process, and a stale
in-memory tab that lacks the durable grant. Error diagnostics contain only domain/code.
