<!-- SPDX-FileCopyrightText: 2026 Outcrop Inc -->
<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- File GUID: 347782af-904e-4e5b-b3c0-d23d6a9b2f03 -->
<!-- AGENT: Draft App Review notes and repeatable synthetic-document workflow. -->

# Draft App Review notes

Monoleaf 1.1.0 is a Markdown viewer for Mac, iPhone and iPad. It targets readers of technical documents, project notes, and documentation folders.
It requires no account, login, registration, purchase, subscription, or external rendering service.
The app is a viewer. It does not edit Markdown source text.

Download the example documents from the public source repository:

- [Welcome.md](https://raw.githubusercontent.com/priyavijaikalyan2007/rapid/main/src/monoleaf/AppStore/Fixtures/Welcome.md)
- [Guide.md](https://raw.githubusercontent.com/priyavijaikalyan2007/rapid/main/src/monoleaf/AppStore/Fixtures/Guide.md)

Place both files in the same folder. These examples contain no personal data and need no network resources after download.

1. Open the folder through Monoleaf's native Open command.
2. Select Welcome.md in Files.
3. Select a heading in Contents to move within the document.
4. Open the companion guide link in a new tab through the link actions.
5. Inspect the table, code, equation, and Mermaid diagram.
6. Hover over an artifact's icon controls to see its copy format.
7. Copy selected document text through the standard Copy command.
8. Select a sentence and create a highlight in the right inspector.
9. Add a comment and paste text into its field.
10. Switch the right inspector to Notes and add a reading note.
11. Close and reopen the document to check local reading-data recovery.
12. Choose File > Export Reading Data to inspect the available output choices.

Reading positions, preferences, highlights, comments, and Notes remain in local application data.
The original file changes only after an explicit export to the current file.
An annotated copy preserves the original. Inline comments follow complete source blocks, and Notes appear at the end.
Users can export annotations, Notes, or both to a separate reading-data file.

Settings provides typography, palettes, Light/Dark/System appearance, automatic reload, and optional view-only reference links.
Standard Mac window and full-screen controls apply to each document window.
Local images use the access granted through the native file picker. Remote raster images load through a bounded cache.
Ordinary web links open in the browser. Linked Markdown opens in a new reader tab. No reading notes or source documents are uploaded to Outcrop or a rendering service.

For the new remote-reading flow:

1. Open Settings > Remote content.
2. Enable Load remote content.
3. Disable Offline mode for the first download.
4. Choose Open Markdown URL in File on Mac or Document Actions on mobile.
5. Enter https://github.com/github/markup/blob/master/README.md.
6. Confirm that GitHub Markup renders in another document tab.
7. Enable Offline mode.
8. Reopen the same URL to read its cached copy.

Uncached remote content is unavailable offline. Remote SVG images are unsupported.
To check sharing, create a shortcut with Open Markdown in Monoleaf.
Set its Markdown URL parameter to Shortcut Input and enable Show in Share Sheet.
Run that shortcut from a public Markdown file link in the browser.
The action executes successfully in local acceptance. The system share-picker UI remains a separate manual check.

The optional command-line launcher opens a folder or multiple files through the installed Mac application.
It is not required for any review workflow. The viewer and local Notes remain usable without installing it.

Before submission, verify these instructions against the uploaded build and provide the private App Review contact in App Store Connect.

For reading-location navigation, jump to two headings, follow the companion-file link, and use Back/Forward.
The same controls return through file changes and section jumps. Ordinary scrolling updates the departure
position without creating a new stop. Each tab retains its own session trail.

On Mac, Export Notes and Annotations to This File writes directly when access permits. If macOS needs
a write grant, select the current file in Allow Export once. Later exports reuse that file's explicit
permission. Ordinary reading grants remain read-only. Export a Copy and separate reading-data exports
retain destination selection. Cleanup follows the selected Always/Ask Every Time/Never setting.
