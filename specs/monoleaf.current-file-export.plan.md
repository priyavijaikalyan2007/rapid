<!-- SPDX-FileCopyrightText: 2026 Outcrop Inc -->
<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- File GUID: a0279803-99f3-4995-8c36-42f45f434bc0 -->
<!-- AGENT: Explicit current-file export with durable scoped authorization. -->

# Current-file export

An explicit current-file export writes directly when access permits. If macOS needs authorization,
select the existing source in NSOpenPanel instead of Save/overwrite. Copies and sidecars retain Save.
Keep source-stamp checks, coordinated atomic writes, cleanup choices and cancel behavior.

No pattern required - simple function/class suffices. Keep ordinary reader bookmarks read-only.
Add optional ReadingState.writeBookmark only after successful explicit write-back. Resolve that grant
only for the same canonical source path, use it for the write and balance its scope lifetime. Capture
a new bookmark after replacement. Retain a previous grant if bookmark encoding fails after a successful
write. Merge newer durable grants into stale tab snapshots without replacing reading positions.

Interfaces: ReaderSession.exportURL(source:destination:) returns the destination or its matching retained
write grant. writableBookmark(_:) creates native scoped write access. The existing writeReadingData
signature stays unchanged. AppDelegate.authorizeCurrentExport presents NSOpenPanel only after a denied
write. Current-file export never routes through NSSavePanel. No new background writes or workspace grants.

Files: Core/ReadingState.swift, Core/HistoryStore.swift, Tests/ReadingWriteGrantTests.swift, Shared/ReaderSession+Bookmarks.swift,
Shared/ReaderSession+Export.swift, Mac/AppDelegate+Export.swift, Mac/ReviewExportSmoke.swift,
Core/ReaderInformation.swift and task/evidence records. Tests cover legacy decoding, round trips,
newer-grant restoration, unrelated identity rejection, copies, explicit write-back and a fresh session.
Run Core/renderer/four Apple builds, native export, source-style and repository checks. Signed sandbox
external-file grant checks remain distinct from app-owned fixture tests. Do not claim provider acceptance
from temp-file tests. Commit separately from navigation. No publication or owner app replacement.

A later reader-only checkpoint must not erase an approved grant. Merge optional write access inside the existing
SQLite write transaction after freshness/deletion guards. Fresh explicit grants replace older grants.
