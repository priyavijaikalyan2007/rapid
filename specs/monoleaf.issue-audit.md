<!-- SPDX-FileCopyrightText: 2026 Outcrop Inc -->
<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- File GUID: 32df7014-a621-40be-b068-78edd84a4a3e -->
<!-- AGENT: Current Monoleaf issue disposition and remaining work. -->

# Monoleaf issue audit — 13 December 2026

## Current disposition

The 15 live open issues contain no additional completed implementation task to close. The owner then
confirms App Store approval/distribution. Apple lookup verifies1.1.0. Close release #107 and completed
website/launch-draft task #161. The repository then retains 14 open issues, including three parent trackers.
Current build 216 acceptance and historical submission receipts remain separate from unexecuted checks.

| Issue | Disposition | Remaining action |
| --- | --- | --- |
| #1 / #8 | Monoleaf parent trackers | Keep selected incomplete acceptance and direct distribution visible. |
| #11 | Acceptance | Normal-app distant position and offline/evicted provider recovery. |
| #14 | Reference measurements | Resource budgets, calibrated energy and broader workloads on reference hardware. |
| #24 | Provider acceptance | Physical mobile third-party cloud-provider export/recovery. |
| #27 | Tooling | Restore Mac XCTest UI initialization. Working CUA and signed native suites do not close this gate. |
| #28 | Hardware/accessibility | Additional display, minimum/Intel runtime, memory pressure, physical keyboard and VoiceOver coverage. |
| #65 | Direct distribution | Notarize the current216 Developer ID app and publish an approved direct download. |
| #89 | Investigation | Separate synthesized command failures from physical keyboard behavior. |
| #90 | Investigation | Identify and resolve the anonymous WebKit accessibility hit-region finding. |
| #94 | Share acceptance | Select the registered shortcut through Safari's system share picker. |
| #145 | Screenshot investigation | Earlier intermittent filename sample failures lack an established cause. Current216 presentation passes. |
| #128 / #134 | Security | Resolve or substantiate CodeQL alert 14 and confirm a clean default-branch rescan. |

Dependabot has zero open alerts. One CodeQL bad-tag-filter finding remains at a test assertion in
src/monoleaf/renderer/test/export-boxes.test.mjs:39. Fresh main scans report no configuration error.
This finding does not establish a production sanitizer defect. No finding is dismissed by this audit.
The earlier remediation PR #135 is merged. Security parents remain open while the current finding exists.

Issue #53's optional numbering and the completed implementation/submission tasks are already closed.
No unfinished check is marked passed to reduce the issue count. See [the publication record](monoleaf.publication110.json),
[build 216 QA](monoleaf.replace204.json) and the currentAudit field in monoleaf.issue-audit.json.

## Earlier audit snapshots

The following records describe earlier candidates and counts. The current disposition above supersedes them.


The 1.1 checks close #97/#100/#103 and #95/#96/#99 after native acceptance.
Annotation parent #5 is also complete. There are now 16 open issues, including five parent trackers.
Signed 1.1.0 build 154 passes exact payload checks and four Mac acceptance suites. The Mac copy is installed for QA.
Keep #94 for the Shortcuts share-sheet selection. The registered action and external URL handoff pass.
See [the selected candidate receipt](monoleaf.update11-candidate154.json). The sections below preserve the initial audit snapshot.

## Latest completion update

Close #95/#96/#99 after native default, Finder Services and phone/tablet font-menu acceptance.
Close parent #5 after its annotation children pass. Exact multiline comments and highlights survive a normal restart on installed build 154.
The selected signed candidate passes four Mac suites and four inspected screenshots.
Release Simulator file-picker and exact note-recovery cases pass twice per device class. Reader and Notes screenshots pass visual inspection.

Read-only bookmark write grants and cancellation pass. The owner approved one synthetic Proton Drive folder and file.
Native export, native reopen and normal-process recovery pass for that downloaded provider file.
This result does not establish cloud sync, offline eviction or mobile provider recovery. The initial approval block is resolved for this test.
The owner confirmed file-copy export only. Safari share-picker selection remains unconfirmed. The registered Shortcuts action itself runs successfully.

Fresh #89/#90 probes retain two expected failures, with no passing cases. Keep those investigations open.
Hardware/runtime and the remaining provider checks also stay open.
See [the candidate receipt](monoleaf.update11-candidate154.json) and [completion evidence](monoleaf.update11-completion.json).
No new notarization, App Store upload, submission or deployment occurred.

## Initial audit snapshot

The first release is complete and published for Mac, iPhone and iPad under Outcrop Inc.
The latest requested code is implemented and pushed. That development update is not in the public App Store build.
The latest records contain 166 renderer tests, 166 Core tests, four platform builds and five scoped Simulator executions.
Those executions include a real GitHub URL import. They do not establish the unexecuted Mac and hardware checks below.

Close completed first-release tasks #68 and #72. Their old submission/signing descriptions were stale.
Transfer the remaining mobile keyboard, VoiceOver and minimum-runtime coverage to #28.
Keep third-party provider export in #24 and the two investigations in #89/#90.
No unexecuted check is marked passed by this transfer.

At the initial snapshot, there were 23 open issues. Six are parent trackers: #1, #2, #3, #5, #6 and #8.
The other 17 items are listed below. Labels and titles now distinguish implemented work awaiting verification from active defects or proposals.

| Issue | Disposition | Remaining action |
| --- | --- | --- |
| [#94](https://github.com/priyavijaikalyan2007/rapid/issues/94) | Implemented, verify handoff | Run the Shortcuts share action and external URL handoff. Live URL-form import passes. |
| [#95](https://github.com/priyavijaikalyan2007/rapid/issues/95) | Implemented, verify on Mac | Check the installed app's Markdown-default consent and Finder/shell open behavior. |
| [#96](https://github.com/priyavijaikalyan2007/rapid/issues/96) | Implemented, verify on Mac | Execute Finder file/folder Services actions. Keep Finder as the folder default. |
| [#97](https://github.com/priyavijaikalyan2007/rapid/issues/97) | Fix implemented, verify on Mac | Resize the real window and check all navigation controls at narrow widths. |
| [#99](https://github.com/priyavijaikalyan2007/rapid/issues/99) | Implemented, inspect native menus | Check font groups and installed family selection. Trait/grouping unit tests pass. |
| [#100](https://github.com/priyavijaikalyan2007/rapid/issues/100) | Fix implemented, verify remaining input | Check native Mac multiline input and modified Return. Mobile paragraphs pass. Physical mobile keys remain #89/#28. |
| [#103](https://github.com/priyavijaikalyan2007/rapid/issues/103) | Implemented, verify on Mac | Check selection, quick actions and native Mac shortcuts. Mobile quick comments pass. |
| [#11](https://github.com/priyavijaikalyan2007/rapid/issues/11) | Acceptance follow-up | Check cross-process external-folder bookmark recovery and provider recovery using synthetic documents. |
| [#24](https://github.com/priyavijaikalyan2007/rapid/issues/24) | Acceptance follow-up | Check Mac read-only/write grants and third-party provider exports. Physical local iPad export is confirmed. |
| [#27](https://github.com/priyavijaikalyan2007/rapid/issues/27) | Environment blocked | Restore Mac UI-runner initialization. Mobile UI execution already works. |
| [#28](https://github.com/priyavijaikalyan2007/rapid/issues/28) | Hardware/runtime/accessibility follow-up | Check another display, minimum/Intel runtimes, physical keyboard, memory pressure and VoiceOver listening. |
| [#14](https://github.com/priyavijaikalyan2007/rapid/issues/14) | Reference measurements pending | Measure resource and energy budgets on reference hardware. Development-host measurements are available. |
| [#89](https://github.com/priyavijaikalyan2007/rapid/issues/89) | Investigation | Distinguish synthesized keyboard-input failure from actual hardware behavior before selecting a repair. |
| [#90](https://github.com/priyavijaikalyan2007/rapid/issues/90) | Investigation | Identify the anonymous accessibility hit region and verify a repair against the unsuppressed audit. |
| [#65](https://github.com/priyavijaikalyan2007/rapid/issues/65) | Direct distribution unfinished | Notarize the selected current candidate and verify/publish its approved direct download. |
| [#107](https://github.com/priyavijaikalyan2007/rapid/issues/107) | New release preparation | Prepare signed candidates, update release material, complete selected QA and obtain upload/submission approval. |
| [#53](https://github.com/priyavijaikalyan2007/rapid/issues/53) | Deferred optional proposal | Decide whether display-only subsection numbering belongs in a future scope. |

The current direct-download candidate has a verified Developer ID export for build111, but no matching notarization.
Historical build93 notarization does not cover build111 or the new feature source.
Remote SVG remains an unsupported format. It is not added to the selected release scope by this audit.

Finish selected Mac and share-handoff checks, then prepare a signed update under #107.
Keep hardware-dependent coverage and unresolved investigations visible. Do not treat publication or compilation as evidence that those checks passed.
The owner-edited Mac test scheme and historical signed/submitted receipts remain unchanged.
This audit performs no build upload, submission, notarization or website deployment.

Evidence: [machine-readable audit](monoleaf.issue-audit.json), [remote-content verification](monoleaf.remote-content.json),
[reading/opening verification](monoleaf.postrelease-feedback.json), [current candidate snapshot](monoleaf.release-candidate.json),
and [public Apple listing](https://apps.apple.com/us/app/monoleaf/id6837811940).
