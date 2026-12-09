<!-- SPDX-FileCopyrightText: 2026 Outcrop Inc -->
<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- File GUID: a47a6c4d-e598-4bc7-b377-9245acd98035 -->
<!-- AGENT: Complete supported integration and release checks for the 1.1 update. -->

# Monoleaf remaining acceptance

The owner requests completion of the remaining work. Use native controls and synthetic fixtures.
Preserve the separate owner-edited MonoMarkUITests scheme. Commit and push verified changes.
No pattern required. Keep existing native adapters and release interfaces.

## Checks

1. Preserve installed build111 under ignored local/release-artifacts before updating the idle app for testing.
2. Verify Finder Services for synthetic files and folders through the actual Finder UI.
3. Record exact existing Markdown handlers and broad text/folder defaults before testing default selection.
   Restore every changed association after the test. Do not change security or Keychain controls.
4. Create one named QA shortcut for the native share action. Use only a public Markdown URL.
5. Inspect font groups on phone and tablet through a focused XCTest acceptance case.
6. Make signed store screenshots self-contained through bundled public fixtures if the regression confirms
   the helper requires unreadable external input. Keep explicit external input support.
7. Run applicable tests, commit source, create replacement clean signed archives, verify exact artifacts,
   and update candidate/evidence records. Preserve build151 and historical submission records.
8. Finish supported lifecycle/provider/accessibility checks. Keep unavailable hardware checks open and explicit.

## Files

Add test/test_monomark_release.py expectations before resource or helper changes.
Modify apple/Mac/ReviewStoreScreenshots.swift to resolve bundled public fixtures when external input is absent.
Add an opt-in --screenshots-base64 report field so public captures can leave the sandbox through stdout,
without granting the automation host access to the app container. Verify real PNG payloads through an
opt-in native case in test/test_monomark_release.py before implementing that report option.
Modify apple/MonoMark.xcodeproj/project.pbxproj only for fixture resources and a focused mobile font test.
Add apple/MobileUITests/MobileFontUITests.swift for native grouping/selection on both device classes.
Use existing AppStore/Fixtures/Welcome.md and Guide.md. Do not copy private documents.
Update AppStore/README.md and affected draft handoff text, README.md, CHANGELOG.md, CONVERSATION.md,
agentknowledge/history.jsonl, specs/monomark.status.md, specs/monomark.issues.json and current audit summaries.
Add specs/monoleaf.update11-completion.json for new evidence and remaining gates.
Preserve specs/monoleaf.update11-candidate.json as the build151 snapshot. Add a new candidate receipt for
any replacement signed build after source changes. Keep private identities/Keychain credentials out of receipts.
