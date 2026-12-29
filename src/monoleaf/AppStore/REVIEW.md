<!-- SPDX-FileCopyrightText: 2026 Outcrop Inc -->
<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- File GUID: 347782af-904e-4e5b-b3c0-d23d6a9b2f03 -->
<!-- AGENT: Draft App Review workflow and repeatable synthetic-document checks. -->

# App Review notes for build 240

Monoleaf 1.1.3 fixes workspace history after a restart. No account or purchase is required.

1. Open a folder containing two Markdown files.
2. Open the second file and select Contents in the sidebar.
3. Quit Monoleaf and reopen it without selecting a file.
4. Choose the folder from Recent workspaces on Start.
5. Check that the second file opens again.
6. Move that file outside the folder and reopen Monoleaf. The workspace should remain available.

The iOS app supports iPhone and iPad. Reading data stays on the device.

## Other examples

- https://raw.githubusercontent.com/priyavijaikalyan2007/rapid/main/src/monoleaf/AppStore/Fixtures/Welcome.md
- https://raw.githubusercontent.com/priyavijaikalyan2007/rapid/main/src/monoleaf/AppStore/Fixtures/Guide.md

Place both files in one folder. No personal data or network resources are needed after download.

1. Open the folder through the native Open command and select Welcome.md in Files.
2. Select a heading or artifact in Contents. Follow the companion-file link and use Back/Forward.
3. Inspect the table, highlighted code, equation and Mermaid diagram. Copy artifact data through its icon controls.
4. Select a sentence and use Highlight or Comment. Paste into the comment and press Return to add a paragraph.
5. Open Notes and add a reading note. Close/reopen the document to check local recovery.
6. Open Export Reading Data to choose an annotated copy or separate reading-data file. On Mac, current-file export is also available.

Reading positions, preferences, highlights, comments and Notes remain in app data. On Mac, the source changes only after
explicit export to the current file. Mobile exports create new files and preserve the original. A copy preserves the original. Inline entries follow complete source blocks.
Notes appear at the end. Generated annotation/Notes boxes are visually distinct and their styling is configurable.
Export choices are remembered. Clearing exported app data is separate: Always, Ask Every Time or Never.

On Mac, Export Notes and Annotations to This File writes directly when permitted. If a write grant is required,
select the source once in Allow Export. Later exports reuse that explicit grant. Reading grants remain read-only.
Copies and separate files retain destination selection. File access can require a new selection after permission expires.

Settings provides fonts, palettes, light/dark/system appearance, automatic reload and optional reference links.
In Reading layout, hide existing section numbers or generate numbers by heading level.
Check the default inline placement and the optional left-aligned gutter. Compare the numbers in Contents.
A sole title stays unnumbered. Authored numbering is not duplicated. Source text and heading IDs stay unchanged.
Hover or keyboard-focus a local Markdown link for a rendered, scrollable preamble. Drag its corner or focus the
resize control and use arrow keys. Navigation settings controls saved preview dimensions. Comments and front matter
are hidden. Previews do not fetch images or execute diagrams. Open the target for complete rendered content.
On Mac, Help and About open their corresponding Settings pages. Window presentation applies to one screen.

Remote reading:
1. Enable Load remote content and disable Offline mode in Settings > Remote content.
2. Choose Open Markdown URL from File on Mac or Document Actions on mobile.
3. Enter https://github.com/github/markup/blob/master/README.md and confirm GitHub Markup opens in another tab.
4. Enable Offline mode and reopen the same URL to read the cached copy.

Uncached content is unavailable offline. Remote SVG images are unsupported. Remote downloads contact their HTTPS
sources. No notes or source documents are uploaded to Outcrop or a rendering service. Ordinary web links open in
the browser. The optional Mac launcher and Finder/default-app settings are not required for review.

Existing private review contact remains in App Store Connect. No login credentials are required for this app.
