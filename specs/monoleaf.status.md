<!--
SPDX-FileCopyrightText: 2026 Outcrop Inc
SPDX-License-Identifier: GPL-3.0-or-later
Repository: rapid
File GUID: 59913417-3725-4ef1-8520-025a41a47ea1
Created: 2026
-->

<!-- AGENT: Records Monoleaf scope, progress, decisions, and verification limits. -->

# Monoleaf status

Updated on 31 December 2026.

## App Review for Monoleaf 1.1.3 — 31 December 2026

Apple confirmed the [Mac submission](https://appstoreconnect.apple.com/apps/6837811940/distribution/reviewsubmissions/details/e6e77a04-4220-4e01-9959-36283a241912) for build 240.
The Mac status is Waiting for Review. After approval, the owner must release the Mac version manually.
App Store Connect showed Ready for Distribution for iOS 1.1.3, which covers iPhone and iPad.
See the [submission record](monoleaf.submission240.json) for both dates and build identifiers.

## Monoleaf 1.1.3 build 240 — 29 December 2026

The owner tested build 239 on Mac and requested App Review for Mac, iPhone and iPad.
[Release #172](https://github.com/priyavijaikalyan2007/rapid/issues/172) tracks the update to the shared workspace reader.
App Store Connect showed 1.1.2 ready for distribution on both platforms.

The [candidate record](monoleaf.candidate240.json) identifies clean source d28bd2f, the package checksums and the results.
The signed Mac archive restored both workspaces after restart and reopened the second file on the Contents tab.
The first lifecycle run failed to select Start again. Two full reruns passed on the same archive.
The iPhone passed the relaunch and workspace picker checks. The iPad timed out before it opened the first test file.
Both iPad checks passed in isolation. The mobile tests used simulators and a separate Debug fixture.

## Workspace history after restart — 29 December 2026

[Bug #171](https://github.com/priyavijaikalyan2007/rapid/issues/171) affected the Workspaces menu and Start.
One saved document outside its folder caused the whole list to fail. Recent files use a separate store.
Monoleaf now keeps the folder, access bookmark and sidebar layout. It ignores the invalid document when the folder opens.
An unreadable record no longer hides other folders or shifts the next page in the Reading Library.
Loading the list leaves the database unchanged. New saves still require the document to belong to the folder.

Both new tests failed before the fix. All 286 Swift tests and 224 renderer tests passed after the fix.
The Mac relaunch check opened a second document, saved the Contents tab and added a stale record in a separate test database.
A new process listed both folders and reopened the second document on the Contents tab.
Unsigned Mac and mobile builds passed. The mobile checks covered compilation for simulators and devices.

The separate Mac test build 239 uses fix 371c9ed. Its local checkout d4255f3 changes only the build number.
The universal archive and extracted copy passed strict signature checks. Both use the Outcrop Inc Developer ID.
The extracted app passed the restart check. The first lifecycle run returned no report. The repeat passed.
The test app shares its reading data with the installed copy. Quit the installed app before testing.
The ZIP is in `local/release-artifacts/monoleaf/ReleaseCandidate/1.1.2-239/Mac/`.
Its SHA-256 is `2d897bcb92967afef03243d11e162a38dc32474d69ddc6d817cdf7330e4b7d18`.
The test build has no notarization ticket or App Store submission.

## App Review for 1.1.2 — 24 December 2026

App Store Connect confirmed [both submissions](monoleaf.submission238.json) for Monoleaf 1.1.2 build 238.
Both platforms show Waiting for Review. Each requires manual release after approval.
The listings retain four Mac, two iPhone and two iPad screenshots.

The owner verified the comment fix in Mac test build 237. [Issue #170](https://github.com/priyavijaikalyan2007/rapid/issues/170)
tracks build 238 for Mac, iPhone and iPad. Both apps and the Share extension use the shared version.
The listing drafts keep the existing free price and manual release. The review notes include a formatted list example.
Repository checks, 224 renderer tests, 284 Swift tests, source style and four unsigned builds passed.
The renderer runtime audit reported zero vulnerabilities. The public support and privacy pages returned HTTP 200.
Apple listed 1.1.1 from Outcrop Inc. Local preparation does not change the published release.

The [build 238 record](monoleaf.candidate238.json) lists the signed archives, local exports and checksums.
Both platforms use clean source 23f8b91. Both exports contain the same renderer scripts as Mac test build 237.
The Mac archive passed the comment, export, copy, settings, presentation and screenshot checks.
The first lifecycle run failed to select Start again. Three full reruns passed without code changes.
After Xcode setup, three annotation tests passed on each 26.5 simulator from clean source 23f8b91.
A fourth test used a separate Debug fixture with the formatted list from the App Review notes.
Both simulators restored all three comments after relaunch. The iPhone and iPad screenshots showed all three highlights.
These checks used simulators. Build 238 has no physical device results yet.

Apple processed [both uploads](monoleaf.upload238.json) on 24 December 2026.
The first Mac upload failed because Xcode packaged some files with root-only access.
The retry from the same archive succeeded with standard file permissions.
TestFlight showed Ready to Submit on both platforms. The owner requested submission without a separate TestFlight round.

## Signed Mac test build 237 — 23 December 2026

Monoleaf 1.1.1 build 237 includes the comment fix from 77f08456208a.
The clean local test checkout at 22ceaa2d7804 changes only the build number.
The app keeps the installed app's identity and reading data. Quit the installed app before testing.

The archive and extracted app passed strict signature checks. Both architectures matched their debug symbols.
The Outcrop Inc Developer ID signature includes an Apple timestamp, the sandbox and the hardened runtime.
The extracted app passed the Mac review, including consecutive comments, reload, navigation and export locations.
The test used synthetic files. The installed copy and App Store release remain unchanged.

The app and review results are in `local/release-artifacts/monoleaf/ReleaseCandidate/1.1.1-237/Mac/`.
The SHA-256 of `Monoleaf-1.1.1-237-macOS-test.zip` is `ad4ca654b158e2797b08ebeea898218ddb28faf044acb6cfe708179d6b320817`.
This local test build was neither notarized nor uploaded.

## Consecutive comments — 22 December 2026

[Bug #169](https://github.com/priyavijaikalyan2007/rapid/issues/169) followed the 1.1.1 release.
In a test document, the first highlight appeared but the next two disappeared in a formatted list.
The reader omitted spaces between formatted words and included layout newlines before nested items.
The selection and the document index now use the same text. The sidebar warns only about confirmed failures.
An offscreen passage can stay attached while the reader displays another part of the file.

For older list comments, recovery requires one exact quotation in the original list and source line range.
Only spaces and line breaks can differ in the surrounding text. Recovery leaves the saved quotation and Markdown intact.
The app still leaves ambiguous and deleted passages unresolved.

Mac WebKit verified three comments, including one on a formatted list and one on a distant paragraph.
The test checked the highlights, reload, navigation, export lines 1, 3 and 201, and unchanged Markdown.
The repository checks, source style, 224 renderer tests, 284 Swift tests and unsigned Mac and mobile builds passed.
The Mac, simulator and iOS device builds contained the same renderer scripts.
Xcode reported an outdated CoreSimulator installation. Mobile runtime behavior and the owner's file remain unverified.
The App Store version has not changed.

## App Store release — 21 December 2026

On 21 December 2026, the owner confirmed that Monoleaf 1.1.1 build 236 is live on the App Store.
[Issue #168](https://github.com/priyavijaikalyan2007/rapid/issues/168#issuecomment-7919576389) closed as completed.
See the [publication record](monoleaf.publication111.json) for the public version and verification limits.

## App Store submission — 20 December 2026

The owner authorized submission for Mac, iPhone and iPad. Both platform submissions used 1.1.1 build 236 from clean source c9d51adf8606.
Apple listed both submissions as Waiting for Review. Both used manual release.
The iOS upload reported an analyzer warning. A separate Xcode Organizer validation passed all checks.
See [the submission record](monoleaf.submission236.json) for evidence and limits. Earlier holds describe prior decisions.

## Document selection — 20 December 2026

For #167, a Mac WebKit window reproduced selection shading over both margins and generated labels.
The screen layout stacks blocks and pages independently. It preserves measured heights and the existing print layout.
WebKit excludes the generated labels and artifact controls from native selection.
The app still uses original source positions for annotations and copy.

Synthetic tests selected text across paragraphs and a list in both directions. They covered Pageless and Pages views.
The unselected and selected WebKit images had identical margins and gutters. The gap between pages also stayed unchanged.
The Mac review verified native heading selection, long selections, partial and full copy, and unchanged Markdown.
All 217 renderer and 284 Swift tests passed. Repository checks, source style and Mac and mobile builds passed.
The Mac app, simulator and device apps, and their Share extensions reported 1.1.1 build 236.
Physical devices were not tested for this change. App Review remains on hold.

## Signed Mac build 1.1.1 (236) — 20 December 2026

Clean source c9d51adf8606 produced the universal Mac app. The Outcrop Inc Developer ID signature includes an Apple timestamp.
The archived and extracted apps passed strict signature verification. Both architectures matched their debug symbols.
The extracted app matched the archive and passed the Mac review, including native selection, copying and annotation recovery.

The app, ZIP and synthetic WebKit comparisons are in local/release-artifacts/monoleaf/ReleaseCandidate/1.1.1-236/Mac.
The SHA-256 of Monoleaf-1.1.1-236-macOS.zip is `a0937458567c98b8885246b6b2a215f0d3782205be9f49bb5b236be455cdc5d1`.
No installation, notarization, upload or submission occurred.

## Corrected local Mac build 1.1.1 (235) — 19 December 2026

Clean source 44f0123d9d5b includes the shared release settings and the Reading Library message fix.
The regular us.outcrop.MonoMark app uses the Outcrop Inc Developer ID, Apple timestamp, sandbox and hardened runtime.
The archive and extracted app passed strict signature checks. Intel and Apple silicon symbols matched the executable.
The ZIP passed its integrity check. The extracted app matched the archive and passed the synthetic Mac review.
The review confirmed heading placement, the original number after replacement, and unchanged Markdown source.

The app and Monoleaf-1.1.1-235-macOS.zip are in local/release-artifacts/monoleaf/ReleaseCandidate/1.1.1-235/Mac.
The ZIP SHA-256 is `734119058c260a3a7d76d29a1cc895e03a5cbe21299891e9ffcf5c819af504ee`.
This candidate supersedes the local 1.1.0 build 235. No installation, notarization, upload or App Review submission occurred.

## Reading Library startup failure — 19 December 2026

For #166, the library retains the startup error when storage cannot open.
It hides Retry when a query cannot reopen the store. It shows empty results only after a successful query.
The existing protection against conflicting folders remains in place. The app never chooses between two collections automatically.
The synthetic test recreates the legacy folder, checks that startup stops, then sets that folder aside.
It verifies that the current history, notes and annotations remain accessible and the backup retains its history.
The full repository suite passed, including 284 native Monoleaf tests. The style checks and all Monoleaf builds passed.

## Shared version for all Monoleaf products — 19 December 2026

For #165, the mobile sharing patch and the heading controls now share version 1.1.1 build 235.
Version.xcconfig controls both Debug and Release. Increase the shared build number once for each new distribution build.
The archive scripts reject conflicting inputs. An unsigned Xcode build using version 9.9.99 stopped in the version check.
The full repository suite, source style checks and all Monoleaf builds passed. Native tests passed 282 cases and renderer tests passed 215.
The built Mac app, iOS simulator and device apps, and both Share extensions reported 1.1.1 build 235.
These local checks do not establish Store validation. Submission remains on hold.

## Local Mac build 235 — 19 December 2026

The owner requested a regular signed Mac build for local use. A separate clean checkout of 08d9784aed1a produced Monoleaf 1.1.0 build 235.
The app retains the us.outcrop.MonoMark identifier, sandbox and hardened runtime.
The Outcrop Inc Developer ID signature carries an Apple timestamp. The archive and extracted app passed strict signature checks.
Both Apple silicon and Intel symbol identifiers match. The ZIP passed its integrity check.
The extracted app passed the Mac review on Apple silicon, including heading styles, gutter placement and annotation export.
The test kept the original heading, quotation and source hash. The installed app remained at build 216.

The app and Monoleaf-1.1.0-235-macOS.zip are under local/release-artifacts/monoleaf/ReleaseCandidate/1.1.0-235/Mac.
The ZIP SHA-256 is `035f6a0e0bff75c324031001fd90ce25516663dbfeb00b288dedba1f822db145`.
This local build was neither notarized nor submitted. The App Review hold remains in effect.

## Physical iPhone placement verification — 18 December 2026

The iPhone 12 mini ran Monoleaf QA 1.1.1 build 232 for #164. Two authentication attempts ended before any test ran.
After the owner unlocked the phone, all three checks passed together in 173.450 seconds with zero failures.
The QA copy used the placement code from 9efd309. Commit 540da3e changed only the iPad verification record.
The iPhone screenshots show A, A.I and A.I.1 in the heading styles. The title stays unnumbered.
Contents and the preview align nested numbers to the left. The saved Gutter choice survived relaunch.
The preview shortens the sixth decimal label with an ellipsis. Xcode also logged the UIKit toolbar warning seen on simulators.
Both physical devices passed the placement checks. App Review remains on hold.

## Section number placement — 18 December 2026

Issue #163 follows the iPad review of #162. Automatic numbering stays off until the reader enables it.
New settings and older settings without a placement use Inline. Saved Gutter choices remain in effect.
The reader and Contents align optional gutter labels to the left. Source line numbers keep their existing alignment.
The settings preview uses the same row layout as Contents. The decimal gutter includes the section sign.

The regression tests reproduced the old default, missing preview sign and right alignment before the fix.
All 282 Swift tests and 215 renderer tests passed. All four unsigned Apple builds passed.
The Mac WebKit review compared the inline number and heading position, font family, size, weight and color.
It also checked gutter alignment, highlight recovery, the original quotation and unchanged Markdown during export.

Xcode needed the simulator identifiers to select iOS 26.5. The picker exposed its selection in the label.
The preview exposed a combined accessibility row. The UI tests now check both controls as iOS presents them.
All six checks passed across the iPad Pro and iPhone 12 mini simulators. Screenshots show inline headings and left-aligned labels.
Both simulators retained Gutter after relaunch. Xcode logged a UIKit toolbar warning during the tests.
The repository and source style checks passed. One repository Python test was skipped.

The separate physical iPad QA project initially lacked a link to the generated renderer.
After correcting the link, Xcode timed out twice while enabling UI automation. Neither attempt started a test.
The owner requested another run on the iPad Air. Monoleaf QA 1.1.1 build 232 used the placement changes from 9efd309.
The separate QA app used a sample document. The renderer stamp included the unrelated local test scheme edit.
The first run timed out opening the sample. Xcode then lost the switch position during orientation changes.
The default placement, saved Gutter choice and preview test passed on that run.
The unchanged retry passed all three tests together in 240.615 seconds.
The iPad captures show inline A, A.I and A.I.1 in the heading styles. Decimal labels share a left edge in each gutter.
In the reader, gutter labels sit slightly above the heading text. Xcode clipped the right side of the landscape captures.
App Review remains on hold. The uploaded build 225 predates these changes.

## Display-only section numbering — 18 December 2026

Issue #162 adds independent controls to hide existing numbers and generate new numbers in Reading layout.
The reader and Contents use the same local rules. The worker checks heading sequences and explicit prefixes.
Custom detection accepts literal patterns such as [Part {n}]. Some ambiguous headings retain their original text.
Six presets and a custom scheme cover six heading levels. Appendices can use a separate counter.
Generated labels stay outside quotation text. Hidden prefixes retain their original positions for highlight recovery.

Monoleaf passed 280 Swift tests and 214 renderer tests. All four unsigned build destinations passed.
The Mac WebKit review test replaced the highlighted heading 3. Three forms with A Three forms.
The export retained the original heading, quotation and section path. The source hash and bytes remained unchanged.
The test restored the original highlight without reopening the document.

On the first simulator run, three of six checks could not find switches after the form changed.
Placing both switches above their dependent controls kept them visible. All six checks passed on the rerun.
Each simulator tested mixed numbering, Contents navigation and persistence across launches.
A renderer test left a delayed selection callback after teardown. The test now clears the document before disposal.

The physical iPad Air ran the three numbering checks in signed Monoleaf QA 1.1.1 build 231.
The test copy used source 79681ef and separate app, extension and App Group identifiers.
The renderer stamp included the dirty flag from an unrelated local Mac test scheme. The renderer sources matched the commit.
The first build could not find the license in the temporary project. Using the normal renderer path fixed the build.
The first automation session timed out before testing. After retry, mixed numbering and persistence passed.
The navigation test timed out waiting for the sample heading. The unchanged suite then passed all three tests in 192 seconds.
Contents displayed C for 9. Authored and A.I for Details. The title stayed unnumbered.
The iPad check used a synthetic document. The original-number export check ran on Mac.
The later build 232 results above cover the physical iPhone.
The earlier physical sharing checks and uploaded build 225 predate numbering changes. App Review remains on hold.
No new archive, upload, submission or release occurred.

## Signed mobile candidate 225 — 17 December 2026

Clean source d11ad263230b produced version 1.1.1 build 225. The command-line archive passed.
The command-line export lacked account access and current profiles. Xcode Organizer exported the same archive locally.
Both distribution profiles include the production App Group. Both signatures and symbol identifiers verified.
The package passed the ZIP integrity, source and version checks. See specs/monoleaf.mobile-release-candidate225.json.

An unsigned simulator run passed Files but failed to dismiss Add to Monoleaf after confirmation on both devices.
Use CODE_SIGNING_ALLOWED=YES and TEST_RUNNER_MONOLEAF_LIVE_SHARE=1 for the live Share tests.
The signed simulator rerun passed Safari and Files on both iOS 26.5 simulators. No default was changed.
Xcode could not find simctl during diagnostic collection after the tests. All four test cases reported success.
Both physical devices ran signed Debug build 224 under separate identifiers. Neither ran the Store package.

On the iPhone 12 mini, the first Safari test expanded the action list instead of the app list.
The revised local test scrolled the app row twice and selected Monoleaf QA on iOS 26.6.1.
After Add to Monoleaf, the reader displayed GitHub Markup and kept First.md open.
This test used the GitHub file page directly and signed QA build 224. It did not run the Store package.

Files also passed on the physical iPhone. Earlier attempts timed out at the Guide.md menu.
The owner tapped Get Info. Files showed Monoleaf as the current app under Always Open With.
Tapping the center of the row left the picker closed. The local testCurrentGuideChooser tapped the right edge.
The picker listed separate buttons for Monoleaf and Monoleaf QA. The test left the current default unchanged.

On the iPad Air, Safari sharing passed on iPadOS 26.4.2. The reader showed GitHub Markup and kept both tabs open.
The first Files checks timed out or saw the folder view. The owner opened Always Open With for Guide.md.
The owner and a focused test confirmed both Monoleaf entries. The test left the default unchanged.

Xcode Organizer confirmed validation and upload of iOS build 225. Apple processing remains unverified.
The owner paused submission to include another feature. The new version form was canceled before creation.
No App Review submission or public release occurred. Use a new build number for the next archive.

## Mobile patch 1.1.1 — 16 December 2026

App Store Connect lists iOS 1.1.0 build 216 as Ready for Distribution. The connected iPhone had that build.
The iOS 1.1.1 candidate changes both mobile targets. The Mac and renderer remain at 1.1.0.
The mobile version test failed on the old settings and passed after the change.
Repository checks and the Monoleaf all command passed, including 277 core tests and 204 renderer tests.

Xcode created development profiles for the app and Share extension with the same App Group.
The separate Monoleaf QA build uses distinct identifiers and a separate group to preserve the installed app.
The command line reported no accounts. The Xcode app recognized the team and provisioned both pairs.
The iPhone was locked before the initial test launch. Xcode later listed both physical devices as unavailable.
Device acceptance, distribution signing and submission remain open. See the simulator evidence below.

## Mobile sharing — 15 December 2026

The development build adds Monoleaf to the Share app row for iPhone and iPad.
Open a public GitHub Markdown file page or direct Markdown link. Choose Share > Monoleaf > Add to Monoleaf.
Switch to Monoleaf to open the document. The extension also accepts one UTF-8 Markdown file up to 16 MiB.
The optional Shortcuts action in #94 still supports foreground launch. Files controls saved file defaults.

The app and extension use the App Group `group.us.outcrop.MonoMark`.
Before release, verify provisioning for the existing app and `us.outcrop.MonoMark.Share`.
Check the signed builds on physical iPhone and iPad, including a cold launch, file providers, and iPad multitasking.
No device provisioning or App Store operation is part of this change.

The initial registration tests failed before implementation. All 11 new core tests now pass.
The Monoleaf all command passed 277 core tests, 204 renderer tests, and four unsigned builds.
Repository checks passed with one Python skip. Website tests passed separately.
The full repository command stopped twice in ComposureModelsTests when the test process exited on signal 5.

The live Safari test shared a public GitHub file page on iOS 26.5 iPhone 12 mini and iPad Pro 13-inch simulators.
The reader displayed GitHub Markup and retained the existing First.md tab. One earlier iPad run timed out
before the heading appeared. Subsequent runs passed. The cause of that timeout remains unknown.
The final run passed both Safari and Files on each simulator. Files showed Monoleaf under Always Open With
for Guide.md. No default was changed. Earlier checks depended on Files search or missed the combined app label.
The final test browses the sample folder directly and checks the current app before opening the menu.
Use TEST_RUNNER_MONOLEAF_LIVE_SHARE=1 for the opt-in tests in LiveRemoteMarkdownUITests.
The separate live URL form test skipped because its own environment variable was absent.

## Published 1.1 and launch material

The owner confirms approval/distribution on 13 December 2026. Apple's current lookup reports 1.1.0,
Outcrop Inc and Free. Both previously verified replacement submissions used build 216. Public lookup does
not expose the installed binary build number. Close completed App Store release #107 independently
of direct-download #65 and incomplete acceptance. The live website now documents optional remote
loading, offline caching, previews, Contents numbering and export choices. All three platform links
remain present. Editable LinkedIn and Show HN drafts remain unpublished in AppStore/LAUNCH-POSTS.md.
See [the publication record](monoleaf.publication110.json). The older submission snapshot follows.

## Build 216 submission snapshot — 12 December 2026

Monoleaf 1.1.0 build216 from frozen product source fe6a14e is submitted for macOS and universal iOS.
Both versions show Waiting for Review. Both prior204 submissions show Removed. Manual public release
is selected on both platforms. Listings and review notes include the current preview, Contents gutter
and export behavior. Existing validated default-reading screenshots remain accurate and are retained.

Signed Mac suites, source266Core/204renderer/fourbuilds, runtime audit, release package verification,
Release simulator Files/Notes and physical mobile checks pass. Initial complete-suite test failures
are retained and have successful equivalent retests after test-only repairs. Known expected failures,
skips and separate hardware/provider/accessibility/resource coverage limits remain explicit. See
[the replacement receipt](monoleaf.replace204.json) for exact results, build IDs and submission links.
Apple approval and public release remain pending. No notarization or owner-app replacement occurred.

## Local reading/export test build 212

Clean sourcea4da674 produces signed Mac and universal iPhone/iPad1.1.0 build212 artifacts. Original and
extracted signatures, ZIP/IPA integrity, Mac installer, distribution profile, symbols, architectures
and embedded source verify. Exact signed review/export, artifact/copy and two-process settings pass.
Window lifecycle fails while the desktop is locked. Preserve the attempt, record the read-only lock
flag and request unlock. This check is pending, not passed or waived. Existing hardware/provider/
accessibility and filename-contrast145 gates remain separate. No owner app replacement, notarization,
upload or submission replacement occurred. See [the receipt](monoleaf.reading-export-candidate212.json).

## Retained current-file export access

Current-file export now consults the latest durable write grant when the active tab has stale metadata.
The actual sandboxed QA reader reproduces Cocoa513 before the fix, then reuses the grant afterward.
Two approved writes, the stale-tab case and two fresh-process writes pass while cleanup remains Ask.
A fresh read-only control denies writes before approved access is applied. The QA app uses a separate
bundle identity and one synthetic external file. 263 Core/195 renderer tests, four builds and regular
native review/export pass. Source style/repository pass. First approval can still be necessary. Cloud
providers and canonical external Powerbox acceptance remain under24. See [evidence](monoleaf.export-access.json).

## Remembered export choices

The export dialog now remembers content, metadata, placement and destination in reader preferences.
Opening or cancelling the dialog writes no Markdown. Quick current-file/copy menu commands use those
choices. Cleanup remains separate, and mobile maps an unavailable Mac write-back choice to a copy.
263 Core/195 renderer tests, four builds, native review/export, two-process preferences and one actual
export-dialog restart test on each phone/iPad Simulator pass. Partial/legacy records and future enum
values preserve safe defaults and other reader settings. Source style/repository checks pass. File
authorization155 remains separate. See [the evidence](monoleaf.export-choices.json).

## Optional section gutter numbers

Settings > Reading layout now offers automatic section numbers, independently of source-line labels.
The Markdown, heading text, copied text and links stay unchanged. A sole document title is unnumbered.
Skipped levels compress, and authored numbers are not duplicated. Generated reading-data headings do
not count. 259 Core/195 renderer tests, four builds, native WebKit placement/copy checks and two-process
settings pass. Two Settings tests pass on each phone/iPad Simulator, including fractional export borders
and color recovery. Initial temporary Release fixture, runner preflight and test gesture/type failures
remain recorded. See [the evidence](monoleaf.section-numbering.json). Confirmed export bugs155/156 follow.

## Exported reading-data boxes

Each annotation and notes entry now exports as one portable Markdown blockquote. Monoleaf applies a
complete border and background in inline and end-section layouts. Settings > Annotations saves border
width and separate light/dark annotation/notes colors. Reader contrast safeguards include both surfaces.
258 Core/188 renderer tests, four builds and28real WebKit geometry checks pass. Two-process settings,
source style and repository checks pass. Native diagnostics caught and corrected the different inline
notes title. Re-export applies boxes to older output. Other viewers use their own quotation styles.
See [the evidence](monoleaf.export-boxes.json). Store submissions remain unchanged.

## About menu routing

About Monoleaf now selects Settings > About, matching Help. Both actions reuse an open Settings sheet.
Without a reader window, either action creates a Start window. Five About regressions fail before the
fix and pass afterward. Help remains green. All six native checks, the full lifecycle suite, 254 Core
tests, 181 renderer tests, four Apple builds, source style and repository checks pass. Issue 153 records
the implementation. Clean signed Mac build 207 passes all six exact About/Help checks, full lifecycle,
review/export, artifact-copy and separate-process settings checks. Signatures, ZIP integrity, matching
ARM/Intel symbols and embedded source verify. Submitted build 204 remains unchanged.
See [source evidence](monoleaf.about-settings.json) and [build 207](monoleaf.about-settings-candidate207.json).

## App Store update 1.1.0 build 204

Both platform updates are submitted on 12 December 2026. Apple shows Waiting for Review for macOS and
universal iOS 1.1.0 build 204. The iOS build supports iPhone and iPad. Platform descriptions, reviewer
notes and nine current screenshots are saved. Existing private contact and Data Not Collected are retained.
Both versions use manual release. Approval and public 1.1.0 distribution remain pending under issue 107.
See [the submission receipt](monoleaf.update110-submission204.json) for both submission links and build IDs.

The owner confirms functional acceptance. Exact signed Mac lifecycle/navigation now passes. Presentation
still fails the known filename-contrast samples under issue 145. Four current signed Mac captures are
inspected. Release Simulator Files/notes recovery passes two tests per phone/tablet, plus one large-phone
capture test. UIKitToolbar runtime warnings are preserved. Physical mobile/TestFlight and existing
provider/hardware/accessibility limits remain separate. Upload account refresh, browser timeouts, shared-tab
interruptions and expired-session recovery are recorded without changing the submitted production source.

## Combined local test build 204

Clean sourced1cef3b includes the active-tab permission fix and signed Mac/iPhone/iPad artifacts. Original
and extracted signing, archive CRCs, installer, symbols and embedded source verify. Exact signed
review/export, artifact and eleven process checks pass. The desktop remains locked, so signed lifecycle
and presentation are not repeated. Their receipt entries remain pending, not passed. Build203's earlier
locked-desktop failures remain preserved. No owner app replacement or publication occurred.
See [the current receipt](monoleaf.navigation-export-candidate204.json).

## Combined local test build 203

Build203 is superseded by the later active-tab grant-preservation correction. Replacement packaging follows.

Clean source28f6007 exports signed Mac/iPhone/iPad artifacts. Original/extracted signing, archive CRCs,
installer, symbols and embedded renderer source verify. Exact signed review/export, artifact and eleven
separate-process checks pass. Exact lifecycle/presentation could not complete after the desktop locked.
Failures remain in Evidence/Attempts. Source navigation passed before lock. Signed UI acceptance remains
pending under28/65, alongside filename capture145 and external/provider authorization24. No owner app
replacement or publication occurred. See [the receipt](monoleaf.navigation-export-candidate203.json).

## Current-file export

Explicit current-file export writes directly when permitted. A denied Mac write now selects the existing
source through Allow Export, without Save/overwrite confirmation. Successful write-back retains an
optional per-file write bookmark for later exports. Ordinary reader/workspace grants remain read-only.
Copy and sidecar destination pickers remain unchanged. Source-hash/atomic-write and cleanup guards pass.
254 Core/181 renderer tests, four Apple builds, the full native review/export suite, source style and
repository checks pass. External sandbox Powerbox and third-party provider checks remain distinct under
issue 24. See [the evidence](monoleaf.current-file-export.json). No owner app replacement or publication.

## Unified reading navigation

Back and Forward now follow explicit section jumps and file changes in one bounded trail per tab.
Scrolling updates the current stop. In-file traversal preserves the renderer, anchor, offset and zoom.
Linked tabs inherit an independent trail. Failed opens preserve the existing history and renderer epoch.
Nine native navigation cases, two phone and two iPad UI cases, 248 Core/181 renderer tests and four builds
pass. Source style and repository checks pass. Issue 151 is complete independently of publication.
See [the evidence](monoleaf.navigation-history.json). Same-file export 152 is recorded above.

## Preferred sidebar widths

Remember Sidebar Layout now includes preferred left/right widths. Constrained windows temporarily use
regular widths or collapse without replacing preferred sizes or visibility. Wider windows restore them.
Native user drag notifications alone replace widths. Metadata remains compatible with old records.
Nine native width cases, workspace switching, eleven separate-process checks, two phone and two tablet
UI cases, 242 Core/179 renderer tests, four builds, style and repository checks pass. Signed packaging
is available as build 200. Signatures, symbols, integrity, embedded source, all signed lifecycle/width cases
and eleven signed separate-process checks pass. Resumed presentation fails only the light/dark filename
contrast checks in issue 145. Earlier locked-desktop timeouts remain in Evidence/Attempts. Issue 150's
implementation is closed. See [source evidence](monoleaf.sidebar-widths.json) and
[build 200](monoleaf.sidebar-widths-candidate200.json).

## Sidebar restoration

Both panes now restore open/closed state and selected tabs. Folder documents share a workspace layout.
Standalone files retain separate layouts. The app-wide Remember Sidebar Layout option defaults on.
Temporary compact navigation and inactive-tab dismissal preserve the saved layout. Native inspector
callbacks from an old document cannot replace the restored state. Optional metadata remains compatible
with old payloads and does not change source Markdown. Ten native sidebar cases, ten separate-process
checks, two phone and two tablet UI cases, 235 Core/179 renderer tests, four builds, style and repository
checks pass. Clean-source signed build 198 passes all four exact Mac suites, with signatures, archive
integrity, symbols and renderer source verified on both platforms. Issue 149 is closed. See
[the evidence](monoleaf.sidebar-restoration.json) and [signed build 198](monoleaf.sidebar-candidate198.json).
No physical mobile retest, owner app replacement, upload, notarization or submission occurred.

## Opt-in window restoration

The owner supersedes build 194's automatic restoration. Settings > Reading layout on Mac now offers
Restore Last Window Position and Restore Last Window Size. Both default off, even with an existing saved
frame. Size only centers saved dimensions on the main display. Position only maximizes on the remembered
display. Both on restore the saved frame within a current display. Preferences apply across documents.
Eight native window checks, nine checks across two processes, 227 Core/179 renderer tests, four builds,
source style and repository checks pass. Signed Mac build 196 passes all four exact native suites and the
separate-process checks. Its ZIP, signatures, symbols and embedded source verify. Evidence:
[window options](monoleaf.window-options.json) and [signed build 196](monoleaf.window-options-candidate196.json).
Issue 148 is closed. Nothing was uploaded, notarized or installed over the owner's app.

## Signed test build 194

Clean-source a5783b1 exports for Mac and iPhone/iPad verify. All four exact signed Mac suites pass,
including presentation on this run. Native table checks confirm 0.5/0/3 px widths, and eight checks across
two signed processes confirm settings, reading position and shown-window frame restoration.
Issue 145 remains open for the earlier intermittent filename screenshot failure. Its cause is unresolved.
Physical mobile acceptance and the other release gates remain pending. Nothing was uploaded, submitted,
notarized or installed over the owner's app. See [the build receipt](monoleaf.border-window-candidate194.json).

## Window placement complete

Regular Mac windows maximize only without a saved placement. Native frame persistence now restores the last
regular size and position, and recovers from unavailable displays. Presentation/full-screen/minimized states
are excluded. Five native checks and a shown-window round trip across separate processes pass. Evidence:
[window placement](monoleaf.window-placement.json). Source/component checks and signed build 194 pass. Issue 147 is closed.

## Owner settings acceptance and border correction

The owner confirms that the changed font, table-color, spacing and export-cleanup settings survive quit/relaunch.
Issue 136 is closed. The separate 0.5 px border problem was reproduced as an enhanced-contrast override.
Its correction passes actual WebKit, cascade and virtual-boundary checks under issue 146. Counts now stand
at 223 Core and 179 renderer tests, with four native builds and full native review passing. Window placement
is complete under closed issue 147. The intermittent filename screenshot gate in issue 145 remains open.

Earlier dated sections below retain the evidence and limits from each previous checkpoint.

## Settings test build 191

Signed build 191 from source e9f6313 is available for settings verification. The exact signed Mac app passes
all seven settings contracts and both separate-process phases. Three phone and three tablet UI relaunch
cases pass. Signatures, archive integrity, installer signing, symbols and renderer source verify.
The native review, lifecycle and artifact suites pass. The presentation suite remains failed for its light
and dark filename checks, tracked by issue 145. This is not a release-ready build. Owner acceptance of the
original settings report remains pending under issue 136. The exact reset context is still needed.
See [the test-build receipt](monoleaf.settings-relaunch-candidate191.json).

## Settings acceptance reopened

The owner reports that settings still reset in installed build 187. Issue 136 remains open.
Specific native regressions now reproduce and correct stale Start defaults, passive Settings dismissal
clobbering newer defaults, and skipped defaults when history cannot open. Full native review and a
separate-process writer/reader pass. Three phone and three tablet relaunch cases pass. Exact owner
reproduction context and replacement-build acceptance remain pending. Build 187 must not be uploaded.
See [settings relaunch evidence](monoleaf.settings-relaunch.json).

## Current checkpoint

PR [#135](https://github.com/priyavijaikalyan2007/rapid/pull/135) merged into main on 11 December 2026
as 5a087c42e30fadd0a9c3db936a7b35018a702f4c. All exact-head PR build and CodeQL checks passed.
The owner authorized direct commits and pushes to main for now.

The current signed local candidate remains 1.1.0 build 187 from source 9e910fe. Its receipt is
[monoleaf.reading-polish-candidate187.json](monoleaf.reading-polish-candidate187.json). The verified
checkpoint includes 223 Core tests, 178 renderer tests, four native builds and all four signed Mac suites.
No application code changed during this merge. Physical mobile acceptance, remaining provider/hardware
checks, refreshed store assets and upload remain pending. Default-branch security rescans must complete
before remaining alert verification closes. Earlier dated sections below retain historical evidence.

Monoleaf now has native Mac and iPhone/iPad projects under src/monoleaf.
The first implementation includes document tabs, Files/Contents/Links/History navigation, SQLite reading state,
local previews, per-document typography, a bounded worker-based renderer, complex Markdown, and single-display presentation.
Artifact controls copy source, CSV/TSV/pipe-separated data, or PNG renderings. Appearance offers System, Light, and Dark.
HTML comments are hidden outside literal code. Original Markdown remains unchanged by reading and copy operations.

## Verification

Native-core tests, renderer tests, repository checks, and unsigned active/universal Mac and mobile builds pass.
The Mac executable contains arm64 and x86_64. The initial app bundle is about 9.5 MiB on this host.
Real WebKit smoke evidence shows math, tables, and Mermaid, with 15 mounted blocks for a 16-block fixture.
The [native smoke evidence](monoleaf.smoke.json) now verifies dark rendering, artifact controls, and successful PNG output.
Visual inspection confirms that exported diagram labels and connector colors remain readable in dark mode.
The regression suite uses real Mermaid output and checks label text after sanitization.
The current renderer suite passes 71 tests, with 97.92% line coverage for loaded renderer modules.
The native core suite passes 90 tests, with 94.17% line coverage including the autosave controller.

The synthetic [indexing evidence](monoleaf.benchmark.json) records about 487 ms for 10 MiB on this 64 GiB development host.
The Node process RSS after that run was about 264 MB. This is not complete-app or reference-machine performance acceptance.
Inline token graphs are now discarded after each rendered block, reducing retained intermediate work.

The full repository run still fails in unchanged ComposureModelsTests with signal 5.
The MonoMark UI runner could not execute tests because unsigned startup was killed and ad hoc loading reported a Team ID mismatch.
The host's CoreSimulator service is older than the installed Xcode framework, so mobile launch is unverified despite successful compilation.
Physical devices, multiple physical displays, idle energy, and reference-machine acceptance remain unverified.

## Current limits and next stage

The [application guide](../src/monoleaf/README.md) records explicit source, object, image, and print limits.
Cross-viewport selection and very large single-table rendering need further acceptance work.
The reader/copy/appearance checkpoint is committed and pushed as b9677e7.
Annotation checkpoint 639ab63 is also committed and pushed. It adds a native right inspector for highlights, comments, and reading notes.
Annotations and notes use a separate versioned SQLite store with stale-update protection.
Coalesced note writes flush during normal document and application lifecycle changes.
Native smoke and manual UI checks confirm visible highlights, comments, note editing, and recovery from local storage.
The [annotation smoke evidence](monoleaf.annotations-smoke.json) records highlight restoration after viewport changes.
Direct controller tests cover rapid edits, conflicting windows, recovery, and edits that arrive during a close-time write.

Mac File > Export Notes and Annotations to This File reads current source under file coordination and writes atomically.
Repeated export replaces only one marked section. Tests cover malformed markers, fences, Unicode, and line endings.
Save and Command-S remain unassigned. Export a Copy preserves the original and is also available on mobile.
The signed sandbox write-grant path and physical mobile export remain acceptance checks.
Unmatched quotes receive a visible inspector notice. Reattachment after extensive external edits needs further acceptance work.

## UX refinements

All twelve requests from 14 November are implemented across commits 08ebf87, 2713f6a, and e40c5c6.
The reader now jumps to quoted annotation lines, marks active file rows, reveals folder ancestors, and provides copyable title paths.
Settings uses a horizontal action bar. C#, SQL, and Java use explicit language grammars and distinct token styling.
Annotation panels provide expansion, collapse, and search. New annotations expand automatically.
Notes support separate Unicode-aware search and contextual Mac Find commands.
Font menus include installed families. Native About and offline Help cover build details, reading data, recovery, and export.

Pages and Pageless share the bounded renderer. Paper choices are System, A4, US Letter, and US Legal.
The footer shows approximate current and total pages. Large blocks use expanded sheets rather than clipped content.
Paper selection persists per file and can become an application default. Printing keeps global printer settings unchanged.
Print completion restores the reading location, and document navigation dismisses stale link previews.

An isolated native Mac demo verified page boxes, page progress, paper controls, print-dialog opening,
file selection/revelation, language token colors, horizontal settings controls, installed fonts, About/Help,
annotation expansion, and contextual notes search. The user's existing document windows were left open.
A regression reproduces and prevents repeated remounts while deferred math changes height.
The large-layout test keeps at most 80 mounted blocks for a 10,000-block document.
Physical printer output, mobile interactions, and release performance remain acceptance checks.

## GitHub tracking

The [MonoMark epic](https://github.com/priyavijaikalyan2007/rapid/issues/1) contains nine features and thirty-six task or bug issues.
The [issue map](monoleaf.issues.json) records the hierarchy. Implementation and acceptance status remain distinct.
All twelve UX refinement issues are closed with implementation and test evidence.
The paper-layout feature #29 is closed. Palette customization is implemented and verified. Remaining platform acceptance stays open.


## Palette checkpoint on 15 November

Native Customize Colors provides independent Light and Dark palettes for all six heading levels,
captions, equations, block-quote text/background/borders, table text/background/header, and alternate rows/columns.
Eight named swatches and Default/Neutral/Ocean/Forest presets use bounded values and contrast validation.
Per-mode reset preserves the other mode. Existing per-file and application-default preferences retain choices.
The renderer accepts only known role names and six-digit RGB values. SVG author colors and syntax token roles remain separate.

Tests cover every swatch/surface combination, light/dark independence, hostile values, reset/presets,
preference recovery, native bridge appearance commands, and simulated operating-system appearance events.
All unsigned builds pass. Isolated Mac QA confirms editing a light heading, independent dark choices,
a Forest dark preset, readable math/tables/diagrams, native dark chrome, and source-view continuity.
Real operating-system appearance transitions and physical mobile interactions remain acceptance checks.


## Workspace checkpoint on 15 November

Feature #42 adds a persistent folder registry (#43), a native workspace switcher (#44), and explicit tab acceptance (#45).
The shared sidebar menu lists recent folders, marks the current workspace, and restores its last available document.
Existing tabs retain their own folder context. Empty workspaces clear prior content and show file-selection guidance.
Normal switching drains notes before the document changes. Granted folder/file scopes are deduplicated and released when unused.
Workspace records use an independent versioned SQLite database. A newer schema fails without destructive migration.
Stale writes cannot replace newer workspace metadata. Forgetting a workspace keeps source files and reading notes.

Core tests cover deduplication, independent connections, stale records, last documents, schema recovery, invalid paths,
missing/moved documents, note detachment, and per-file/default preference boundaries.
Renderer tests verify empty-workspace clearing and rejection of late messages from the previous worker.
Isolated Mac QA switched Alpha to Beta and back, resumed Alpha's second file, and recovered its note.
Two documents remained open in native tabs, with independent workspace and note context.
The empty-workspace test found and fixed a native editor that accepted unsaved text without a document.
The repeat check confirmed that the field rejects edits. New Tab and Close returned to the existing workspace correctly.
The [native regression smoke](monoleaf.workspaces-smoke.json) confirms note recovery, restored highlights, math, diagrams, and PNG output.
Physical mobile interactions and signed bookmark/provider recovery remain separate acceptance checks.


## Native PNG acceptance checkpoint

The [artifact smoke](monoleaf.artifacts-smoke.json) verifies equation, local-image, and diagram PNG output
through an isolated native pasteboard. It verifies copied pixels and positive dimensions, not only message delivery.
The local-image test reproduced a blank copy caused by capture before the cloned image decoded.
Image copying now waits for decoding, fails clearly after a deadline/error, and keeps source unchanged.
Document epochs prevent stale copy completion from clearing a newer document's copy overlay.
The native harness also verifies cancellation after document replacement and preserves the user's clipboard.
Visual inspection confirms readable equation output, exact red/blue test-image pixels, and authored diagram colors.
All unsigned builds, 89 Core tests, and 59 renderer tests pass. Native window-occlusion acceptance remains open under #17.


## Development package preparation

The offline bundle now includes the complete project LICENSE alongside third-party notices.
Each renderer rebuild cleans only its own generated output, so obsolete chunk hashes do not accumulate.
Output tests reproduce and prevent missing license files and stale generated assets.
The Mac bundle contains exactly 181 expected renderer files, with no missing or obsolete assets.
All unsigned platform builds, 89 Core tests, and 61 renderer tests pass.
The local Mac package remains an unsigned development build. Signing, notarization, and publishing are separate gates.


## Local Mac development package

[Package verification](monoleaf.package.json) records MonoMark 0.1.0 build 1 from committed source 32d0b475b442.
The ZIP is src/monoleaf/build/MonoMark-0.1.0-macOS-universal.zip and contains MonoMark.app.
It supports macOS 15 or later on Apple silicon and Intel. The archive is 3,964,290 bytes and passes ZIP integrity checks.
A SHA-256 checksum sits beside it. Runtime dependency audit reports zero known vulnerabilities on 15 November 2026.
Extract the ZIP and copy MonoMark.app to Applications for trial use outside the build directory.
The package has no distribution signing or notarization. Nothing was published or submitted.
Remaining acceptance includes large-document resource budgets, large tables/cross-viewport selection,
window occlusion during copy, broader lifecycle/provider/signed-export cases, and physical mobile/display checks.


## Reader review checkpoint on 16 November

Issues #47–#55 track the nine review items. Inline code now uses a separate monospace default and visible styling.
The native Document Location popover keeps a selectable path and Copy Path action available.
Plain file clicks reuse the current tab. Command-click and the context action open a new tab.
Native QA reproduced the modifier bug and confirmed two tabs after using the current event's modifier flags.

Heading selection omits structural whitespace. Legacy empty table anchors are ignored during decoration.
Marks cannot introduce anonymous table cells, tables retain one grid, and semantic navigation IDs are unique.
Known offscreen locations prevent exported quotations from stealing an original highlight.
Export labels highlighted text and comments separately, quotes only the highlighted text, and escapes literal annotation text.

Settings adds optional preserved source line breaks and a padded source-line gutter.
The gutter shows each block's starting line, with the source range on hover. It is excluded from annotations and print.
Front matter and hidden comments retain their original source-line offsets. Standard soft-break behavior remains the default.
Numbering remains author-controlled. Automatic subsection numbering is a proposal under #53.

The [review smoke](monoleaf.review-smoke.json) measures actual WebKit header/body column geometry before and after
an offscreen annotation jump. It verifies heading text, one saved anchor, unique IDs, monospace code, preserved preamble
lines, source numbering, and unchanged fixture source. Native QA confirms path clipboard round-trip and both settings.
All unsigned platforms compile. Renderer tests pass 71 cases at 97.92% line coverage. Core passes 90 tests at 94.17%.
Repository and source checks pass. Physical mobile execution and the native UI runner remain unverified.


## Reload, invocation, and source-reference checkpoint

Tasks #56–#58 add selectable auto-reload, manual Refresh, section/line export references, and a bundled Mac launcher.
The watcher observes the file and parent directory, coalesces bursts, rearms after replacement, and filters unrelated writes.
It uses event notifications rather than a polling timer. Core tests cover direct writes, replacements, filtering, and cancellation.

The launcher validates paths, supports dot/parent folders and multiple files, follows its installed symlink, and preserves spaces.
The native install action creates the link at a user-selected location. Native QA verifies the installed link, two-file tab opening,
and `monomark .` workspace opening. Existing tabs remain open. Manual mode retains content until Refresh.

Exports resolve saved quotations in bounded detached blocks. The visible viewport remains unchanged. Section paths and
one-based block source ranges accompany each resolved annotation. A native source-response SHA-256 stamp is carried through
the worker and checked against fresh coordinated source before writing. Tests verify stale source remains unchanged.
The [follow-on evidence](monoleaf.followon-smoke.json) verifies the real WebKit/native source-stamp contract and references.
Inline/selective exports (#59–#60) and optional implicit file/section links (#61–#62) remain in progress.

Checkpoint verification: 97 Core tests and 83 renderer tests pass, including an empty-document notes-export regression.
All unsigned platform builds, repository checks, source style, and launcher shell checks pass.


## Inline and selective export checkpoint on 17 November

Tasks #59–#60 add native choices for annotations, notes, or both. Output can be a document copy, a reading-data-only
file, or the current file on Mac. Document output offers end-section or inline placement. Mobile exports copies.
Inline annotations follow complete source blocks. Notes appear at the end. Marked ranges are validated before replacement.
Unowned source bytes survive CRLF files and files without a final newline. Repeated exports remain stable.
Source-line references account for inserted blocks. Missing and stale inline locations fail before a write.

Generated sections retain original block IDs and remain outside annotation targets. Literal comment text preserves
math/strike characters and newline conventions. Standalone data cannot overwrite the source through symlinks or file aliases.
Notes-only export does not require the original file to exist. Local notes remain after export and identity migration.
The [inline evidence](monoleaf.inline-smoke.json) records actual WebKit and native dialog checks.
All unsigned builds, 109 Core tests, and 86 renderer tests pass. Physical mobile and signed-provider checks remain open.

## Reference navigation and clipboard checkpoint on 17 November

Tasks #61–#62 add optional implicit file and numbered-section links. Both settings default to off.
A bounded shared metadata index coalesces folder scans across tabs. It excludes hidden paths, packages, and symlinks.
Unique Markdown filenames and relative paths open new tabs. Unique numbered headings accept §, #, and $ references.
Missing and ambiguous references remain literal. The view preserves code, math, authored links, and source files.

All unsigned platform builds, 112 Core tests, and 96 renderer tests pass. Renderer line coverage is 97.65%.
The [reference evidence](monoleaf.references-smoke.json) records WebKit dispatch, section jumps, and bounded mounting.
Native UI checks confirm new tabs for Other.md and My File.md and a jump to section 9.
Actual Command-C selection copied a sentence from the rendered document. Command-V pasted the same sentence into
both an annotation comment and Notes. The checks used synthetic files in an isolated QA application.
The owner authorized release checks after these features. Distribution signing and publication remain separate gates.

## First release checks on 17 November

The owner selected Mac App Store and downloadable builds. GitHub #65 tracks the two routes and remaining release gates.
Release checks reproduced duplicate history rows after atomic file replacement (#63). A path fallback now recovers reading
metadata after access is granted. One SQLite transaction retains the latest row and rejects stale windows.
Tests cover real replacement, preferences, position, rename, reopen, and unrelated paths.
Shared privacy declarations now cover app-only preferences and selected/app-owned file metadata (#64).
Resource tests failed before implementation and pass afterward. Mac, iOS simulator, and device bundles contain the manifest.
No source or reading-data upload occurs. Both signing certificate types are present. No signed archive or upload is claimed.

## Icon and signed-sandbox checkpoint on 17 November

The generated Mac icon includes all ten required sizes and compiles into AppIcon.icns and Assets.car (#66).
Signed QA reproduced missing WebKit helper permission (#67). The corrected outgoing client entitlement preserves
the strict bundled-only renderer policy. The signed review harness exited zero. Its container report remains protected
from host reads. Signature validation passed. This was a local untimestamped QA signature, not a distribution package.
Repeated renderer crashes now stop after two automatic retries in 60 seconds. Refresh explicitly restarts the reader.
All unsigned Apple builds, 121 Core tests, 96 renderer tests, repository checks, and source checks pass.
Core line coverage is 94.33%, including 100% for the recovery policy. Renderer line coverage is 97.65%.
Full and runtime-only MonoMark dependency audits report zero known vulnerabilities. The three repository alerts
concern separate website and Composure dependencies. Native automation is currently unavailable.
The [release check record](monoleaf.release-checks.md) distinguishes local evidence from open release gates.

The refreshed local trial ZIP now uses source a37978c1e9f2, includes the Mac icon, and contains 5,957,866 bytes.
Its checksum and exact resource verification appear in [the package record](monoleaf.package.json).
The [final artifact evidence](monoleaf.final-artifact-smoke.json) passes equation, image, and diagram pixel/clipboard
checks, stale-copy cancellation, and unchanged source. The trial ZIP remains unsigned and unnotarized.

## Mac App Store preparation on 17 November

The owner selected Free, authorized reuse of CropPrint's private review contact, and confirmed Outcrop Inc as publisher
for every repository application. Submission task #68 is a child of release issue #65.
The [submission guide](../src/monoleaf/AppStore/README.md) contains a draft listing, reviewer instructions, synthetic
documents, and a local-only archive/export command. Version/build fields now use Xcode settings. The Mac category is
Productivity, and the team setting uses the existing Outcrop configuration. Contact details remain outside source.

New tests first reproduced missing release metadata and archive safeguards. All 87 repository Python tests, 47 shell
tests, 121 Core tests, 96 renderer tests, source checks, and unsigned platform builds pass.
The full root test command still fails in unchanged ComposureModelsTests with signal 5. This is separate from MonoMark.
Public privacy and support pages returned HTTP 200. MonoMark support copy is prepared locally and not published.
The native/browser automation host remains unavailable for final screenshots and App Store account checks.
The [feature readiness matrix](monoleaf.feature-readiness.md) lists incomplete acceptance without claiming all features are finished.

The clean-commit archive succeeded from 9fbcc9004bbb as version 0.1.0, build 77.
Its Apple Development signature belongs to Outcrop team 4JD5A6Q2HL and passes strict verification.
Both Mac architectures, matching debug symbols, category, icon, privacy manifest, license, and source stamp were verified.
Local App Store export failed with exit 70: Xcode reports No Accounts and no matching Mac App Store provisioning profile.
The owner was asked to sign in through Xcode Settings > Accounts. Task #68 remains open for export and account follow-through.
The archive command also passes a regression for the Mac's system Bash without optional API credentials.
Final repository checks now include 48 passing shell cases. No archive upload, App Review submission, or public release occurred.

## Version 1.0 and remaining functionality

The owner requested completion before submission and selected version 1.0.0 plus build/revision. Both native products, renderer metadata, and store draft now target 1.0.0. Build commands use a positive numeric BUILD_NUMBER or Git commit count. About retains the source revision separately. New version and invalid-input tests passed after their recorded failures. All unsigned Apple builds, 121 Core tests, and 96 renderer tests pass. The [completion plan](monoleaf.completion-plan.md) orders the remaining selection, table/print, lifecycle, and resource work. No submission is authorized by this version change.

## Logical document selection checkpoint

Selections now retain block/UTF-16 endpoints across virtualized mounts, Shift extension, long drags, and native menu/keyboard Select All. Copy and quote anchors resolve through the full worker index. Clipboard limits are explicit, and stale document replies cannot replace the clipboard. New loads remove old selectable content immediately. Native text-copy smoke tests use isolated pasteboards.

The [selection evidence](monoleaf.selection-smoke.json) verifies real WebKit resolution of 60 offscreen anchors, exact partial copy, full-document copy beyond 4 MiB, source preservation, and at most 80 mounted blocks. The existing heading/table/export/link smoke also passes. 125 Core tests and 110 renderer tests pass, alongside unsigned Apple builds. Large-table and print work under #15 continues.


## Large tables and printing checkpoint

Large tables now split at complete rows into bounded groups, with shared column widths, global row parity, stable semantic destinations, and whole-source table ranges. Each table Copy button resolves the entire grid through the worker. Explicit column and clipboard limits reject unsupported data without truncation.

Print requests carry generation tokens and reject excessive block, HTML, or element counts. Enhancement runs sequentially and checks expanded elements. A cancelled or replaced document ignores late print replies. Native printing retains its complete DOM until AppKit reports completion. The synchronous no-panel test first exposed WebKit's asynchronous pagination requirement. The same completion path now drives production and test jobs.

The [native evidence](monoleaf.table-print-smoke.json) verifies a 20,000-row table with only 288 mounted rows at the distant search result, exact whole-grid clipboard data, aligned columns, unique IDs, and unchanged source. A 240-row table prints to 12 PDF pages with all rows present, then restores the reader. Rendered first, middle, and final pages were visually inspected. WebKit may divide row borders at page boundaries and does not repeat headers on every physical page. Physical printer and arbitrary paper checks remain separate.

125 Core tests, 123 renderer tests, unsigned Mac/mobile builds, repository checks, and source checks pass at this checkpoint. Wider lifecycle, resource, appearance, provider, and physical-device acceptance continues.


## Hidden-window artifact and copy ordering checkpoint

Real native acceptance passes equation, image, and diagram PNG pixel checks while the reader window stays hidden. Test copies use isolated pasteboards. A new native regression first reproduced an older PNG request completing after a newer text copy. Native request generations now cancel that stale completion. The system clipboard change count also protects newer copies outside the session. Renderer PNG request identifiers keep an older completion from dismissing a newer copy overlay. A failing bridge regression verifies that case.

The [clipboard evidence](monoleaf.clipboard-smoke.json) passes visible/hidden artifact pixels, isolated clipboard round trips, newer text ordering, document-replacement cancellation, and source preservation. All unsigned platform builds, 125 Core tests, 124 renderer tests, source checks, repository checks, and the full native review/print harness pass. #17 is complete. Annotation reattachment after source edits remains next.


## Full-document quote recovery checkpoint

Highlight recovery now checks quote context across the worker's complete document index. A reused block identifier cannot capture unrelated text. One matching location attaches the quote. Ambiguous and deleted quotes remain in the sidebar. The original stored anchor stays unchanged. Temporary resolved locations drive decoration, navigation, and current section/line export references. Multi-block highlights decorate their visible portions.

Recovery yields between small batches, cancels obsolete revisions, and keeps a bounded quote cache. Document replacement clears the cache. Export uses the same recovery policy, so an outdated block ID cannot produce an incorrect source reference. New failing regressions cover shifted blocks, unloaded duplicates, stale replies, and visible subsets.

The [native recovery evidence](monoleaf.reattachment-smoke.json) verifies navigation after 600 inserted paragraphs, the current section and line 1203, unloaded duplicate rejection, deleted-quote handling, original anchor preservation, and bounded mounting. The combined selection, table, PDF, export, and link harness also passes. 125 Core tests, 137 renderer tests, and unsigned Apple builds pass. The new recovery module has 100% line/function coverage and 96.08% branch coverage.

Native automation was retried after these fixes. The host still reports a native pipe startup failure and unavailable browser access. Interactive accessibility/focus, real provider grants, screenshots, physical displays/devices, reference-machine resource acceptance, and signed distribution checks remain open. Version 1.0.0 remains the release target. No upload or submission occurred.


## Lifecycle acceptance on 18 November

The owner requested completion of the remaining release checks in sequence. Native acceptance now verifies tab grouping, saved-snapshot restoration, inactive renderer release/reactivation, duplicate filenames, Find-menu focus, automatic/manual reload, rename/deletion recovery, and workspace switching. The [lifecycle report](monoleaf.lifecycle-smoke.json) passes every executed case. This Mac has one display.

Regression tests first exposed history deletion and checkpoint-ordering races. Transactional deletion cutoffs now reject older visits, including writes from other connections. An explicit later open remains eligible. Only opaque identity/path hashes persist for individual cutoffs. Clear removes those individual hashes and retains one global cutoff. A version-2 migration preserves existing records and rejects unsupported future schemas.

Coordinated source snapshots refresh current filesystem identity. Annotation metadata follows that identity without clearing drafts or queued writes. Refresh starts a new renderer epoch and rearms observation. Checkpoint update timestamps prevent same-visit writes from rewinding state. Restored tabs consume their saved snapshot even without history. Tab-selection observation also releases inactive renderers when no key-window notification occurs.

136 Core tests, 137 renderer tests, unsigned Apple builds, source checks, and repository checks pass. Core line coverage is 94.43%. The combined native annotation/export/selection/table/PDF harness passes after the lifecycle changes. Signed user-selected/provider grants remain open under #11/#24. They are the next stage.


## Native diagnostics and performance checkpoint on 18 November

The [native performance report](monoleaf.native-performance.json) records actual WebKit workloads on the 64 GiB M5 Pro. Both mixed 1 MiB and 10 MiB documents render math, Mermaid, syntax highlighting, and a local image. Full-index search and distant navigation pass. Source hashes remain unchanged. The sampler keeps the main process separate from an explicit main-plus-all-WebKit upper bound. Other applications contribute to that upper bound. These development-host results do not establish slower-machine or calibrated energy acceptance.

The 1 MiB workload reached a captured frame in about 0.2 seconds. The 10 MiB workload took about 1.2 seconds. The main process peaked at about 92 MB and 130 MB, respectively. These app-only figures exclude WebKit. Idle main-process CPU measured 0–0.4% of one core across five-second samples. The report retains complete timings, combined upper bounds, and sampling limits. A process-exit counter regression and stream-phase regression were corrected before accepting the sampler result.

The new `--smoke-test -` output keeps images in app-owned temporary storage and sends JSON through stdout. The [signed artifact report](monoleaf.signed-artifact-smoke.json) passes visible/hidden PNG pixels, clipboard round trips, copy ordering, and source preservation. It uses a separate sandboxed Developer ID QA copy without a secure timestamp. The combined signed review still needs investigation. It must not be counted as passing from artifact-only evidence.

The 1.0.0 build 84 archive from clean revision be10919 passes signature and matching-symbol checks. After the owner signed into Xcode, local export reached Apple's membership service. Apple now requires acceptance of the latest Program License Agreement before it can create the missing Mac App Store profile. No upload, notarization submission, or App Review submission occurred.

The development-signed UI app and runner now share Outcrop's Team ID. The former mismatch is no longer the observed blocker. The runner stalls before main during app-sandbox initialization, so no UI cases executed. The supported native/browser automation host was retried and remains unavailable. Real provider panels, VoiceOver, store screenshots, physical multi-display cases, and slower-machine resource acceptance remain open. Current passing suites contain 138 Core and 138 renderer tests. Repository checks and source style checks pass.


## Signed distribution and presentation checkpoint

The signed combined review and signed lifecycle checks now pass. The [review report](monoleaf.signed-review-smoke.json) covers annotations, exports, implicit links, long selections, large tables, and PDF output. The [lifecycle report](monoleaf.signed-lifecycle-smoke.json) covers tabs, reload, source replacement, rename/deletion recovery, workspaces, and Find focus. Real external file/provider grants remain separate.

Both local distribution routes succeed for the clean 1.0.0 build 84 preflight. The [distribution record](monoleaf.distribution-preflight.json) records its source revision, package checksum, architectures, and signing checks. The App Store installer uses Outcrop's installer certificate. The downloadable app uses Developer ID, hardened runtime, and a secure timestamp. It is not notarized. Neither route was uploaded or submitted. The final candidate must include the next verified diagnostics checkpoint.

The [presentation report](monoleaf.presentation-smoke.json) passes native Light/Dark chrome, rich Markdown colors, System-mode propagation through app-local AppKit appearance changes, mode retention after reload, enlarged type, document landmarks, named/focusable artifact actions, and reversible single-display presentation. Native captures are actual 2560 × 1600 RGB compositor images of the test app's own window. The earlier view-cache capture omitted compositor effects and falsely showed dark file labels. All proposed UI workarounds were removed. The supported currentProcess capture requires no general Screen Recording grant.

Four actual-window screenshot drafts now show reading, rich content in Dark mode, comments, and Notes using synthetic documents. Source bytes remain unchanged. The runtime dependency audit reports zero known vulnerabilities. The unsupported in-process SwiftUI accessibility probe does not establish VoiceOver acceptance. The [manual release checks](monoleaf.manual-release-checks.md) retain real provider dialogs, VoiceOver, physical multi-display behavior, reference-machine resources, and final store-account review. Physical mobile checks remain outside the first Mac submission.


## Exact candidate 1.0.0 build 86

The [candidate record](monoleaf.release-candidate.json) supersedes build 84 preflight for final local testing. Clean source 89853dba9ca7 exports successfully as a Mac Store installer and a Developer ID app. Both Mac architectures and matching debug symbols verify. The Developer ID signature includes hardened runtime and a secure timestamp. The local ZIP passes integrity verification. Package and ZIP checksums are recorded.

The exact signed candidate passes [review](monoleaf.candidate-review-smoke.json), [lifecycle](monoleaf.candidate-lifecycle-smoke.json), [appearance/presentation](monoleaf.candidate-presentation-smoke.json), and [artifact clipboard](monoleaf.candidate-artifacts-smoke.json) acceptance. Execution used this ARM64 M5 Pro. Intel and minimum-macOS runtime acceptance remain unexecuted. The native/browser interaction host was retried and remains unavailable. Real provider grants, VoiceOver, physical displays, reference-machine resources, and final store-account review remain in the manual checklist. No notarization submission, upload, or App Review submission occurred.


## Notarization and published pages on 18 November

The owner explicitly approved the notarization upload and publication of the two public pages. Xcode used its signed-in Outcrop account to upload the Developer ID archive, then exported the notarized app. No new app-specific password was needed. Apple's attached ticket validates, code signing verifies, and the macOS distribution policy returns no errors. The returned executable retains both original Mach-O UUIDs and source 89853dba9ca7. The notarized ZIP passes integrity checks. The post-notarization native review passes. This was a notary-service upload, not an App Store build upload or App Review submission.

The support and privacy pages are deployed from clean 6565781 and verified live. The public-page record contains the Cloudflare version. The terminal host is cmux. This Mac calls its Accessibility permission Device Control and Data Access. After the owner enabled cmux, native AppleScript accessibility automation became available. The enhanced accessibility tree exposes SwiftUI controls. Real folder-open and save-panel export/cancellation pass using only synthetic files outside the app container. Cross-process/provider recovery and VoiceOver remain separate.

The owner then reported settings lost after restarting the app. Bug #69 is a release blocker. Test normal-mode per-file recovery and new-document defaults before selecting a final submission build. Demo/smoke modes use temporary stores, but that observation does not close the reported bug. An earlier metadata-count inspection was rejected by automatic approval review as outside synthetic scope. The owner was asked for bounded settings/saved-tab metadata access for a controlled restart test. No private document text or comments were inspected.

## Settings persistence fix on 18 November

The owner confirmed that all settings reset and gave source line numbers as an example. A native regression reproduced a settings gap without accessing personal data. Settings edits updated document history, but application defaults changed only through Use as Defaults. With no open document, edits had no durable destination. Both a new session and the first opened document lost the edited settings.

Reader-setting updates now save normalized application defaults automatically. Existing document overrides remain separate. Settings no longer requires Use as Defaults, and Done flushes current preferences. Demo and smoke sessions no longer read or modify personal reader defaults. Tests inject an isolated preferences domain instead. No new pattern or library is required. Existing preference serialization and native UserDefaults provide the persistence contract.

The [settings report](monoleaf.settings-smoke.json) records the native failure before the fix and passing results afterward. A separate writer process exits before a reader process verifies saved settings. Source line numbers, fonts, size, layout, reload, and palette survive that boundary. The full native review passes. All 141 Core tests, 138 renderer tests, active/universal Mac builds, mobile builds, source-style checks, and repository checks pass. Core-only line coverage is 94.77%, and ReaderPreferences line coverage is 100%.

Build 86 does not contain this fix. A new clean signed candidate must replace it before release. This evidence does not claim an interactive restart of the owner's installed build or inspect existing personal settings, tabs, notes, or documents. The installed build 79 remains unchanged.

The first clean signed build 90 review failed during heading selection while the new settings test shared its document. A repeat also failed to capture the heading. Both reports were retained. The settings test now creates an independent synthetic fixture. A separate hardened, sandboxed Developer ID QA copy passes the complete native review after that isolation change. This QA signature has no secure timestamp. It is not the replacement release candidate.

## Metadata reload defect and remaining hardware

Further diagnostics showed an epoch change during selection, with no view replacement or suspension. Test isolation alone was insufficient. Bug #70 tracks metadata-only file events that incorrectly refreshed the document. The regression failed before the fix. The watcher now retains write flags separately and compares readability as part of its transient fingerprint. Metadata-only changes no longer reload. Same-size writes with restored dates, replacements, cancellation, and lost read permission remain observable. Seven watcher tests, 144 Core tests, 138 renderer tests, all Apple builds, and signed QA review/artifact/lifecycle pass. Native selection now explicitly retains its epoch. The report is monomark.metadata-reload-smoke.json.

The owner has no second display or another supported Mac available. Physical display/reference-machine gates remain unexecuted. The owner also requested maximized startup in regular window mode. That request will receive a separate patch before the next clean candidate.

## Maximized regular startup windows

Bug #71 now has native red/green evidence in monomark.startup-window-smoke.json. Regular reader windows use the main screen usable frame before display. Title-bar controls and resizing remain. The app does not enter full screen at startup. Native appearance and reversible explicit presentation pass, and both Mac architectures compile. No mobile source changed. The refreshed bundled-runtime dependency audit reports zero known vulnerabilities. A clean signed candidate must include both this change and the metadata-reload fix.

## Verified replacement build 93 on 21 November

The owner resumed after travel and unlocked the Mac. Clean source c1bab98ec3a7 exports as version 1.0.0 build 93 through both distribution routes. Signatures, sandbox entitlements, secure timestamp, universal UUIDs, matching symbols, ZIP integrity and checksums verify. Exact signed review, lifecycle, artifact copy, and appearance/presentation pass. Review and artifact cases also pass on repeat. This candidate includes fixes #69, #70 and #71. The first compositor capture failed while the screen was locked. Unlocking resolved that environmental failure.

The runtime dependency audit reports zero known vulnerabilities. Canonical support/privacy pages return MonoMark content. Build 86 remains a historical notarized baseline. Its ticket does not cover build 93. Build 93 is not notarized, uploaded to App Store Connect, submitted for review, or publicly distributed. The installed app remains unchanged. Private reading data was not inspected. External/provider, VoiceOver, extra-display/reference-hardware, minimum-OS/Intel and store-account gates remain. The owner confirmed no additional display or Mac is available.

GitHub bugs #69, #70 and #71 are now verified closed with immutable 72728e7 evidence links. Thirteen open records remain, including the epic, feature parents, release records and optional numbering proposal. App Store browser access was retried after travel and its host remains unavailable. No App Store fields were entered. New notarization approval is required for build 93 because the earlier approved artifact was build 86.

## Build 93 notarization completed on 21 November

The owner approved submission of build 93 to Apple notarization. Xcode uploaded the verified c1bab98ec3a7 archive through the existing Outcrop account, then exported the notarized app. Apple's attached ticket validates. Code signing and macOS distribution policy pass. Both original executable UUIDs, version, build and source revision match.

Post-notary review passes, including settings retention and selection epoch preservation. The new notarized ZIP passes integrity checks. Its extracted app retains a valid signature and ticket. The candidate record contains its checksum and Xcode distribution identifier.

This submission was notarization for the direct build. No App Store build upload, App Review submission or public app download occurred. The installed app remains unchanged. Remaining manual/provider/accessibility/hardware and store-account gates stay open.

## Multiplatform store record clarification on 22 November

The owner asked whether Mac, iPhone and iPad need an app bundle. Use one New App record with macOS and iOS platform versions. One iOS build supports both mobile device families. The same bundle ID and SKU identify the product across platforms. The current mobile target still has a different bundle ID.

Task #72 tracks its alignment and signed/device-tested mobile candidate. Mac build 93 remains unchanged. The existing Mac-first candidate does not establish mobile release readiness.

## Mac listing handoff on 22 November

The owner selected macOS and iOS in App Store Connect. AppStore/MAC-LISTING.md now maps the Mac version fields and four screenshot uploads. The local Listing folder and ZIP contain copy-ready text, reviewer notes and unchanged inspected screenshots. Their 2560 × 1600 RGB dimensions, checksums, listing limits and ZIP integrity verify. Existing screenshot provenance remains explicit because the build 93 refresh could not access its fixtures. No app source or signed artifact changed.

Browser access remains unavailable. Saved record values and draft uploads remain unverified. Issue #68 remains open for listing entry, final answers and remaining release checks. No App Store upload or review submission occurred.

## Encryption declaration and name conflict on 22 November

The owner restored the removed record, but App Store Connect reports that MonoMark is already used. A replacement name is pending. No branding or bundle ID changed.

Mac source, build 93 archive and notarized app already declare ITSAppUsesNonExemptEncryption=false. Mobile now has the same Boolean. A regression fails before the fix and passes afterward. All 11 release-contract tests, 96 repository Python tests and 49 Bats checks pass. Unsigned iOS device and Simulator builds pass. Their generated Info.plist files retain Boolean false. Mac signed artifacts remain unchanged.

## Monoleaf rename on 22 November

The owner selected Monoleaf after finding Marklet in use. Native products now build as Monoleaf.app. The Mac bundle ID, old application-data directory, defaults and generated-section markers remain stable. Internal project/scheme/module names remain MonoMark. The optional installer creates monoleaf, with the old monomark bundled alias retained. The owner-edited UI-test scheme remains unchanged.

Rename task #73 links to store task #68. Regressions, 144 Core and 138 renderer tests, 98 repository Python tests, 50 Bats checks, all Apple builds, native development-app review, screenshot capture, website source build and source-style checks pass. New Monoleaf screenshots and the listing ZIP replace earlier listing materials. See monoleaf.rename-checks.json and monoleaf.rename-review-smoke.json.

These screenshots come from the renamed development app. They need comparison with the new signed candidate. MonoMark build 93 remains historical and must not be uploaded as Monoleaf. New signing/notarization, selected manual/store/mobile checks and website publication remain. No installed-app replacement, private-data inspection, upload or submission occurred.

The owner reports screenshot upload failure. The new raw PNGs pass independent 8-bit RGB/no-alpha/dimension checks. Exact App Store error and platform/file selection remain pending. Successful upload is unverified and tracked separately from rename completion.

Task #73 is closed against commit 4cedc42. Open issue titles now use Monoleaf. Screenshot upload bug #74 is attached to #68 and remains open. The actual rejection message and successful Apple processing remain unverified.

The owner supplied upload-field text requesting 5244 × 2950 and 3840 × 1646. Apple identifies these as optional creative artwork sizes. The handoff now names Product Page Information > App Previews and Screenshots explicitly and distinguishes Header and Search Results. Issue #74 awaits successful upload confirmation in the screenshot area.

## Owner-confirmed Mac listing completion on 22 November

The owner reports that Mac listing fields and screenshots are complete. Issue #74 is resolved by successful owner-confirmed upload after selecting the correct screenshot tab. The new signed Monoleaf candidate is next. Clean detached source a2aeedca4fa4 has numeric build 107. Local archival/export starts before any request for App Store upload approval. Final acceptance, upload/processing/testing, build selection and review submission remain separate.

## Local signed Monoleaf build 107 verified

Clean source a2aeedca4fa4 archives and exports through both Mac distribution routes. The 6,959,383-byte App Store installer signature and extracted app verify. Archive and both exports agree on Monoleaf, 1.0.0/107, us.outcrop.MonoMark, source and the false encryption declaration. Both architectures and matching archive symbols verify. The Developer ID copy retains sandbox, hardened runtime and secure timestamp. Exact signed review/lifecycle/artifact/presentation pass.

The main candidate record now describes build 107. Historical build 93 is preserved separately. The owner-completed listing and screenshot upload are recorded, and #74 is closed. The signed screenshot helper still lacks access to external public fixtures, so manual screenshot comparison remains. App Store upload authorization, processing/exact-build testing, remaining provider/VoiceOver/hardware acceptance, website publication and later App Review submission remain. The direct build also needs new notarization authorization. Nothing was uploaded or submitted.

## Authorized App Store upload completed on 22 November

The owner approved upload of build 107. Xcode reports successful upload and the start of Apple processing for app record 6837811940. The archive receipt confirms uploaded build 107 and App Store destination. See monoleaf.app-store-upload107.json. The app already includes AppIcon.icns and the complete Mac asset catalog. Apple gets that icon from the uploaded build. A 1024-pixel PNG copy is available in the local listing handoff for optional website use.

Browser access remains unavailable. Apple processing completion, displayed store icon and build selection remain unverified. Exact-build testing and remaining release checks precede App Review submission. No review submission, website deployment or new direct-build notarization occurred.

## Attached build and approved public-page deployment

The owner reports that build 107 is attached to the Mac version and manual testing is not yet done. The owner approved publishing both prepared pages. Cloudflare version 7f018c00-7748-46c1-9bf0-3d617eae648b is deployed. Canonical support/privacy pages return HTTP 200 through curl and contain Monoleaf. See monoleaf.public-pages-deployment.json. App Review submission remains pending.

The owner then requested safe cleanup of old generated products, an audit/fix of clean.sh, a rebuild and installation in Applications. Source/project rename scope was asked separately. The generated-output path is the current assumption. Build 107 release artifacts will be preserved outside source cleanup.

## Cleanup safety and preserved release artifacts

Task #75 adds six failing-then-passing cleanup regressions. Root help and argument rejection are side-effect free. Component cleanup validates every output before deleting any directory. It protects linked targets/parents and unexpected files, then removes all seven documented build/cache roots. Renderer dependencies, source, SwiftPM configuration and reading data remain.

Existing release exports and listing files are preserved under local/release-artifacts/monoleaf. All 1,593 file hashes match, and preserved signature/ticket checks pass. The uploaded build 107 archive remains outside src in its isolated worktree. Actual source-output cleanup succeeded. A fresh signed rebuild and Applications installation are next.

## Clean rebuild installed for testing

Monoleaf 1.0.0 build 111, clean source daed206bff0e, now runs from /Applications/Monoleaf.app. Signature and installed executable hash match the verified Developer ID export. There was no prior app at the standard Applications paths. Current source output contains only build/Monoleaf.app. Historical release exports and the fresh signed archive/symbols remain in local/release-artifacts/monoleaf. The temporary rebuild worktree is removed. No private app data or windows were inspected.

All 144 Core tests, 138 renderer tests, Apple platform builds, archive/export and four exact signed native suites pass. The repository passes 98 Python tests and 56 Bats checks, including six cleanup safety regressions. See monoleaf.local-install111.json and the build111 smoke reports. Task #75 covers this completed generated-output cleanup/rebuild/install. Source/project rename was not selected. Build 111 has not been uploaded, and App Store build 107 remains attached. Manual owner testing and final release steps remain pending.

## Owner-tested build 111 uploaded

The owner reports that the installed app works well and authorizes upload. Uploaded the preserved clean daed206bff0e archive without rebuilding. Xcode confirms delivery of build 111 and start of Apple processing for app 6837811940, receipt 38156dbd-eef3-4b33-9a1b-a3a36ac03038. See monoleaf.app-store-upload111.json. Build 107 remains the last owner-confirmed selection. Once 111 processes, the owner can remove 107 from macOS version 1.0.0, save, add 111 and save. Listing text/screenshots remain version metadata.

General owner feedback is positive. Specific provider/VoiceOver/hardware acceptance is not inferred from that statement. No review submission, new notarization or deployment occurred in this upload.

## Build 111 selection confirmed by owner

The owner confirms that build 111 replaced build 107 in the macOS 1.0.0 listing. Remote state was not independently inspected. Add for Review is the next draft-validation action. Final acceptance and separately authorized Submit for Review remain pending. Existing unexecuted checks remain open.

## Mac App Review submission confirmed by owner

The owner confirms submission of Monoleaf macOS 1.0.0 build 111 for App Review on 22 November 2026. Remote status was not independently inspected. Apple review outcome and the later manual public-release decision remain pending. Existing unexecuted acceptance checks remain open. Direct notarization and mobile release work remain separate.

## Monoleaf public product guide prepared

The owner requested the website update on 23 November 2026. Task #76 adds the catalog card, product guide, current icon and four public synthetic screenshots. It explains local reading data and explicit export choices. Mac App Store review remains pending and mobile is planned. All 36 site tests, seven-page validation, lint and desktop/mobile light/dark browser checks pass. Deployment follows the verified source commit.

The website update is now published at https://outcrop.us/apps/monoleaf/. Cloudflare version 5713db86-4332-4d28-bd14-0cfe1e5f7e37 deployed from 3b223d0. Thirteen live HTTPS/content checks pass, including matching screenshot/icon bytes and support anchors. Website task #76 is complete. App Review outcome, public app release and remaining app acceptance checks remain separate.

## Mobile readiness and Linux feasibility audit

On 23 November 2026, the owner asked about starting iPad/iPhone work and cross-compiling the Mac app for Linux. Existing MobileReaderView and shared reader/renderer provide a starting point for both mobile form factors. Task #72 still covers bundle-ID alignment, signing, archive validation and physical-device acceptance. Recommend mobile work next. No new mobile build or acceptance result is claimed by this audit.

Linux is a separate port. Swift supports Linux cross-compilation, but AppKit/SwiftUI/WKWebView and Core's Combine/Darwin/file-coordination dependencies prevent compiling the current application unchanged. Platform-independent Swift logic and the bundled web renderer are potential reuse points. A Linux UI, webview bridge and system adapters are required. No Linux target was added or tested.

## Mobile identity and icon prepared

Task #72 now has matching mobile bundle ID/team, a dedicated opaque iOS icon and local-only archive/export tooling. Five new release regressions failed first, then passed. All 18 release contracts, unsigned mobile builds, 103 Python tests, 56 Bats checks and source style pass. See monoleaf.mobile-resources.json. Signed archive, native UI regressions (#77) and physical acceptance remain. The submitted Mac build is unchanged.

## Phone navigation and tab regressions repaired

Three actual iPhone Simulator UI tests pass after failing first: start-screen actions, reachable compact actions and independent three-document tabs. Six stable-tab core regressions also pass. All existing 144 core/138 renderer tests, all Apple builds, 104 Python/56 Bats and source style pass. See monoleaf.mobile-navigation.json. The iOS test target is separate from the owner-edited Mac test scheme. Notes/settings/export lifecycle, iPad/device acceptance and signed candidate preparation remain.

## Mobile native interaction acceptance

Fifteen native cases have passing results on both an iPhone 12 mini Simulator and an iPad Pro 13-inch Simulator, using iOS 26.5. The first 28 executions passed 26 checks. The remaining failures were test timing errors for the native destination header and keyboard dismissal. All six corrected system-flow executions pass. The keyboard dismissal diagnostic passed without an app change. See monoleaf.mobile-interactions.json.

Fixed the wide-iPad inspector, compact landscape menus/Notes/sheet heights, touch copy targets and equation focus. Files now exposes the app's local Documents folder for offline export. Exported bytes contain the expected notes. All 37 synthetic source documents remain unchanged. Settings, notes and comments survive relaunch in stable isolated test stores. Normal reading-data paths remain unchanged.

All 150 Swift tests, 139 renderer tests, 105 Python tests, 56 Bats checks, ARM/universal Mac and device/Simulator iOS builds, and source style pass. Local light/dark iPhone/iPad screenshot drafts and the mobile listing are prepared. A clean signed mobile candidate follows. The owner selected Shreya iPhone 12 mini, which is not yet connected. The iPad attempt executed no tests because it was locked, and its last connection check is disconnected. Physical touch/provider/keyboard/VoiceOver and minimum-runtime acceptance remain open. Mac submission build 111 is unchanged.

## Final mobile fragment and viewport regression

Bug #81 preserves heading fragments through both platform tab callbacks. Three renderer regressions also repair initial destination range selection and reading-offset stability across viewport replacement/resize. Pending alignment remains active through WebKit's delayed native scroll update. All 142 renderer tests, 150 Swift tests, ARM/universal Mac and device/Simulator iOS builds, source style, 105 Python tests and 56 Bats checks pass. The runtime dependency audit reports zero advisories.

The complete native matrix passed 31 of 32 executions. A static-text activation-point query caused the remaining test failure. Its corrected full-frame visibility assertion passes on both devices. All 16 cases have passing results on each Simulator. See monoleaf.mobile-fragment-navigation.json. Signed local archive/export and physical acceptance remain.

## Signed mobile build 123 archive preserved

Clean source e3b42db2ac36 archived Monoleaf 1.0.0 build 123 for iPhone and iPad. Its strict development signature, Outcrop team/bundle identity, ARM64 executable, matching symbols, bundled source revision, icon, privacy declaration and project license verify. Debug fixture strings are excluded. The archive is preserved under local/release-artifacts/monoleaf/MobileReleaseCandidate/1.0.0-123. See monoleaf.mobile-release-candidate123.json.

Local App Store export failed with "No Accounts" and no matching iOS App Store provisioning profile. The process has no App Store API credentials configured, and no API key exists at the standard local key locations. Asked the owner to sign in through Xcode Accounts. Resume by exporting this preserved archive. Do not rebuild or increment its build merely to retry export. No IPA, mobile upload or submission is claimed.

Physical acceptance remains unexecuted. The owner-selected iPhone 12 mini is not connected. The iPad's initial attempt ran no tests while locked, and its later connection check reports disconnected. Native Simulator evidence covers all 16 cases per device through the complete matrix and corrected paragraph-frame visibility rerun. The submitted Mac build 111 and the owner-edited Mac test scheme remain unchanged.


## Mobile physical checks and owner-reported blockers — 4 December 2026

Builds 123 and 125 now export locally to verified Store and separate device-testing IPAs. The Xcode account blocker is resolved. Build 125 includes the routine DOMPurify 3.5.1 update from commit 767ccf4. No mobile upload or submission occurred.

All 15 safe native cases have passing physical-device results on both the iPhone 12 mini and iPad Air through baseline and targeted reruns. This is a union of results, not one all-green full-run bundle. Stable Notes identifiers resolve focused accessibility-role changes. Waiting for the full typed comment before leaving the field resolves a test input timing failure. The exact Release 125 iPad owner check confirms comment/note persistence and the real Files export destination. The phone Release update preserved both public review documents byte-for-byte but could not launch while locked.

The owner then found two release blockers: Open File does nothing and scrolling flickers/jumps near the document bottom. Bugs #84 and #85 track these separately. A native regression reproduces the missing picker. One file/folder importer replaces two conflicting presenters. Shared renderer fixes retain overlapping blocks, enhance only added content, update measured spacers, and correct ordinary scroll geometry synchronously. Explicit fragment and resize restoration remain supported.

Real macOS WebKit reproduces 1,151 corrections and an 84-pixel bottom oscillation in the old renderer during a 443-block synthetic workload. The corrected pageless renderer retains visible nodes, makes zero corrections, and remains at the document bottom. Paged view retains nodes and remains stable too. This is actual WebKit evidence, not physical iPad performance acceptance. See monoleaf.mobile-picker-scroll-fixes.json.

All 147 renderer tests, 150 Swift tests, 105 Python tests, 56 Bats checks, source style and four unsigned platform builds pass. Six selected native cases have passing results on each phone/tablet Simulator through baseline and targeted reruns. The final heading/picker/artifact rerun passes all six executions. A phone navigation regression required explicit destination restoration through the native tab transition. Reader gestures cancel this restoration immediately. A signed fixed Release candidate follows. External keyboard, VoiceOver and minimum-runtime checks remain open. Mac submitted build 111 remains unchanged.


## Fixed signed mobile build 126 installed

Clean source d5b0cb87e277 produces Monoleaf 1.0.0 build 126. The local Store and device-testing exports pass signature, provisioning, exact revision, symbols and resource checks. The Store IPA SHA-256 is c066751ed678c66b7684cf46b85152c31297f78c1452575f66620cbd1cad9186. Both physical devices now report build 126 after normal app updates. No uninstall or data removal was requested. Source changes are committed and pushed.

The owner must retest Open File and scrolling in the same document, especially at its bottom. Bugs #84 and #85 remain open for that confirmation. Physical test-query task #83 is closed with execution evidence. Release task #72 now records the resolved account/export blocker and current verification limits. See monoleaf.mobile-release-candidate126.json. No mobile upload or submission occurred.


## Build 126 owner confirmation — 5 December 2026

The owner confirmed that Open File and bottom scroll flicker are fixed on both physical iPad and iPhone. Close #84 and #85. Reference linking from the public Welcome example and paper sizing on narrow screens are new findings. The owner chose fixed paper layout with the complete page scaled to screen width.


## Mobile references and canonical paper layout — 5 December 2026

Bugs #86 and #87 track the new owner findings. The owner chose a full paper page fitted to screen width. Canonical paper dimensions now control wrapping and page assignment. A compositor transform scales the whole page. A lightweight stage reserves displayed scroll bounds. Actual WebKit exposed text-size clamping under CSS zoom, so the implementation uses a transform instead. Print media removes viewing transforms and stage dimensions.

Mobile files inside app-owned Documents can use their containing folder for links, reference indexing and Files entries. Explicit workspace grants take precedence. External single files retain their limited access and receive Open Folder guidance. Touch taps no longer open the hover preview instead of navigating. Mouse hover and keyboard focus retain previews.

Six native cases pass per Simulator, for twelve executions. A later three-case sibling/list rerun passes on both Simulators. Seven distinct selected scenarios have passing results per Simulator through these runs. Real WebKit confirms the same first eight paragraphs on Letter paper at phone and desktop widths. A 443-block paged scroll probe retains overlapping DOM and has zero bottom drift. See monoleaf.mobile-references-paper.json and monoleaf.mobile-references-paper.plan.md.

All 150 renderer tests, 154 Swift tests, 105 Python tests, 56 Bats checks, source style and four unsigned platform builds pass. A signed clean-source candidate remains. No mobile upload or submission is authorized. The submitted Mac111 artifact and the owner-edited Mac test scheme remain unchanged.


## Signed mobile build 129 handoff

Clean source c1d79b9 produces Monoleaf 1.0.0 build 129. Both local IPA exports verify. The strict signatures, provisioning, exact revision, symbols, icons, privacy declaration and license are correct. The iPad now reports build 129 after a normal app update. The iPhone remains locked, so its update awaits owner unlock.

The owner can retest Welcome.md → Guide.md, the numbered section reference, and fitted paper on the iPad. Bugs #86/#87 remain open. See monoleaf.mobile-release-candidate129.json. No mobile upload or submission occurred.


## iPhone build 129 update completed

The owner unlocked the iPhone 12 mini. A normal app update completed. CoreDevice confirms Monoleaf 1.0.0 build 129 on both physical test devices. Owner verification of references and Paged mode remains open in #86/#87. No upload or submission occurred.


## Build 129 owner confirmation

The owner confirms that reference navigation and canonical paper layout work. Close #86/#87. New toolbar work is tracked separately in #88. The owner wants frequent navigation, sidebar, layout and zoom actions directly accessible, especially on iPad.


## Adaptive mobile reading toolbar — 5 December 2026

Issue #88 adds direct iPad history, both sidebars, Pages/Pageless, zoom presets and zoom steps. Compact phone layouts use a bottom reading toolbar. Settings and export remain in Document Actions. Existing per-file state preserves zoom across relaunch. Absolute zoom commands remain bounded to 50–300% and preserve relative keyboard commands.

All 151 renderer tests, 154 Swift tests, 105 Python tests, 56 Bats checks, source style and four unsigned platform builds pass. The final native matrix passes five applicable cases on each small iPhone/iPad Simulator. Each skips one platform-specific case. Earlier settings/export landscape checks also pass on both. Screenshots confirm iPad portrait and phone portrait/landscape controls fit. See monoleaf.mobile-toolbar.json.

Native test queries now account for the selected-file accessibility label and wait for rotation before asserting toolbar availability. XCTest application captures crop the rotated surface, so landscape evidence uses a full-screen capture. SwiftUI still logs a toolbar reparenting warning during rotation. Native controls remain usable in the tested layouts. A clean signed local candidate and owner retest follow. No mobile upload or submission occurred.


## Signed toolbar build 133 installed

Clean source f234eb5 produces Monoleaf 1.0.0 build 133. Both local IPA exports pass strict signature, profile, exact revision, symbol and resource checks. Normal app updates install 133 on the iPad Air and iPhone 12 mini. CoreDevice confirms both versions. No app uninstall or reading-data removal occurred.

The owner can reopen Monoleaf to test direct navigation, sidebars, layout and zoom. Feature #88 remains open for that confirmation. See monoleaf.mobile-release-candidate133.json. Remaining mobile acceptance includes provider/reopen, external keyboard, VoiceOver, minimum runtime and final screenshot comparison. No mobile upload or submission occurred. Submitted Mac111 remains unchanged.


## Build 133 toolbar confirmation

The owner confirms that the adaptive mobile toolbar looks good. Close #88. Provider/reopen, external keyboard, VoiceOver, minimum runtime and final screenshot comparison remain open. This confirmation does not complete those separate release checks. No mobile upload or submission occurred.


## Mobile build 133 submitted — 5 December 2026

Xcode Organizer uploaded the preserved clean f234eb5 archive. Apple processed build133 and attached it to iOS version1.0.0.
Five Release Simulator screenshots passed visual, dimension and opacity checks. Apple processed all five assets.
The mobile listing, review instructions, existing private contact, privacy declaration and Free price are verified.
App Store Connect confirms submission 6c49fc65-b8aa-4679-88e9-76498dcf00d8 as Waiting for Review.
Public release remains manual. The submitted Mac111 artifact remains unchanged.

Native Files selection and notes recovery pass on Release phone and tablet Simulators using public fixtures.
Two investigation cases per small Simulator remain expected failures, rather than passing acceptance.
Issue #89 tracks synthesized keyboard input without physical-keyboard confirmation.
Issue #90 tracks an anonymous WebKit hit-region finding without a proven element or cause.
Production experiments were discarded. The submitted app source remains unchanged.
Physical keyboard, VoiceOver listening, iOS18 runtime and third-party provider checks remain unverified.
See monoleaf.mobile-submission133.json and monoleaf.mobile-store-assets133.json for the evidence and limits.


## Mobile website published — 5 December 2026

Source f70adb7 updates the catalog, guide, support, privacy and crawler summary for Mac, iPhone and iPad.
Four unchanged public Release133 mobile captures show reading controls, local notes, and iPad light/dark appearance.
The site keeps App Store review pending and publishes no Monoleaf download action.
All38 website tests, seven-page validation, lint, source style,105 Python tests and56 Bats checks pass.
Cloudflare version41ab27a9-66b3-4c7f-aa0f-40e503cc2fa1 serves both custom domains.
Twelve live HTTPS checks confirm the committed content and exact screenshot hashes.
Native Chrome control returned cgWindowNotFound, so no new browser visual check is claimed.
The existing responsive gallery CSS remains unchanged. Close #91 with specs/monoleaf.mobile-website-deployment.json.
No native app, App Store submission or public app release changed.


## Public App Store link published — 8 December 2026

The owner reports publication. Apple's public US listing returns200 and confirms Monoleaf, Outcrop Inc and iPhone/iPad/Mac compatibility.
The exact listing is https://apps.apple.com/us/app/monoleaf/id6837811940.
Website source20fed1f adds download actions to the catalog and guide and replaces obsolete review notices.
Cloudflare versionab893d26-ba6a-4e94-bcd0-6499183cd5cc serves both existing domains.
Six live HTTPS checks confirm the source revision, correct download links and public Apple page.
All38 website tests, seven-page validation, lint, source style,105 Python tests and56 Bats checks pass.
Close #92 with specs/monoleaf.app-store-website-deployment.json. Previously unexecuted mobile acceptance remains open in #72/#89/#90.
No native binary, store setting or historical submission receipt changed.


## Separate platform store actions — 9 December 2026

Source f2c95d3 adds Download for iPhone, Download for iPad and Download for Mac on the catalog and product page.
The canonical listing stays unchanged. Each action adds the matching Apple platform query parameter.
The generated-site checker requires every configured action. Other applications keep their existing single-link fallback.
All52 website tests, seven-page validation, lint, source style,105 Python tests and56 Bats checks pass.
The pure link helper has100% line, branch and function coverage.
Cloudflare version2170e622-0ec7-4126-9079-99145086fd89 serves both domains.
Seven live HTTPS checks verify the three actions and Apple's selected platform, including a Mac browser user agent.
The iPhone selector redirects to the canonical default phone view. Close #93 with monoleaf.platform-links-deployment.json.
No native binary or App Store setting changed.


## Post-release reading and opening refinements — 9 December 2026

Implement the ten owner findings in #94–#103. The local development builds add explicit Markdown URL import,
a foreground Shortcuts action, Mac Markdown defaults and Finder Services. They also repair adaptive sidebar controls,
preview dismissal, font grouping, multiline comments, centered annotation navigation, counts and quick annotations.
Share-sheet setup requires a URL-accepting shortcut. This is not a direct Share Extension.

All163 renderer tests and158 Core tests pass. Active ARM64/universal Mac and Simulator/device mobile builds pass.
Source style,105 Python tests,56 Bats checks and seven launcher tests pass.
Two focused native cases pass on each iPhone12mini and iPadAir3 Simulator: URL rejection preserves the document,
and quick comments preserve exact two-paragraph typing and show an ordinal.
Mac UI tests cannot initialize because of test-runner signing/authentication. Direct native control reports cmux onboarding incomplete.
Modified Return on a physical mobile keyboard remains unverified in #89. Ordinary Return now works in the native acceptance cases.
The URL scheme reaches Apple's Open in Monoleaf consent prompt. A completed live download and Shortcuts execution remain unverified.
Installed default-handler and Finder Services actions also need manual acceptance. No owner OS default changed.
See monoleaf.postrelease-feedback.json and the task plan. Preserve the owner-edited Mac UI-test scheme.
No signed archive, App Store upload, website deployment or public release occurred.


## Controlled remote reading — 9 December 2026

Source 3fbd6b9 adds Settings > Remote content. Load remote content defaults on. Offline mode defaults off.
These app-wide settings persist separately from reader appearance, synchronize open sessions and cancel remote work when changed.
Existing local copies remain readable. Source metadata resolves remote relative images and Markdown links.
Clicked Markdown opens a new tab with its section fragment. Lazy raster images use the native proxy and a bounded cache.
Remote SVG images remain unsupported. Never-cached resources cannot open offline.

All 166 renderer tests, 166 Core tests, four platform builds, source style, 105 Python tests and 56 Bats checks pass.
Two native cases pass on each iPhone 12 mini and iPad Air 3 Simulator: persistent disabled imports with local reading,
and cached relative images/Markdown with offline mode enabled. Close #104–#106 with monoleaf.remote-content.json.
Live public import/Shortcuts acceptance remains in #94. The existing Mac host authentication gate still limits native Mac acceptance.
No signed archive, upload, submission or website deployment occurred. Preserve the owner-edited Mac test scheme.


## Live GitHub URL import verified — 9 December 2026

Test source a6104d6 adds an opt-in mobile live case. The iPhone 12 mini Simulator downloads the public
github/markup README through the native URL form, renders GitHub Markup and retains the first document in another tab.
The live case passes with zero skips. Normal runs skip it unless TEST_RUNNER_MONOLEAF_LIVE_MARKDOWN_URL is supplied.
Source style passes. Production reader behavior remains unchanged from 3fbd6b9.
Update #94: live URL-form import is verified. Shortcuts/external handoff and the Mac native interaction gate remain open.
See monoleaf.remote-content.json. No signed release or deployment occurred.


## Issue cleanup and current remaining work — 9 December 2026

The first release is published. Close obsolete Mac submission task #68 and mobile signing/release task #72.
Transfer remaining provider, hardware, runtime and investigation checks to #24/#28/#89/#90. No unchecked case is marked passed.
Refresh all open issue descriptions and titles to identify actual remaining work. Mobile UI execution works. Mac UI-runner initialization remains blocked.
There are 23 open issues: six parent trackers and 17 concrete items. Seven implemented features/fixes await selected acceptance.
Other work covers lifecycle/provider/environment/hardware checks, reference measurements, two investigations, release preparation and deferred numbering.
Create #107 for the next signed feature update. Keep #65 for current direct-download notarization/distribution.
Build111's Developer ID export is verified but is not notarized. Build93's historical ticket does not cover it.
See monoleaf.issue-audit.md/json for the exact issue list and next actions. Current source enhancements remain unpublished.
Historical artifact receipts, production code and the owner's Mac scheme remain unchanged. No upload or deployment occurred.


## 1.1.0 local update preparation, 9 December 2026

Native Mac System Events checks now pass for the minimum-width sidebar, grouped font selection, actual multiline comment typing and both modified Return commands. Command-Shift-K creates a comment from document selection. A public GitHub URL handed through the registered app URL scheme downloads into a second native tab. The Shortcuts share sheet remains separate acceptance. See monoleaf.update11-native.json.

All 166 renderer tests, 166 Core tests, four unsigned platform builds, 105 repository Python tests, 56 Bats checks and source style pass. Marketing versions and draft metadata now use 1.1.0 for both platforms. The release contract ran red against 1.0 and passes after alignment. Signed archives are the next step. Preserve the owner-edited test scheme and use a clean isolated checkout. No upload, notarization, submission or deployment occurred.


Local signed 1.1.0 build151 candidates now exist from clean source 2cb9dfc286b6. Mac App Store, iPhone/iPad App Store and Developer ID exports pass signatures and payload checks. Version/build/source, icons/resources, privacy/encryption declarations, architectures, distribution profile and debug symbols agree. Signed Mac review, lifecycle, copy-artifact and presentation suites pass. Both native quick-annotation commands create editors on the signed candidate. Native paragraphs and both modified Return commands pass too. Close #97/#100/#103 with this evidence.

Mac XCTest still executes zero cases because its Development signing operation stalls. Cancel that task-owned operation without changing security controls. Native System Events remains a working fallback. Keep #94 for Shortcuts, #95/#96 for installed integration, #99 for mobile font-menu inspection and existing hardware/provider/accessibility investigations. See monoleaf.update11-candidate.json. No upload, submission, notarization or website deployment occurred.


The signed store-screenshot attempt remains incomplete. The host denies staging public fixtures in the app-owned temporary folder. The helper falls back to bundled Welcome and cannot find the store-fixture headings. This does not establish a product failure or a screenshot comparison pass. Existing screenshots remain unchanged, and no security setting changed.


## Remaining integration checks, 9 December 2026

Installed build151 passes real Finder file/folder Services, approved Markdown-default changes, and shell open. Broad text and folder defaults stay unchanged. Native phone and tablet font grouping/selection pass. The Shortcuts action itself executes a public GitHub URL and opens a rendered document in a second tab. Safari’s Shortcuts share extension remains an inaccessible empty system dialog. Cross-process restored folder reading passes without another grant. Notes/annotations and provider recovery remain separate checks.

The screenshot helper now bundles the public store examples and can return PNG data through an opt-in stdout report. Package and native capture contracts run red before the fix, then pass. All166 renderer/Core tests, four builds, repository checks and style pass. Prepare the replacement signed candidate from a clean commit. See monoleaf.update11-completion.json. No upload, submission, notarization or deployment occurred.


Selected1.1.0 build154 from clean6c3babd passes both App Store exports, Developer ID export, exact payload verification, four Mac suites and four signed screenshot inspections. Release Simulator native file-picker and exact note-reopen checks pass two cases on phone and tablet. A repeatability repair changes only the test harness: native Select All/Cut replaces repeated Backspace input, and exact assertions run before quit and after reopen. Production persistence code is unchanged.

Close #95/#96/#99. Keep17 issues open: six parent trackers and11 concrete follow-ups. The normal-process external folder/document and synthetic note reopen pass. A read-only bookmark reaches the real write-grant panel. Cancel preserves source hashes, and explicit grant exports the note once. Provider testing awaits specific approval after automatic review rejected Proton Drive selection. Manual share-picker confirmation is pending. The standalone Shortcuts action works. Mac XCTest still times out enabling automation after successful signing. No new upload, notarization, submission or deployment occurred.


## Installed candidate and provider checks, 10 December 2026

Signed 1.1.0 build 154 is installed in Applications after whole-bundle replacement. Build 151 remains backed up.
The signature verifies outside the sandbox. Source-line display and the synthetic note survive the update.
A native quick comment highlights a word. Its exact multiline comment and annotation identity survive a normal quit/reopen.
The source hash remains unchanged. Close completed annotation parent #5 after its selected children pass.

The owner approved the synthetic Proton Drive test after the initial metadata-access rejection.
Native export creates only the new QA folder and document. Native reopen renders the original synthetic content and exported note.
The downloaded provider file also reopens after a process restart and after the build 154 update without another file grant.
No existing provider document is opened. Cloud server sync, offline eviction and physical mobile provider recovery are unexecuted.

The owner clarifies that only file-copy export worked. Safari sharing is not confirmed.
The registered Shortcuts action works, but its Safari picker remains inaccessible to automation.
Fresh phone investigation probes record two expected failures and zero passing cases for #89/#90.
The anonymous accessibility region remains unidentified. VoiceOver and security controls stay unchanged.

Release phone/tablet counterparts each pass the two file-picker and exact Notes recovery cases.
Their reader and Notes screenshots pass visual inspection. These are Simulator checks, not execution of the signed device package.
There are 16 open issues after closing #5, including five parent trackers and 11 concrete follow-ups.
See monoleaf.update11-completion.json and monoleaf.update11-candidate154.json. No new notarization, upload, submission or deployment occurred.


## Canonical naming and settings, 10 December 2026

The owner requests src/monoleaf, canonical active names, a Monoleaf data folder and native category settings.
The published bundle identifier stays unchanged for App Store updates and sandbox access. Build 154 is superseded.
Storage migration passes 12 synthetic cases, all 178 Core tests, 166 renderer tests and four platform builds.
It preserves three SQLite stores, cached files, external paths, bookmarks and neutral preference keys.
A durable marker resumes interrupted metadata updates. Conflicting folders are never overwritten.
Help uses the canonical folder. Live personal data and the owner scheme remain untouched.
Continue source naming/layout under #108 and category navigation under #110. See monoleaf.naming-settings.json.

Canonical source now lives at src/monoleaf. Xcode targets, Core module, renderer names, launcher and repository
commands use Monoleaf. The published app identifier and SKU remain immutable compatibility exceptions.
The renamed build passes 181 Core tests, 169 renderer tests and all four platform builds.
Repository checks pass 112 Python cases with one explicit capture skip and 56 Bats cases. Website checks pass
52 cases and seven pages. Source style passes. Legacy generated sections and saved object targets remain readable.
The owner's scheme changes remain unstaged at the canonical path. Category Settings remains under #110.

Category Settings now uses native split navigation on Mac/iPad and a category stack on compact mobile screens.
Nine pages separate appearance, layout, fonts, text size, navigation, tables, remote content, history and information.
Existing bindings save automatically. Reset and Done stay horizontal and available across pages.
Selected native acceptance passes 11 distinct phone cases and two tablet cases. A targeted sidebar test rerun
corrects an obsolete menu assumption. Separate synthetic Mac inspection verifies the split layout, controls
and Help path. All 181 Core and 169 renderer tests, four platform builds, repository, website and style checks pass.
The installed owner app remains unchanged. Build 154 is superseded and a new signed candidate remains to prepare.

Clean source fcf15a7 produces signed local Mac test build 1.1.0 (159). Outcrop Developer ID signing, both
architectures and matching dSYM UUIDs validate. Review, lifecycle, artifact-copy and presentation suites pass
on the exported sandboxed app through synthetic fixtures. Reports use standard output because the sandbox
cannot write directly to repository evidence paths. The installed owner app remains unchanged.
No new notarization, upload, submission or website deployment occurred. See monoleaf.naming-settings-candidate159.json.
Owner upgrade acceptance and the new signed mobile candidate remain release work.

## Inline Settings Help and About, 10 December 2026

The owner requests Help and About as separate categories with immediate content. Information and its two
modal-opening buttons are removed. Shared Help and About sections serve both the Settings detail Form and
existing standalone Mac windows. Content owns no nested navigation, scrolling, fixed size or Done action.
The host provides those controls. Phone and tablet each pass two native cases, including direct content,
version/publisher visibility, exactly one Done action and saved reader settings after relaunch.
Separate synthetic Mac inspection verifies both inline pages, Help scrolling and both standalone menu windows.
All 181 Core tests, 169 renderer tests, four platform builds, repository and style checks pass.
See monoleaf.settings-information.json and issue #111. The installed owner app remains untouched.

Clean source 914b3c9 produces signed local Mac build 1.1.0 (161) with inline Help/About. Outcrop signing,
both architectures, matching dSYMs, four synthetic signed-app suites, ZIP integrity and extracted-app
signature checks pass. Issue #111 is closed. Build 159 remains historical and is superseded for current testing.
The owner app remains untouched. New notarization, uploads, submission and website deployment did not occur.
See monoleaf.settings-information-candidate161.json. A refreshed signed mobile candidate remains separate work.

## Implementation issue closure, 10 December 2026

The owner requests that completed/tested features close before App Store publication. GitHub feature
trackers #2, #3 and #6 are now closed with evidence. Their separate acceptance/investigation tasks stay open.
Live verification shows 13 remaining issues: two umbrella trackers, two release records, six acceptance
follow-ups, two investigations and one deferred proposal. Refreshed descriptions for #1/#8/#107 distinguish
current signed Mac build 161 from historical candidates. No unresolved check is marked passed.
See monoleaf.issue-closure-20261210.json. Publication remains separate release work.

## Reader refinements, 10 December 2026

The owner requests eleven refinements, tracked by feature groups #112/#113/#114 and children #115–#125.
Preferences now include independent table region colors, final-row footer, edge-column emphasis, interior/exterior
borders, border width and bounded character spacing. Global table boundaries prevent per-group footer repetition.
The Mac Help menu selects Settings Help. The requested Start page will retain all previous tabs behind it.
Preference verification passes 184 Core and 172 renderer tests, all four builds, three distinct phone cases,
three tablet cases and synthetic Mac Help/table inspection. Annotation and reading-library work remains in progress.
See monoleaf.reading-refinements.plan.md and monoleaf.reading-refinements.json. No release operation occurred.

## Annotation refinements verified on 10 December 2026

Numbered cards now show exact quotations and resizable plain-text comments. Inspector typography, labeled bulk
expansion and confirmed document-only clearing with Undo are implemented. Optional entered author/device
labels default off. Export metadata requires explicit selection. Source Markdown and notes survive bulk clearing.
Core 197 and renderer 172 tests pass. All four builds pass. Two native phone and two tablet cases pass for
multiline entry, resizing, expand/collapse, Cancel, Delete and Undo. Repository and source checks pass.
Start page, complete saved-reading library, file badges and restoration behind Start remain in progress.

## Reading library and Start verified on 10 December 2026

All eleven requested refinements are implemented. Start is selected on a normal launch, with every previous
reading-document descriptor restored behind it. Tab order, bookmarks, position, zoom and preferences survive.
Restored renderers load on selection. Explicit restored state takes priority over stale viewing history.
Reading Library searches and pages every saved-reading file and known workspace. File badges show annotations
and notes separately. Queries use metadata and directory boundaries. Clearing viewing history retains reading data.

Core 203 and renderer 172 tests pass. All four native builds, repository and source checks pass. Four phone and
four tablet cases pass for notes, restart, Start selection, saved tabs, live badges, search and annotation actions.
The real Mac lifecycle harness passes selected Start, native tab order, suspension, restoration and position checks.
The iPad now uses an inline right pane because its modal inspector dismissed when Notes acquired keyboard focus.
Temporary focus diagnostics were removed. Native Mac XCTest, physical hardware and VoiceOver limits remain separate.

## Signed local test candidate 166

Monoleaf 1.1.0 build 166 comes from clean source 53f5810. Outcrop's Developer ID signature passes strict
verification before and after ZIP extraction. Both Mac architectures and matching debug symbols are verified.
All four signed-app suites pass: review, lifecycle, artifacts and presentation. The renderer embeds the expected
source revision. The ZIP is local/release-artifacts/monoleaf/ReleaseCandidate/1.1.0-166/Mac/Monoleaf-1.1.0-166-macOS-test.zip.
Receipt: specs/monoleaf.reading-refinements-candidate166.json. Implementation issues #112 through #125 are closed.
This local test build is not notarized, uploaded or submitted. The owner app was not replaced. No personal
reading data was migrated during testing. Mobile signed release packaging remains separate from simulator acceptance.

## Header and attribution Settings fixes

Issues #126 and #127 are verified. Tables now has a Style header row switch, enabled for old records by default.
The existing header palette group is labeled Header row. Disabling style retains semantic header cells and uses
table body colors. Footer and column options remain independent. Author/device labels stay editable while
recording is off. Editing and relaunch preserve spaces. Only captured identities trim padding. Recording stays
opt-in and existing creation labels stay unchanged. Core 206, renderer 173, all four native builds, two distinct
phone cases, two tablet cases, repository and source checks pass. Signed multi-platform candidate preparation follows.

## Updated local Mac and iPhone/iPad packages

Clean source 08cdc0b produced Monoleaf 1.1.0 build 168. The Mac App Store installer, Developer ID test ZIP
and universal iOS App Store package are exported locally. iOS device families 1 and 2, matching version/build,
embedded renderer revision, archive/extracted signatures and debug symbols verify. All four exact signed Mac
suites pass. The receipt is specs/monoleaf.settings-fixes-candidate168.json. Native mobile acceptance covers the
simulator controls. Signed physical-device acceptance and refreshed store assets remain open release gates.
No owner app was replaced. Nothing was uploaded, submitted or notarized. Security remediation follows separately.
