<!-- SPDX-FileCopyrightText: 2026 Outcrop Inc -->
<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- File GUID: 6212aed3-8c22-4bfb-9a3a-d3f78110eed2 -->
<!-- AGENT: Platform release handoffs, account prerequisites, and local archive/export instructions. -->

# Monoleaf 1.1.3 App Review

On 31 December 2026, App Store Connect showed Waiting for Review for Mac and Ready for Distribution for iPhone and iPad.
The Mac version requires manual release after approval. See the [submission record](../../../specs/monoleaf.submission240.json).

Build 240 includes the [workspace fix](https://github.com/priyavijaikalyan2007/rapid/issues/171) tested on Mac in build 239.
Use the [listing](metadata.json) and [review notes](REVIEW.md) for both platforms.
Track upload, review and manual release under [#172](https://github.com/priyavijaikalyan2007/rapid/issues/172).

## Monoleaf 1.1.2 App Review

On 24 December 2026, App Store Connect showed Waiting for Review for macOS and universal iOS.
Both submissions use build 238 and manual release. See the [submission record](../../../specs/monoleaf.submission238.json).

Build 238 includes the [comment fix](https://github.com/priyavijaikalyan2007/rapid/issues/169) tested on Mac in build 237.
Use the existing macOS and iOS records. The iOS build covers iPhone and iPad.
See [release tracking](https://github.com/priyavijaikalyan2007/rapid/issues/170) for progress.


## Monoleaf 1.1.1 published release

On 21 December 2026, the owner confirmed that Monoleaf 1.1.1 build 236 is live on the App Store.
See the [publication record](../../../specs/monoleaf.publication111.json) and [closed issue #168](https://github.com/priyavijaikalyan2007/rapid/issues/168#issuecomment-7919576389).

On 20 December 2026, Apple accepted build 236 for review on macOS and iOS, including iPadOS.
Both submissions used manual release.
See [the submission record](../../../specs/monoleaf.submission236.json) and [App Review](https://appstoreconnect.apple.com/apps/6837811940/distribution/reviewsubmissions).

## Monoleaf 1.1.0 published release

On 13 December 2026, the owner confirmed distribution of Monoleaf 1.1.0 for Mac, iPhone and iPad.
Apple listed version 1.1.0 as free from Outcrop Inc. The previously
verified replacement submissions used build 216. Public lookup reports the marketing version, not
the installed binary build. The universal iOS app covers iPhone and iPad. See
specs/monoleaf.publication110.json for public release and deployed website evidence.
Historical submission statuses remain in specs/monoleaf.replace204.json. Direct download remains #65.

Build 216 uses clean product source fe6a14e. Source checks pass 266 Core tests, 204 renderer tests,
four native builds and the bundled-runtime audit. Exact signed Mac review, lifecycle, artifact,
presentation and separate-process settings checks pass. Both distribution packages pass signatures,
source/version, architecture and symbol checks. The exported IPA has the correct distribution profile.

Complete mobile regression runs execute 61 cases per simulator class. Initial unexpected failures were
test-selector and visibility defects. Equivalent retests pass after test-only repairs in 786a58a.
Known expected failures and skips remain explicit in the receipt. Release Files/Notes checks pass two
cases on each simulator. Physical iPhone and iPad each pass four signed Debug cases from the same source.
These physical tests do not establish execution of the Store-signed IPA. Existing hardware, accessibility,
provider and reference-machine limits remain separate.

Both uploads succeed through Xcode Organizer after the command-line uploader rejects account access.
Both replacement attachments and manual release settings are verified before submission. Existing
validated screenshots remain accurate for default reading and are retained. Current216 Mac and mobile
Release captures are inspected separately. Neither the owner-installed Mac app nor system security
settings changed. This build is not notarized for direct download.

Mac test ZIP: local/release-artifacts/monoleaf/ReleaseCandidate/1.1.0-216/Mac/Monoleaf-1.1.0-216-macOS-test.zip.
Mac Store package: Mac/AppStore/Monoleaf.pkg. Mobile Store package: Mobile/AppStore/Monoleaf.ipa.
All package paths are relative to local/release-artifacts/monoleaf/ReleaseCandidate/1.1.0-216.

## Historical candidates and submission evidence

The previous local Mac test build is 1.1.0 build 214 from clean source c6c4042. It adds rendered,
scrollable and resizable Markdown previews and app-wide saved size controls. The signed universal
Mac app passes preview review and two-process settings checks. Original/extracted signatures, ZIP
integrity, source stamp, architectures and debug symbols match. This build is not notarized or uploaded.
The optional signed screenshot output was blocked by the sandbox. That attempt is preserved separately.
The signed review passed without that optional output. The inspected unsigned source capture is labeled.
Mac test ZIP: local/release-artifacts/monoleaf/ReleaseCandidate/1.1.0-214/Mac/Monoleaf-1.1.0-214-macOS-test.zip.
Receipt: specs/monoleaf.hover-preview-candidate214.json. No new mobile archive was prepared for this fix.
The mobile renderer and native code compile, and iPhone/iPad simulator preferences pass relaunch checks.
Existing Store submissions and prior acceptance gates remain separate.

The previous two-platform local replacement candidate is 1.1.0 build 212 from clean source a4da674. It includes About
routing, complete exported reading-data boxes, optional section gutter numbers, saved export choices
and stale-tab write-permission recovery. Mac Developer ID, Mac App Store and iPhone/iPad App Store
exports pass signatures, archive integrity, embedded source, architectures, profile and symbols.
The distribution profile check applies to the exported IPA, not the archive's development profile.
Exact signed Mac review/export, artifact/copy and two-process settings pass. Signed lifecycle fails
while the desktop is locked. Its original report is preserved under Evidence/Attempts and remains
pending, not waived. The owner was asked to unlock. Existing filename-contrast145/provider/hardware
limits remain. Signed external access uses a separate QA identity and one approved synthetic file.
The ordinary installed app and submitted204 artifacts remain unchanged. Nothing new was uploaded.

Mac test ZIP: local/release-artifacts/monoleaf/ReleaseCandidate/1.1.0-212/Mac/Monoleaf-1.1.0-212-macOS-test.zip.
Mobile Store IPA: local/release-artifacts/monoleaf/ReleaseCandidate/1.1.0-212/Mobile/AppStore/Monoleaf.ipa.
Receipt: specs/monoleaf.reading-export-candidate212.json. The test ZIP is not notarized.

A Mac-only fix now routes About Monoleaf to Settings > About, matching Help. Local signed build 207
from clean source 6c5c502 passes all six information-menu regressions, full lifecycle, review/export,
artifact-copy and separate-process settings checks. Signatures, archive integrity, embedded source and
matching ARM/Intel symbols verify. It is not uploaded, submitted or notarized. Both build 204 submissions
remain unchanged. No mobile implementation change is required.
Test ZIP: local/release-artifacts/monoleaf/ReleaseCandidate/1.1.0-207/Mac/Monoleaf-1.1.0-207-macOS-test.zip.
Receipt: specs/monoleaf.about-settings-candidate207.json.

The new draft includes remote Markdown/raster images, independent remote-loading/offline controls, native reading fixes and annotation improvements.
Use metadata.json for both platform descriptions and What’s New. Use REVIEW.md for the review workflow.
Build 187 did not pass the owner's settings acceptance. Do not upload it.
The owner subsequently confirmed that the changed settings survive quit/relaunch. Issue 136 is closed.
Submitted build 204 uses clean source d1cef3b.
It also preserves approved export access when another tab writes a newer reading checkpoint.

Back and Forward now share a bounded per-tab history for section jumps and file changes. In-file
traversal restores the viewport without reopening. Linked tabs inherit independent origin trails.
Current-file export writes directly when permitted and retains explicit per-file write access after
success. If macOS needs new authorization, Allow Export selects the existing source without Save/overwrite.
Copies and sidecars keep destination selection. Remember Sidebar Layout includes preferred widths and
preserves them through temporary regular-width fallback or collapse.

254 Core/181 renderer tests, all four builds, source style and repository checks pass. Source navigation
acceptance includes nine native cases and two UI cases per phone/iPad simulator. The exact signed Mac app
passes review/export, artifact/copy and eleven separate-process settings/layout checks. Resumed exact signed
lifecycle and navigation checks pass. Presentation fails only known filename-contrast samples. Earlier
locked-desktop reports remain historical. Four new signed Mac captures and five current Release mobile
captures are inspected. Files/notes recovery passes on both Simulator classes.
Prior intermittent filename capture145 remains open. External Powerbox/provider authorization is distinct
from app-owned export fixtures and remains acceptance under24.

Implementation issues150/151/152 are closed independently of publication. Physical mobile acceptance was
not repeated. Both window position/size restoration controls remain opt-in.
Artifacts: local/release-artifacts/monoleaf/ReleaseCandidate/1.1.0-204.
Receipt: specs/monoleaf.navigation-export-candidate204.json.
Mac ZIP: Mac/Monoleaf-1.1.0-204-macOS-test.zip. It is not notarized.
iPhone/iPad IPA: Mobile/AppStore/Monoleaf.ipa.
Original/extracted signatures, installer signing, archive CRCs, symbols and embedded renderer source verify.
Both uploads and review submissions succeeded. No notarization, installed owner app replacement or
security-setting change occurred. Public 1.1.0 distribution awaits approval and manual release.
Earlier evidence remains historical.

<details>
<summary>Historical 1.0.0 preparation and artifact observations</summary>

This folder contains a draft listing, reviewer instructions, and synthetic review documents.
Use [the Mac listing handoff](MAC-LISTING.md) for the current App Store Connect fields and screenshot order.
The owner selected Free and confirmed Outcrop Inc as publisher for all repository applications.
The release target is version 1.0.0 for macOS 15 or later, on Apple silicon and Intel.
The bundle identifier remains `us.outcrop.MonoMark`. The secondary iPhone/iPad product is not part of this first submission.
The owner reports selecting macOS and iOS in App Store Connect on 22 November 2026.
Saved field values and name acceptance remain unverified by the assistant.

## Current local signed candidate

Monoleaf 1.0.0 build 111 uses clean source daed206bff0e. Its archive and both local signing exports pass.
The App Store installer signature and extracted payload verify. Names, version/build, bundle ID, source and encryption declarations agree.
Both Mac architectures and matching symbols verify. The Developer ID copy has sandbox entitlements, hardened runtime and a secure timestamp.
Exact signed review, lifecycle, artifact-copy and presentation checks pass.

Preserved build 111 exports are under local/release-artifacts/monoleaf/ReleaseCandidate/1.0.0-111, in AppStore and DeveloperID.
The owner reports Mac listing and screenshot completion. Build 111 uploaded successfully on 22 November 2026. Xcode reported that Apple began processing it.
The owner confirmed build attachment and App Review submission on 22 November 2026.
Remote status and icon display were not independently inspected. Apple approval and public release remain unconfirmed.
The signed screenshot helper cannot read the external fixtures through its sandbox. Final screenshot comparison remains pending.
See specs/monoleaf.release-candidate.json for evidence and remaining acceptance.

The Developer ID copy is not notarized. A separate authorized notarization upload is required before direct distribution.
Historical Monoleaf build 93 remains preserved under 1.0.0-93, with its record in specs/monoleaf.release-candidate-build93.json.
Its notarization does not cover build 111. The signed build 111 is installed for local testing. Reading-data paths remain stable, and private reading data was not inspected.

The uploaded record is https://appstoreconnect.apple.com/apps/6837811940/distribution.
The bundled AppIcon supplies the store icon. No separate icon upload is required.
See specs/monoleaf.app-store-upload111.json for the upload receipt.


</details>

## Create a local signed candidate

1. Run `./test.sh repository` from the repository root.
2. Run `./src/monoleaf/build.sh all`.
3. Commit the verified source changes.
4. Run `src/monoleaf/tools/archive-app-store --dry-run`.
5. Run `src/monoleaf/tools/archive-app-store`.

Use a clean checkout. The unrelated owner-edited UI-test scheme must remain separate.
The archive command reads the public team ID from config/apple-developer.env and uses Xcode's configured account.
It validates matching symbols and signatures, then exports locally. It has no upload action.
Set the version and build once in src/monoleaf/apple/Version.xcconfig for all Monoleaf targets.
Increase the shared build number before each new distribution build. A supplied BUILD_NUMBER must match.
For a new version, update both listings in metadata.json and both renderer manifests.
Run src/monoleaf/tools/check-version before archiving. Xcode repeats the check before signing each product.
Expected new archive: build/AppStore/Monoleaf-macOS.xcarchive. Expected installer: build/AppStore/Export.
Signing keys, account credentials, and provisioning profiles remain outside source.
The earlier Xcode account and agreement blockers are resolved.

## Store record and review

Use metadata.json, STORE-ANSWERS.md, and REVIEW.md. Proposed store answers are not entered in App Store Connect.
Use the restored record under Outcrop Inc with name Monoleaf, bundle ID us.outcrop.MonoMark and its existing SKU monomark-2026.
The owner selected Monoleaf after Apple rejected the previous name.

Version 1.1.3 uses both existing platforms in the same record.
Keep the existing macOS and iOS platforms. One iOS build supports iPhone and iPad.
Do not create another app or App Bundle for this update.

Apple requires the platform targets to share the bundle ID for universal purchase.
The mobile target uses us.outcrop.MonoMark and the Outcrop signing team. Its first store release is published. Remaining physical/provider coverage is separate in #24/#28/#89/#90.
Use [the mobile listing handoff](MOBILE-LISTING.md) for the separate iOS draft.
Run tools/archive-mobile-app-store from a clean checkout for a local iOS archive and export. The command does not upload.

Keep the price Free and release mode manual. Use Productivity and Utilities as the proposed categories.
Reuse CropPrint's authorized private review contact directly in App Store Connect. Keep contact details outside source.
Review the final privacy, age-rating, and export-compliance questions against the selected signed build.
Apple requires initial app-record creation through its website.

The canonical support and privacy pages now name Monoleaf. The owner approved publication on 22 November 2026.
Both live pages return HTTP 200 and contain the new name.
The app processes documents locally and has no native analytics, account system, or remote rendering service.
Bundled libraries retain their own notices. The current bundled-runtime audit reports zero known vulnerabilities.

## Screenshots and remaining acceptance

The selected build 154 has four inspected 2560 × 1600 RGB captures from the exact signed Mac app and synthetic documents.
Use its Mac/Screenshots manifest under the preserved release-artifact directory. The older Screenshots folder remains historical.
Phone and tablet reader/Notes captures also pass visual comparison on Release Simulator counterparts.
These Simulator checks do not establish physical execution of the signed iOS package.
The capture uses only the app's own window. It does not require general Screen Recording access.
The desktop must be unlocked for compositor captures. Native CUA and XCTest UI limitations remain separate.

Keep these gates open until executed:

- Far reading-position and offline/evicted provider recovery under #11.
- Physical mobile third-party provider export/recovery under #24. Mac write grants and downloaded Proton Drive recovery pass.
- Safari share-picker selection under #94. Direct Shortcuts action execution passes.
- VoiceOver, additional physical displays, Intel and minimum-macOS runtime under #28.
- Reference-machine resource budgets and calibrated energy under #14.

The owner has no second display or another supported Mac available. Those hardware checks remain unexecuted.
The current update covers both platforms. Keep unexecuted physical acceptance visible in #28.
Optional section numbering now uses a saved Reading layout gutter setting. It changes no source or heading IDs.
Use specs/monoleaf.manual-release-checks.md and GitHub release #65 to track the remaining work.
Notarization uploads, App Store uploads, review submission, and public distribution remain separate release actions.


## Self-contained screenshot capture

The Mac product bundles the two public store fixtures. The screenshot helper no longer needs an external file grant.
Run the chosen signed executable with --smoke-test - --store-screenshots --screenshots-base64.
The report contains four opaque 2560 by 1600 PNG images, encoded as base64 for local export through stdout.
The default report omits image bytes. Explicit --screenshots-input remains available for a separately granted fixture folder.
Use MONOLEAF_CAPTURE_APP with test/test_monoleaf_release.py to run the native PNG contract explicitly.
This uses only app-owned compositor windows and synthetic reading data. It does not expand filesystem or Screen Recording access.


## Launch drafts

[LinkedIn and Show HN drafts](LAUNCH-POSTS.md) explain the reading problem before the app.
They follow instructions/LANGUAGE.md and remain unpublished for owner editing.
