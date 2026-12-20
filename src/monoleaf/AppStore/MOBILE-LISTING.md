<!-- SPDX-FileCopyrightText: 2026 Outcrop Inc -->
<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- File GUID: c4aed39b-ad7b-49d7-a9de-2e4c98a8be97 -->
<!-- AGENT: iPhone and iPad listing draft and release handoff. -->

# Monoleaf 1.1.1 iOS, including iPadOS listing handoff

Apple lists version 1.1.0 build 216 as Ready for Distribution. Use the existing Monoleaf record, app 6837811940, for this update.
The owner paused submission on 17 December 2026 to include another feature. The new version form was canceled before creation.
When work resumes, use the existing iOS platform. Do not create another app record or an App Bundle.
One iOS build supports both iPhone and iPad. Keep Free pricing, Outcrop Inc publishing and manual release.

## Fields

| Field | Value |
| --- | --- |
| Name | Monoleaf |
| Subtitle | Markdown, diagrams, and notes |
| Version | 1.1.1 |
| Build | 236 for both devices, pending Store validation |
| Bundle identifier | us.outcrop.MonoMark |
| Publisher | Outcrop Inc |
| Minimum system | iOS/iPadOS 18.0 |
| Price | Free |
| Release | Manual |
| Categories | Productivity, Utilities |
| Support | https://outcrop.us/support/ |
| Privacy | https://outcrop.us/privacy/ |

Use the shared description, keywords and promotional text in metadata.json. Use iOS.whatsNew in metadata.json for this update.
For review, open https://github.com/github/markup/blob/master/README.md in Safari.
Choose Share > Monoleaf > Add to Monoleaf. Switch to Monoleaf and check the GitHub Markup heading.
For a saved Markdown file, check Get Info > Always Open With in Files on iOS 26.
Use REVIEW.md and STORE-ANSWERS.md for the proposed reviewer and privacy answers.
Keep the authorized CropPrint review contact in App Store Connect. Do not copy private contact details into source.
The uploaded build supplies the compiled AppIcon. A separate icon upload is not required.

## Screenshots and validation

The public first release uses the assets recorded in specs/monoleaf.mobile-store-assets133.json.
Compare them with the replacement Release Simulator reader/Notes captures before reusing them.
Simulator checks do not establish physical-device acceptance. Keep the two kinds of evidence distinct.

Xcode Organizer confirmed validation and upload of 1.1.1 build 225. No submission or release occurred.
See specs/monoleaf.mobile-release-candidate225.json for the signed archive and separate device checks.
Before submission, update the review notes and release text for the new feature. Verify the replacement build.

## Historical evidence

The published mobile first release used build133. Preserve specs/monoleaf.mobile-submission133.json,
specs/monoleaf.mobile-release-candidate133.json and specs/monoleaf.mobile-store-assets133.json.
