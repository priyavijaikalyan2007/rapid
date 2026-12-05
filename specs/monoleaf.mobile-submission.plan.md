<!-- SPDX-FileCopyrightText: 2026 Outcrop Inc -->
<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- File GUID: b3af7685-d8fa-4b6c-91d1-ea696ee7c05d -->
<!-- AGENT: Final mobile verification and authorized submission plan. -->

# Mobile submission — 5 December 2026

The owner authorizes remaining mobile checks, final assets, upload and App Review submission.
Keep manual public release and the submitted Mac111 artifact unchanged.
Use signed mobile133 from clean f234eb5 unless a reproduced defect requires a replacement candidate.
Preserve the unrelated owner-edited Mac UI-test scheme.

No pattern required. Existing native acceptance tests and Apple distribution tools suffice.
Add native acceptance methods to MobileUITests/MobileToolbarUITests.swift for keyboard commands and accessibility auditing.
No new production interface or data schema is planned. Tests use synthetic documents and isolated test sessions.
Run these checks before any production repair. A reproducible defect requires its own failing test and verified fix.
Request the human VoiceOver listening check. Report physical keyboard availability separately from synthesized keyboard events.
Attempt the declared iOS18 minimum runtime through Apple's official catalog. Never substitute compile success for runtime execution.

Create current screenshots using public AppStore/Fixtures on task-owned phone and tablet Simulators.
Use clean133 production source and a Release Simulator build. Validate dimensions, opacity and actual content.
Compare screenshots to verified signed resources and owner-confirmed behavior. Do not inspect personal documents or reading data.
Check native Files selection and reopen using synthetic examples. Keep unexecuted cloud-provider checks explicit.

Update MOBILE-LISTING.md, monomark.status.md, monomark.issues.json, CONVERSATION.md, agentknowledge/history.jsonl,
mobile release/screenshot/submission receipts and this plan as actual results become available.
Read the live iOS listing and review/privacy/compliance fields. Preserve Free, Outcrop Inc and manual release.
Upload the verified existing archive, verify Apple processing, attach the correct build and submit for review when checks pass.
Stop for owner sign-in, unexpected legal acceptance, or a material unresolved defect. Continue independent work meanwhile.

## Final outcome

Submit the preserved clean-source build133 through Xcode Organizer after verifying its archive and resources.
Verify Apple processing, attach133, update the mobile listing and keep manual public release.
Capture five Release Simulator screenshots from public files and verify their processed remote counts.
Exercise actual Files selection and notes recovery on the Release phone and tablet applications.
Record the successful App Review submission in monoleaf.mobile-submission133.json.

No pattern required. This work adds native acceptance tests, release evidence and store assets.
No production interface, source behavior or data schema changed. The submitted binary remains clean f234eb5.

## Open investigations and acceptance limits

Synthesized Command-F/Open probes fail on both Simulator classes. No physical keyboard is available.
The unsuppressed accessibility audit reports a small anonymous WebAccessibilityObjectWrapper hit region.
The audit does not identify the affected element. Keep #89 and #90 open without claiming a proven cause.
Scene-command, native-responder and standalone-link sizing experiments did not clear these findings and were discarded.
Expected-failure test annotations keep the probes visible. They do not satisfy release acceptance.

The owner deferred VoiceOver listening after needing help to restore phone controls.
Apple's runtime catalog does not offer the requested iOS18.0 runtime. Compilation does not replace runtime acceptance.
Local Files and app-owned recovery pass. Third-party provider accounts were not accessed.
The owner explicitly continued submission after these limits were reported. Keep them separate from verified upload and review status.
