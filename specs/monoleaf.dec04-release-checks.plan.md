<!-- SPDX-FileCopyrightText: 2026 Outcrop Inc -->
<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- File GUID: f21e3089-0efa-46b2-8a33-7436713fbf8d -->
<!-- AGENT: Release dependency and physical-device verification corrections. -->

# Mobile release checks — 4 December 2026

Resume the preserved archive export and physical iPhone/iPad acceptance. No upload or submission is authorized.
The owner confirmed Xcode sign-in, device trust and UI Automation. Both device launch checks pass.

## Observed findings

Build 123 now exports to a verified App Store IPA and a separately signed device-testing copy.
Physical test-without-building runs lost UI automation authorization on the phone. A fresh test action passes the copy/Notes flow.
The iPad passes several workflows. Some notes/comment queries lose their element after focus, and a file-row query needs inspection.
Use the recorded failure videos and identifiers to separate test-query failures from application defects.

Update the pinned DOMPurify dependency from 3.4.17 to 3.5.1 as routine maintenance.
The owner explicitly excluded broader security work. Keep the existing sanitizer policy and app interfaces.
Use the upstream reproducer and normal regression/build checks to verify the update.

## Files and sequence

1. Add the upstream nested-form reparse reproducer in renderer/test/sanitizer.test.mjs and observe its failure.
2. Pin DOMPurify 3.5.1 in renderer/package.json and package-lock.json. Run the normal sanitizer/renderer tests.
3. Correct MobileReaderUITests.swift only where physical evidence proves a query or timing fault. Preserve intended assertions.
4. Run the affected physical scenarios, platform tests/builds and repository checks before committing.
5. Archive the new clean source with its numeric revision build. Preserve build 123 as historical evidence.
6. Install the exact Release device copy and public example documents for owner testing.
7. Record results in candidate/device receipts, monoleaf.status.md, monoleaf.issues.json, CONVERSATION.md and agentknowledge/history.jsonl.

No pattern is required. The existing sanitizer interface and native test helpers suffice.
No Markdown-rendering or persistence interface changes are planned. The Mac submission artifact remains unchanged.

## Owner-reported blockers after Release 125 testing

The owner confirmed that comments, notes, reopening and the real export destination work on the iPad.
The owner then reported that Open File does nothing and scrolling jumps/flickers, especially near the document end.
Build 125 remains a historical candidate. These defects block mobile readiness.

1. Add a native regression that taps Open File and expects the system picker in an isolated Simulator.
2. Replace conflicting file/folder importer presentations in apple/Mobile/MobileReaderView.swift with one presenter.
3. Add renderer host regressions for overlapping range identity and deferred scroll restoration during gestures.
4. Stabilize range mounting in renderer/src/host.mjs and page-layout.mjs if required. Retain bounded rendering and fragment jumps.
5. Verify bottom scrolling in real WebKit and the picker on phone/tablet. Run relevant renderer/core/platform checks.
6. Update MobileUITests/MobileReaderUITests.swift, renderer/test/host.test.mjs and applicable layout tests.
7. Record evidence in this plan, monoleaf.status.md, monoleaf.issues.json, CONVERSATION.md, CHANGELOG.md and history.jsonl.

No pattern required: existing view state and small renderer functions suffice.
The importer keeps the existing URL/session interfaces. Rendering retains worker range messages and bounded node counts.
UI callbacks remain thin. Viewport changes stay in the renderer rather than native document services.

## Bug investigation and executed evidence

The file-picker regression failed on iPad before implementation and passes after one shared file/folder presenter.
Host regressions failed first for overlapping DOM identity and repeated deferred ordinary scroll alignment.
Actual macOS WebKit reproduced 1,151 corrections and an 84-pixel bottom oscillation in a 443-block synthetic document.
The revised pageless renderer retains visible DOM and reaches a stable document bottom with zero corrections.
Paged view retains rendered blocks and stays at its final position. Rich content is enhanced only when added.

The phone native regression then found that heading navigation can lose its destination during tab presentation.
A further failing host regression models the late native reset. Explicit destinations now survive the short transition.
User touch, pointer, wheel and navigation keys cancel that restoration immediately. Ordinary scroll has no delayed restoration.
A picker test also needs to await native cancellation before opening the Documents menu.

All 147 renderer tests pass. Swift, repository, source style and four unsigned platform builds passed.
Five focused iPad native scenarios pass. Four phone cases pass, with heading/picker synchronization reruns in progress.
Preserve the owner-edited Mac test scheme. Build a new signed mobile candidate only from committed clean source.

## Fixed candidate handoff

The final native heading/picker/artifact rerun passes three cases on each Simulator.
Clean commit d5b0cb8 produces signed local build 126. Both Store and device-testing exports verify.
Normal app updates install build 126 on the physical iPad and iPhone 12 mini. CoreDevice confirms the build on both.
The owner must now retest Open File, the document bottom and existing reading data. Issues #84 and #85 remain open.
No mobile upload or submission occurred. The submitted Mac build 111 remains unchanged.
