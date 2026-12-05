<!-- SPDX-FileCopyrightText: 2026 Outcrop Inc -->
<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- File GUID: c4aed39b-ad7b-49d7-a9de-2e4c98a8be97 -->
<!-- AGENT: iPhone and iPad listing draft and release handoff. -->

# Monoleaf for iPhone and iPad

App Store Connect accepted iOS 1.0.0 build 133 for review on 5 December 2026.
The verified status is Waiting for Review. Public release remains manual.
The submitted Mac 1.0.0 build 111 remains separate.

## App Store Connect fields

Use the existing Monoleaf record, app 6837811940, and its iOS platform version.
One iOS build supports both iPhone and iPad. Do not create a separate iPad record.

| Field | Listing value |
| --- | --- |
| Name | Monoleaf |
| Subtitle | Markdown, diagrams, and notes |
| Version | 1.0.0 |
| Bundle identifier | us.outcrop.MonoMark |
| Publisher | Outcrop Inc |
| Language | English (U.S.) |
| Price | Free |
| Release | Manual |
| Categories | Productivity, Utilities |
| Minimum iOS and iPadOS | 18.0 |
| Support | https://outcrop.us/support/ |
| Privacy | https://outcrop.us/privacy/ |
| Copyright | 2026 Outcrop Inc |
| Keywords | markdown,reader,viewer,monospace,mermaid,latex,code,highlight,notes,tables |

The app icon comes from the uploaded binary. It does not need a separate listing upload.
Use CropPrint's authorized private App Review contact directly in App Store Connect.
Do not commit the contact details or account credentials.

## Promotional text

Read Markdown, follow document links, and keep highlights, comments, and notes beside your reading. Rendering and reading data stay on your device.

## Description

Monoleaf is a Markdown reader for iPhone and iPad. Open a file or folder through Files and read rendered Markdown in configurable monospace type.

Browse Files, Contents, Links, and History. Keep several documents open and switch through the Documents menu. On iPhone, navigation opens in a sheet. On a wide iPad, navigation and reading notes appear beside the document.

Read tables, highlighted code, local images, LaTeX equations, Mermaid diagrams, and emoji. Copy code, table data, diagram source, and rendered artifacts through nearby controls.

Select text and add highlights or comments. Keep Markdown or plain-text notes for each document. Reading data stays in the app and does not change the source file.

Export an annotated document copy or a separate reading-data file. Choose inline comments or a generated section at the end. Reading notes appear at the end of an exported document. Mobile exports create files through the system destination picker.

Adjust fonts, text sizes, light and dark palettes, and reading layout. Use Pages or Pageless view and an optional source-line gutter. Choose automatic file reload or refresh manually.

Monoleaf needs no account. Document rendering and reading-data storage run locally. Remote images are blocked, and external links open in your browser.

Monoleaf is a viewer. It does not provide a Markdown source editor.

## Reviewer steps

Download the public [Welcome.md](https://raw.githubusercontent.com/priyavijaikalyan2007/rapid/main/src/app/monomark/AppStore/Fixtures/Welcome.md)
and [Guide.md](https://raw.githubusercontent.com/priyavijaikalyan2007/rapid/main/src/app/monomark/AppStore/Fixtures/Guide.md).
Keep both files in one folder in Files. No account or network resource is required after download.

1. Tap Open File or choose Open Folder from Document Actions.
2. Open Welcome.md.
3. Tap Files and Contents in the reading toolbar.
4. Select a heading in Contents.
5. Select Links in navigation.
6. Press and hold the companion guide link.
7. Choose Open in New Tab.
8. Switch documents through the Documents menu.
9. Select document text through the standard touch selection menu.
10. Open Notes and Annotations.
11. Add a highlight and enter a comment.
12. Switch to Notes and type or paste a reading note.
13. Close and reopen the app to check local reading-data recovery.
14. Choose Document Actions, Export and Print, then Export Reading Data.
15. Export a separate reading-data file into On My iPhone or On My iPad, then Monoleaf.

Settings includes typography, palettes, appearance, reload and optional view-only reference links.
Mobile export leaves the original document unchanged. The Mac version also offers explicit export into the current file.
Local images require folder access through the system picker. Remote images remain blocked.
The app has no login, subscription, advertising, tracking, analytics or remote rendering service.

## Screenshot preparation

Five actual Release Simulator captures show public examples and invented notes.
The large iPhone image is 1320 × 2868 pixels. Two medium iPhone images are 1206 × 2622 pixels.
Two iPad images are 2064 × 2752 pixels. All images are opaque JPEG files without resizing or added content.
Apple processed all five assets. Remote screenshot counts are one large iPhone, two medium iPhone and two iPad images.
See specs/monoleaf.mobile-store-assets133.json for dimensions, hashes and source captures.

## Submitted candidate

Monoleaf 1.0.0 build 133 comes from clean source f234eb50530d.
Local Store and device-testing IPAs pass signature, profile, revision, symbol and resource checks.
See specs/monoleaf.mobile-release-candidate133.json and specs/monoleaf.mobile-toolbar.json.
Normal app updates install build 133 on the selected physical iPhone 12 mini and iPad Air.
The owner confirmed earlier build 129 reference navigation and fitted paper fixes.
The owner confirmed that the adaptive toolbar looks good on build 133.
Native Files selection and notes recovery pass on Release phone and tablet Simulators.
Third-party providers, physical keyboard, VoiceOver listening and the iOS18 runtime remain unverified.
Investigations #89/#90 retain the synthesized-key and anonymous WebKit audit findings.
See specs/monoleaf.mobile-submission133.json for the submission receipt and limits.
No public release occurred.
