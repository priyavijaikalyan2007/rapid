<!-- SPDX-FileCopyrightText: 2026 Outcrop Inc -->
<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- File GUID: 6448be74-e66f-42bd-8f12-b69fd2cd3eae -->
<!-- AGENT: Native post-release acceptance and local signed update preparation. -->

# Monoleaf 1.1 update preparation

The owner authorizes the next step after the issue audit: Mac/share checks and a signed local test candidate.
Use version 1.1.0 for this feature update. Preserve the owner's separate MonoMarkUITests scheme edit.
No upload, review submission, notarization or website publication is included in this step.

## Native acceptance

Use the existing --demo/--smoke-test fixtures and private reading-data stores.
System Events reports UI scripting enabled. Target the task-owned process by PID, not the shared app name.
Check window resizing, sidebar reachability, font groups, actual multiline input and modified Return,
quick annotation controls/shortcuts, remote controls, and the shared-URL handoff.
Record grounded native trees, screenshots when available, scripted actions and assertions under temporary paths.
Use existing signed app-owned review/artifact/lifecycle/presentation suites on the resulting candidate.
Do not read personal documents, notes, clipboard contents or unrelated app windows.
Use synthetic files for Finder/permission checks. Leave real default associations unchanged unless an explicit
reversible test can preserve and restore every affected setting. Otherwise retain that acceptance item.

## Files and interfaces

No pattern required. Retain the native views, resource proxy and existing build/release interfaces.
If a check reproduces an app defect, record it, write a failing regression, then make the smallest repair.
Only change affected Swift/renderer files after that regression. Record added paths here before implementation.

Modify apple/MonoMark.xcodeproj/project.pbxproj to set the four app configurations to 1.1.0.
Inspect build settings before the edit. Verify both app products through actual built bundle metadata.
Update test/test_monomark_release.py for the selected 1.1 version and both platform listings before changing release metadata.
Run those expectations red, then align renderer/package.json and renderer/package-lock.json with the app version.
Update AppStore/README.md, AppStore/metadata.json, AppStore/REVIEW.md and AppStore/STORE-ANSWERS.md where current drafts need
1.1 wording or remote-content behavior. Preserve historical artifact/submission evidence.
Update README.md, specs/monoleaf.status.md, specs/monoleaf.issues.json, specs/monoleaf.issue-audit.md/json, CONVERSATION.md,
agentknowledge/history.jsonl and CHANGELOG.md with actual actions and results.
Add specs/monoleaf.update11-native.json for the scoped native checks.
Add specs/monoleaf.update11-candidate.json for artifact identity and remaining acceptance.

## Signed local artifacts

Commit verified source before archive preparation. Use a clean isolated Git worktree so the owner's scheme
edit stays untouched. Reuse locked dependencies only after checking their lockfile/version identity.
Run archive-app-store and archive-mobile-app-store with the configured Outcrop team. They export locally.
Verify version/build/source, icons/resources, encryption declaration, signatures, profiles, symbols and architectures.
Prepare a Developer ID export for local Mac checks without uploading it for notarization.
Use existing Keychain/Xcode credentials. Do not change Keychain access controls or system security settings.
Keep account/key authorization failures separate from application-test failures.
