<!-- SPDX-FileCopyrightText: 2026 Outcrop Inc -->
<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- File GUID: f6d013d0-4101-47d0-bbab-8087da1052a5 -->
<!-- AGENT: Evidence-based proposed store answers for the exact first Mac candidate. -->

# Proposed App Store answers

These are draft engineering answers for the 1.1.0 update on Mac, iPhone and iPad.
The first 1.0.0 release is published. Local signed 1.1.0 candidates verify.
Use the replacement candidate receipt for the selected numeric build. Final saved store answers remain unverified.
Use the existing app record, Free price, Outcrop Inc publisher and manual release.
Keep the private CropPrint review contact in App Store Connect. Do not copy private contact details into source.

## Record and listing

| Field | Value |
| --- | --- |
| Publisher | Outcrop Inc |
| Name | Monoleaf, owner-confirmed availability |
| App record platforms | macOS and iOS, selected by the owner |
| Current draft platforms | macOS and iOS, including iPadOS |
| Bundle ID | us.outcrop.MonoMark |
| SKU | monomark-2026 |
| Primary language | English, United States |
| Primary category | Productivity |
| Secondary category | Utilities |
| Price | Free |
| Version and build | 1.1.0, verified numeric build in the current candidate receipt |
| Minimum systems | macOS 15.0, iOS/iPadOS 18.0 |
| Login or demo account | None required |
| Purchases, subscriptions, advertising | None |
| Release mode | Manual |
| Review contact | Reuse CropPrint's authorized private contact directly in App Store Connect |

Use metadata.json for the description, keywords, subtitle, promotion text, and canonical support/privacy URLs.
Use REVIEW.md for reviewer instructions. The existing screenshot manifest records historical assets. Compare replacement assets with the chosen signed update before using them.
Apple requires creation of the app record through the App Store Connect website. Its Apps API does not create new apps.
See [Apple's app-record instructions](https://developer.apple.com/help/app-store-connect/create-an-app-record/add-a-new-app/).

## Privacy

Proposed declaration: Data Not Collected. Tracking, advertising, and app analytics are absent.
Documents, bookmarks, file paths, history, settings, highlights, comments, and Notes remain on the device.
Export writes to the user-chosen file. It does not send reading data to Outcrop.
Ordinary webpage links open in the browser. Explicit Markdown URLs and clicked Markdown links can download a local copy.
Remote raster images use native downloads and a bounded cache. App-wide controls disable remote loading or use cached content only.
Requests contact the chosen content hosts. Those hosts receive the requested address and normal connection information.
Outcrop has no document-ingestion, telemetry, advertising or tracking endpoint. No reading notes are uploaded.
Review the final privacy answers against these actual request flows and Apple's current definitions before submitting the update.
The website's disclosed analytics are separate from the native app and do not run inside Monoleaf.

Evidence includes Shared/PrivacyInfo.xcprivacy, the renderer's restrictive resource policy, native navigation, and the bundled library audit.
Apple defines collection in its [App Privacy Details guidance](https://developer.apple.com/app-store/app-privacy-details/).
The public support and privacy pages now name Monoleaf. Publication and live HTTP/content checks pass on 22 November 2026.

## Age-rating questionnaire

Use these feature facts for the live questionnaire. Let App Store Connect calculate the rating.
Do not apply a higher-age override or select the Kids category without an additional product reason.

| Question area | Proposed answer and evidence |
| --- | --- |
| Parental controls or age assurance | No app-provided controls or age-assurance feature |
| Unrestricted web access | Proposed No. The reader accepts Markdown file URLs. HTML webpages and scripts are not rendered. Ordinary webpages open externally. |
| User-generated content | No broad distribution. Users read local files and keep private local reading data. |
| Messaging or chat | No |
| Advertising | No |
| Profanity, fear, violence, sexual content, substance references | None in the app's supplied content or intended experience |
| Medical or treatment information, health claims | None supplied by the app |
| Gambling, contests, simulated gambling, loot boxes | None |

A user's arbitrary local file is not curated app content. The app supplies technical reading examples.
Apple defines user-generated content through broad distribution and unrestricted web access through navigation within the app.
Use the current [age-rating definitions](https://developer.apple.com/help/app-store-connect/reference/app-information/age-ratings-values-and-definitions/)
and [questionnaire instructions](https://developer.apple.com/help/app-store-connect/manage-app-information/set-an-app-age-rating/).
Record the calculated global and regional ratings after completing the live form.

## Encryption export declaration

The source sets ITSAppUsesNonExemptEncryption to false for both platforms. Verify that value in the exact signed 1.1.0 archives and exports. Remote transfers use the operating system’s HTTPS implementation. No custom encryption feature was added.
The source uses SHA-256 for identities and source checks. It does not implement a custom document-encryption service.
System frameworks provide any operating-system encryption or transport behavior.
The final organization response must match the actual build and the questions Apple presents.

Apple explains the flag in its [property-list reference](https://developer.apple.com/documentation/bundleresources/information-property-list/itsappusesnonexemptencryption).
The flag covers no encryption or exempt encryption. It is not a claim that system encryption never occurs.
See [Apple's export-compliance guidance](https://developer.apple.com/documentation/security/complying-with-encryption-export-regulations).
