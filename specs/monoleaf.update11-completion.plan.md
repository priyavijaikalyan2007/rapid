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
   Leave Monoleaf as the Markdown default, as the owner explicitly approved. Preserve broad text and folder defaults.
   Do not change security or Keychain controls.
4. Create one named QA shortcut for the native share action. Use only a public Markdown URL.
5. Inspect font groups on phone and tablet through a focused XCTest acceptance case.
6. Make signed store screenshots self-contained through bundled public fixtures if the regression confirms
   the helper requires unreadable external input. Keep explicit external input support.
7. Run applicable tests, commit source, create replacement clean signed archives, verify exact artifacts,
   and update candidate/evidence records. Preserve build 151 and historical submission records.
8. Finish supported lifecycle/provider/accessibility checks. Keep unavailable hardware checks open and explicit.
9. Install verified signed build 154 through whole-bundle replacement. Preserve build 151 and existing reading data.
10. Use only the approved synthetic Proton Drive folder and file for native export and reopen checks.
    Keep cloud sync, offline eviction and physical mobile provider coverage separate.
11. Close the annotation parent after its selected child checks pass. Update current issue descriptions and evidence.

## Files

Add test/test_monomark_release.py expectations before resource or helper changes.
Modify apple/Mac/ReviewStoreScreenshots.swift to resolve bundled public fixtures when external input is absent.
Add an opt-in --screenshots-base64 report field so public captures can leave the sandbox through stdout,
without granting the automation host access to the app container. Verify real PNG payloads through an
opt-in native case in test/test_monomark_release.py before implementing that report option.
Modify apple/MonoMark.xcodeproj/project.pbxproj only for fixture resources and a focused mobile font test.
Add apple/MobileUITests/MobileFontUITests.swift for native grouping/selection on both device classes.
Inspect and, if the evidence confirms a harness race, update apple/MobileUITests/MobileToolbarUITests.swift
to wait for the native Notes editor to become enabled before reading/replacing its saved contents.
Use native Select All/Cut for replacement instead of cursor-dependent repeated delete keystrokes.
Keep exact pre-quit and post-reopen note assertions. Do not change production persistence without a reproduced defect.
Use existing AppStore/Fixtures/Welcome.md and Guide.md. Do not copy private documents.
Update AppStore/README.md, AppStore/MAC-LISTING.md, AppStore/MOBILE-LISTING.md, AppStore/STORE-ANSWERS.md,
AppStore/REVIEW.md and AppStore/metadata.json for the existing 1.1 update record and selected candidate.
Update README.md, CHANGELOG.md, CONVERSATION.md,
agentknowledge/history.jsonl, specs/monomark.status.md, specs/monomark.issues.json and current audit summaries.
Add specs/monoleaf.update11-completion.json for new evidence and remaining gates.
Preserve specs/monoleaf.update11-candidate.json as the build 151 snapshot. Add a new candidate receipt for
any replacement signed build after source changes. Keep private identities/Keychain credentials out of receipts.
