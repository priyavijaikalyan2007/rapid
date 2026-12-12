<!-- SPDX-FileCopyrightText: 2026 Outcrop Inc -->
<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- File GUID: 40fda553-4b1d-44e0-9c03-4403689e9fe2 -->
<!-- AGENT: Authorized verification and replacement of the pending Monoleaf submissions. -->

# Monoleaf build 216 replacement submission

The owner authorizes checks across macOS, iPhone and iPad, followed by removal of the pending old
build and submission of the current build when checks pass. Freeze product source fe6a14e and version
1.1.0 build 216, matching the accepted signed Mac test candidate. The later main commit only adds records.
Preserve the unrelated owner-edited Mac UI scheme, published apps, existing artifacts and app data.

No pattern required. This is release operation and documentation work. No production API or schema changes.

1. Re-run Core/renderer/four builds from the clean product worktree. Inspect privacy, licenses, encryption
   declarations and dependencies. Run signed Mac review, lifecycle, artifact and presentation suites,
   settings relaunch and affected export/navigation checks. Preserve failed attempts and known limits.
2. Reuse the verified Mac build216 archive and create its local App Store export. Archive/export iOS216
   through the maintained mobile command from the same clean source. Validate signatures, versions,
   embedded renderer source, architectures, matching symbols, device families and exported IPA profile.
3. Run representative reading, selection/copy/paste, annotations/notes/export, reload/navigation, settings,
   section/preview and layout regressions on phone/iPad simulators. Repeat exact Release smoke checks.
   Check connected physical devices without changing their security controls. Ask for unavailable devices.
   Keep physical, VoiceOver, keyboard and other hardware coverage distinct from automated checks.
4. Refresh App Store Connect through UI. Inspect current build/status before any withdrawal. The native
   Chrome fallback is needed because the browser host is unavailable. Ask the owner to sign in directly.
5. Review metadata and screenshots against the release. Preserve Free pricing, Outcrop Inc, existing
   contact/privacy declarations and manual release. Refresh synthetic captures where the UI changed.
6. Upload verified Mac/iOS216 archives with Apple tools. Record transport IDs and confirm Apple processing.
   Once acceptance passes, withdraw the pending old review items, replace attachments, save and verify
   build216 on both platforms, then submit both for App Review under the owner's current authorization.
   Stop for authentication, legal acceptance or a material failed check that prevents release.
7. Record actual outcomes in specs/monoleaf.replace204.json, issue107/child task, issue map, release README,
   metadata/reviewer notes when changed, CONVERSATION and append-only history. Update specs index/status.
   Commit/push verified records directly to main. No website deployment or direct-download release is included.

New files: this plan and specs/monoleaf.replace204.json. Existing documentation targets: specs/monoleaf.issues.json,
specs/README.md, src/monoleaf/AppStore/README.md, metadata.json, REVIEW.md, CONVERSATION.md and
agentknowledge/history.jsonl. Preserve metadata/contact values unless the verified product change requires an update.


## Test harness repair after complete regression

Initial complete runs execute 61 cases per device. Phone has three failures and iPad five. Source locations and
sparse accessibility trees show stale unscoped labels and offscreen Settings controls. Before product edits,
repair MobileReaderUITests.swift to use the existing direct sidebar identifier, document-tab identifiers and
native annotation-count container. Add SettingsNavigation.reveal(_:in:) using the existing bounded, short-drag
helper. Reuse it from MobileSettingsUITests.swift and MobileReferenceUITests.swift. Retain assertions and re-run
all failed journeys against unchanged product source. No pattern required. A shared test helper suffices.
Native performance driver attempts also require separate fixture/setup diagnosis. Preserve each attempt.

The Release iPad Notes check also assumes the inspector starts closed. Preserved sidebar restoration correctly
opens it, so its unconditional toggle closes it. Repair only publicNotes(in:) in MobileToolbarUITests.swift to
open the inspector when needed, and re-run the Release native-file/Notes checks. Preserve the initial result.
