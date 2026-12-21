<!--
SPDX-FileCopyrightText: 2026 Outcrop Inc
SPDX-License-Identifier: GPL-3.0-or-later
Repository: rapid
File GUID: 92c14d75-d82f-4ba9-8ce5-b6fe887be0e7
Created: 2026
-->
<!-- AGENT: Local development, implemented features, platform requirements, and verification boundaries. -->

# Monoleaf

Monoleaf is a local Markdown reader for macOS 15 or later and iOS/iPadOS 18 or later.
The Mac product supports Apple silicon and Intel. Mobile uses the same core and offline renderer.
The app does not provide a Markdown source editor.

Get Monoleaf on the App Store for [Mac](https://apps.apple.com/us/app/monoleaf/id6837811940?platform=mac),
[iPhone](https://apps.apple.com/us/app/monoleaf/id6837811940?platform=iphone), or
[iPad](https://apps.apple.com/us/app/monoleaf/id6837811940?platform=ipad).
See the [user guide](https://outcrop.us/apps/monoleaf/) and [published 1.1.1 release record](AppStore/README.md).

## Reading and navigation

The reader includes native document tabs, Files/Contents/Links/History navigation, durable reading positions,
per-document typography, local link previews, diagram and math rendering, syntax highlighting, emoji, and table styles.
Artifact icons copy source text, CSV/TSV/pipe-separated table data, or rendered PNG images where appropriate.
Opening a folder creates a workspace. The menu above Files switches among the 40 most recent workspaces.
Switching resumes the last available document or displays an empty Files tree. Existing tabs keep their own workspace.
Forget This Workspace removes its menu record and keeps files, history, highlights, and notes.
Workspace records and granted folder bookmarks live in a separate local SQLite database.
Settings groups controls by category. Mac and iPad show a category sidebar and a focused detail pane.
Compact mobile windows use native navigation between categories and controls. Reset and Done stay available.
The sun/moon toolbar control switches Light/Dark immediately. Its menu offers System, Light and Dark. Settings > Appearance uses the same saved choice. Mac presentation fills only the active window's display.
The right inspector provides colored highlights, quote comments, and Markdown or plain-text reading notes.
Annotation panels support expansion, collapse, quote jumps, and search. Notes provide separate search with standard Mac Find commands.
Font selectors include installed system families. Settings has separate Help and About categories with their content directly in the detail pane.
About shows the version, build, and revision. On Mac, the About and Help menu items open their pages in Settings.
Reading Layout switches between Pages and Pageless. Settings offers System, A4, US Letter, and US Legal paper sizes.
The status bar shows estimated current and total pages. Settings save automatically. New documents inherit the latest defaults.
Pages keeps whole blocks inside separate paper boxes and expands sheets for oversized objects.
In Pages mode, the selected paper size sets the layout. Smaller screens scale the page and its contents together.
Printed page breaks can differ.
Mac printing uses a private copy of printer settings. Mobile chooses the nearest paper supported by the printer.
These records save locally. The reader does not change the source file during reading or note editing.

See [export options](#inline-and-selective-exports) to share a copy or write notes back to the file on Mac.

## Build and run

Run both commands from the repository root. First install the locked renderer dependencies.

```sh
npm ci --prefix src/monoleaf/renderer --ignore-scripts
```

Build and test both platform targets without distribution signing:

```sh
./src/monoleaf/build.sh all
```

Use `test`, `macos`, or `ios` to select a narrower build.
After a Mac build, open `src/monoleaf/build/DerivedData/Build/Products/Release/Monoleaf.app`.
In Xcode, open `src/monoleaf/apple/Monoleaf.xcodeproj` and select the Monoleaf or MonoleafMobile scheme.
A signed mobile-device installation requires your development team and normal Apple provisioning.
These commands do not upload, publish, notarize, or submit an application.

## Open links, defaults, and Finder actions

Use File > Open Markdown URL on Mac, or Document Actions > Open Markdown URL on iPhone and iPad.
A public GitHub Markdown file link opens its raw content. A raw HTTPS .md, .markdown or .mdown URL also works.
The app downloads a local UTF-8 copy, up to 16 MiB, and retains its original source URL.
Relative image paths and Markdown links use that remote source. Click a Markdown link to open it in a new tab.
Linked documents are downloaded when opened. Images load lazily and use a bounded local cache.

Settings > Remote content has two app-wide controls, separate from document appearance:

- Load remote content defaults on. Turn it off to block URL imports, remote Markdown navigation, and remote image loading.
- Offline mode defaults off. Turn it on to use cached remote documents and images without downloads.

Both controls persist across restarts and apply to open tabs/windows. Existing local copies remain readable.
Reset Reader Settings does not reset these controls. Content that was never cached is unavailable offline.
Remote raster images have a 20 MiB encoded-file limit and a 20-million-pixel limit per frame.
The image cache keeps at most 128 MiB and 512 files. Remote SVG images are not supported by this loader.
Mermaid diagrams and equations retain their existing rendering. Reopening a URL downloads a fresh Markdown copy when online.
The imported copy is separate from the original website. Export does not write back to GitHub.

### Share on iPhone and iPad

1. Open a public GitHub Markdown file page, a direct HTTPS Markdown link, or a Markdown file.
2. Tap Share.
3. Choose Monoleaf in the app row. If necessary, tap More to find it.
4. Check the file name and tap Add to Monoleaf.
5. Switch to Monoleaf. The document opens without pasting the link or choosing Raw.

Share one item at a time. Monoleaf accepts up to eight pending items.
A GitHub repository home page does not identify a file. Open the file first.
Remote loading and offline settings apply when Monoleaf opens the link.
Shared local files must use UTF-8 and end in `.md`, `.markdown`, or `.mdown`. The limit is 16 MiB per share.
Monoleaf keeps separate copies under Shared in its Documents folder. Open the original through Files to read it in place.

Where Files offers Always Open With, you can choose a default for a saved Markdown file or its file type.
Touch and hold the file in Files. Choose Get Info > Always Open With > Monoleaf.
Confirm the scope in Files. Web links still open in your browser.

### Optional shortcut for immediate launch

Apple does not support launching the containing app from a Share extension.
To launch Monoleaf directly from a shared link, set up a shortcut once.

1. Create a shortcut named Read in Monoleaf in the Shortcuts app.
2. Add the Open Markdown in Monoleaf action.
3. Set Markdown URL to Shortcut Input.
4. Enable Show in Share Sheet in the shortcut details.
5. Set the accepted input type to URLs.
6. Share a Markdown file link from Safari or GitHub and choose Read in Monoleaf.

The action launches Monoleaf and opens the shared file. The same action is available in Shortcuts on Mac.
Monoleaf uses its own URL scheme for this handoff. It does not replace the browser for all GitHub pages.

### Mac defaults and Finder actions

On Mac, choose File > Use Monoleaf for Markdown Files to request the default for Markdown files.
The native consent flow keeps the choice explicit. The command-line equivalent is `monoleaf --set-default`.
After that choice, `open file.md` follows the system default. `monoleaf file.md` chooses Monoleaf directly.

Markdown files appear under Finder's Open With menu through normal app registration.
For files or folders, use the Finder context menu's Services > Open in Monoleaf action.
File > Refresh Finder Open Actions refreshes service availability.
If hidden, enable the service in System Settings > Keyboard > Keyboard Shortcuts > Services.
Finder remains the normal default for folders. The app does not replace it.

## Faster annotations

Select a word, sentence, or passage normally. Double-click and triple-click keep their native selection behavior.
Use the selection's Highlight or Comment button. On Mac, Command-Shift-H highlights and Command-Shift-K adds a comment.
These shortcuts follow Pages. A new comment opens its native multiline editor.
Return inserts a newline. Command-Return or Control-Return finishes editing. Comments save automatically in app data.
The inspector shows counts, filtered counts, persistent list numbers, and separators.
Selecting an annotation centers the marked passage and reveals the annotation in the inspector when possible.
Link previews render a scrollable Markdown preamble and omit HTML comments and front matter.
Drag the bottom-right corner to resize. Focus that control and use arrow keys to resize from the keyboard.
Settings > Navigation offers default width and height, remembered size, and a reset to the default size.
A smaller window temporarily fits the preview without replacing its preferred size.
Previews do not load images or run diagrams. Image descriptions and diagram source remain visible.
Link previews close when the pointer leaves both the link and the preview controls.
Settings lists installed monospaced fonts first, then other font families. Saved font choices remain available.

## Section numbering

Open Settings > Reading layout. The reader and Contents share two independent settings.

| Hide existing section numbers | Show automatic section numbers | Result |
| --- | --- | --- |
| Off | Off | Keep the original headings. |
| On | Off | Hide recognized numbers. |
| Off | On | Add numbers to headings without recognized numbers. |
| On | On | Replace recognized numbers and number the remaining sections. |

A single leading H1 is the document title. It stays unnumbered. With several H1 headings, each starts a section.
Skipped levels do not introduce extra counters. Code blocks, lists without headings and generated notes do not count.

Standard detection recognizes labels such as `IV.`, `(a)`, `§ 4.1` and `Chapter 05:`.
A bare number such as `1` or `3.14` needs a matching sequence. Conservative detection requires a sequence for all labels.
Custom adds literal patterns to Standard. Put one pattern on each line. Use `{n}` once for a number, letter or dotted sequence.
For example, `[Part {n}]` matches `[Part 2.4] Details`. Detection runs on the device without a model.
Ambiguous headings can remain visible. Turn off hiding to inspect the original text.

Choose Decimal, Alphabetic, Roman, Traditional outline, Legal outline, Mixed hierarchy or Custom.
For Custom, choose a level and set its format, prefix, suffix and parent separator. Turn off parent numbers for independent labels.
For example, Mixed hierarchy starts with `A`, `A.I` and `A.I.1`. The preview shows the first number at each level.
Roman numbers above 3,999 use decimal digits.

Automatic numbering starts off. When you turn it on, Inline places the number before the heading in the same style.
Choose Gutter to align section numbers along the left edge in the reader and Contents.
Source line numbers keep their own alignment. The preview shows the selected placement.
Monoleaf keeps saved placement choices when you update the app.

Headings such as `Appendix: Logs`, `Annex — Tables` and children of `Appendices` can start an independent sequence.
Set the appendix prefix and format, or choose Use section scheme to disable special handling.

Display changes leave the Markdown, heading links and annotation positions intact.
If a highlight covers a hidden number, turn off hiding to see it again. Generated numbers cannot become highlights.
An annotated copy and explicit Mac exports keep the original section numbers. Mobile exports leave the original file intact.

## Implementation

A background worker parses document-wide references and creates source-aligned block, heading, object, and link indexes.
Inline token graphs are released after each block renders. The WebKit document mounts a bounded viewport rather than a full-document DOM.
Expensive renderer libraries load on demand from bundled assets. No rendering service or runtime CDN is required.
Mutable files use coordinated bounded reads rather than unsafe long-lived memory mappings.

Reading history and per-file state live in the platform's Application Support directory under Monoleaf.
SQLite stores small records and pages the history list. The complete history has no automatic recent-file truncation.
Normal Mac document tabs restore their saved metadata, and inactive tabs can release their renderer.
Security-scoped bookmarks preserve authorized document access. A stored path alone does not grant access to another file.
Annotations use a separate versioned SQLite database, so clearing reading history does not remove notes.
Note writes are coalesced and flushed before document changes, tab closure, and normal Mac termination.
Conflicting updates preserve the visible draft and offer explicit retry or reload controls.

## Current limits

The source limit is 100 MiB. A rendered block larger than 1 MiB receives an explicit fallback.
Code highlighting is bounded to 100,000 characters per block. Mermaid and math source are bounded to 16,384 characters.
Local raster images are supported within granted access, with a 20 MiB encoded-file limit.
Remote images follow the [remote content settings](#open-links-defaults-and-finder-actions).
When loading is enabled and you are online, image requests contact the image host.
Printing supports up to 5,000 blocks, 16 MiB of rendered HTML, and 100,000 rendered elements.
The element count includes expanded equations and diagrams. Each block must fit the 1 MiB rendered-object limit.
A larger job reports its limit instead of printing incomplete content.
AppKit completion restores the reading view after printing or cancellation.

Large tables split at complete rows, with at most 64 rows and a 2,048-cell target per group. A single row stays intact. Tables above 1,024 columns report an explicit limit. Continuation groups repeat the header and share column widths. Copy controls export the entire table, including unloaded rows.
Selections retain logical positions across unloaded content.
PNG copies wait for local image decoding and fit the full artifact into the available viewport.
Large objects may produce reduced-resolution images. Native acceptance verifies copied math, image pixels, and diagrams.

The first implementation does not establish release performance on an untested reference machine.
See the [issue audit](../../specs/monoleaf.issue-audit.md) for remaining display and device checks.
Selections span unloaded blocks without mounting them. Clipboard text has a 128 MiB UTF-8 limit. Highlights retain at most 128 anchors and 16,000 UTF-16 units per quoted block.
Reading notes support up to 1 MiB of UTF-8 text. Unattached quotations remain visible in the inspector.
Quote reattachment across extensive external edits needs further acceptance work.
Settings > Appearance > Customize Colors edits separate light and dark palettes for document text, links, headings, captions, equations, block quotes and tables.
Named swatches and Standard, Neutral, Ocean and Forest presets keep choices bounded and readable.
Reset affects only the selected palette. Choices save automatically for this document and new-document defaults.
Blue / Amber avoids red–green pairs. Grayscale and High Contrast also provide choices that do not depend on hue.
These presets enable a 7:1 text contrast target. System Increase Contrast selects enhanced colors automatically.
Links remain underlined, headers remain bold, and enhanced highlights have visible outlines.
See [accessible appearance](../../specs/monoleaf.accessible-appearance.md) for standards, checks and limits.
Reader text colors use at least 4.5:1 contrast against their selected surfaces. Author diagram colors stay separate. Enhanced contrast uses document ink for syntax tokens.

See the [product specification](../../specs/monoleaf.product.md),
[implementation plan](../../specs/monoleaf.implementation.md), and
[current status](../../specs/monoleaf.status.md) for evidence and remaining work.


The isolated native artifact test uses a generated local fixture and a separate pasteboard:

```sh
./build/DerivedData/Build/Products/Release/Monoleaf.app/Contents/MacOS/Monoleaf --smoke-test /tmp/monoleaf-artifacts.json --artifact-smoke
```

Run this command from the component folder after a Mac build. A zero exit code and passed report indicate successful checks.
The test does not replace the user's clipboard or read private documents.

## Reload and command-line opening

Settings > Reading layout includes Automatically reload changed files. The default is on. Direct writes and atomic editor
replacements are coalesced. When the option is off, a notice marks external changes. Refresh reads the latest
content without replacing local notes. Reading position remains attached to the current document.

On Mac, choose File > Install Command Line Tool and select a directory on your shell's PATH. The command is
a symlink into Monoleaf.app, so keep the app at that location. Existing unrelated files are not replaced.
Use `monoleaf .` or `monoleaf ..` to open a folder workspace. Use `monoleaf first.md second.md` to open files
in separate native tabs. Quote paths that contain spaces. `monoleaf --dry-run <paths>` prints the resolved launch.
The launcher validates every path before opening anything and accepts at most 100 file arguments.

## Inline and selective exports

On Mac, choose **File > Export Reading Data**.
On iPhone or iPad, choose **Document Actions > Export and Print > Export Reading Data**.
Select annotations, notes, or both. Choose an annotated document copy or a separate reading-data file.
Mac also offers the current Markdown file. Mobile exports copies through its file exporter.

On Mac, **File > Export Notes and Annotations to This File** writes directly to the current file.
If Monoleaf needs write access, select that file in **Allow Export**. Monoleaf reuses valid permission.
If the source changed, refresh and retry. Annotations include the section and source lines when Monoleaf can locate the quote.

For document output, choose a section at the end or inline annotations after highlighted blocks.
Inline annotations follow the last complete block in each selection. They do not split paragraphs, tables, lists,
or code fences. Notes appear at the end. Section paths and line references identify the source text.
Inline references account for inserted generated lines. Repeated exports replace validated marked sections.

By default, Monoleaf keeps your notes and annotations after export.
On Mac, **Settings > Annotations > Clear exported app data** controls what happens after a successful write to the original.
Choose **Never**, **Ask every time**, or **Always**. This choice controls cleanup only. File permission is separate.
Exporting a copy always keeps the app data.

Missing or stale inline locations stop the export before a write. Refresh and check the quotation, then retry.
A separate reading-data file cannot replace the source through a file alias. Notes-only output remains available
when the original file has disappeared. Existing direct end-section and Export a Copy actions remain available.
Generated reading sections display normally but do not become new annotation targets.

## Optional reference links

Settings > Navigation offers Markdown file references and numbered section references. Both default to off.
Open a folder to resolve unique `.md` or `.markdown` filenames and relative paths, including inline-code filenames.
File references open new tabs. Refresh updates the shared folder index. The index reads paths, not document contents.
Ambiguous, missing, and escaping references stay unchanged. Numbered references such as `§9`, `#9.1`, and `$9`
jump only when one numbered heading matches. Authored links, code blocks, and math remain unchanged.
These links affect the view only. Monoleaf does not rewrite the Markdown source.

Use the standard Copy command on selected document text. Comments and Notes accept the standard Paste command.

## Clean rebuilds

Run `./clean.sh` from this component to remove generated products and test caches before rebuilding.
It removes build/, .build/, DerivedData, and renderer cache, coverage and test-result directories.
It preserves source, installed renderer dependencies, SwiftPM configuration and app reading data.
Help and unsupported arguments do not delete files. Linked or unexpected output paths stop cleanup before deletion.

Preserved release exports and listing files live under local/release-artifacts/monoleaf at the repository root.
Component cleanup does not visit those paths.
Run `./build.sh all` to rebuild and verify the renderer, Core, universal Mac and mobile targets.

### Opt-in live GitHub check

The mobile live-import test skips unless its test-runner environment explicitly supplies a URL.
The acceptance fixture is GitHub's public `github/markup` README. Normal regression runs need no network.
Select an available Simulator identifier before running this command:

```sh
DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer \
TEST_RUNNER_MONOLEAF_LIVE_MARKDOWN_URL=https://github.com/github/markup/blob/master/README.md \
xcodebuild test -project apple/Monoleaf.xcodeproj -scheme MonoleafMobileUITests \
    -destination 'platform=iOS Simulator,id=SIMULATOR_UDID' \
    -only-testing:MonoleafMobileUITests/LiveRemoteMarkdownUITests CODE_SIGNING_ALLOWED=NO
```

Run this command from `src/monoleaf`. It checks the URL form, actual HTTPS download, rendered heading,
and a separate document tab using an isolated temporary reading-data store.

### Table appearance and character spacing

Settings > Tables provides separate header colors, optional final-row footer and edge-column emphasis,
interior/exterior borders, border width, and separate light/dark palettes. Footer styling is explicit because
Markdown does not identify summary rows. Large tables keep their whole-table boundaries across rendering groups.
Settings > Text size includes character spacing. Math and authored diagrams keep their original tracking.
On Mac, Help > Monoleaf Help selects Settings > Help instead of opening another Help window.

## Annotation layout and attribution

Annotation cards show their number, exact quotation, then a plain-text comment. Drag the handle below a comment
or use its context menu to change its height. Settings > Annotations sets the default height. Fonts and Text size
control annotation and note typography independently. Notes retain Markdown or plain-text storage.
Expand All and Collapse All appear above annotation search. Delete All Annotations requires confirmation and
clears only the current document. Undo Delete restores the set until another annotation edit. Notes and source
Markdown remain unchanged. Concurrent changes reject a clear or undo instead of overwriting another edit.

Timestamps already belong to each annotation. Settings > Annotations controls their display and optional author
and device labels. Capture starts off. Labels use values you enter and apply to future annotation changes.
Creation labels remain unchanged after edits. Export timestamps and recorded labels require explicit choices.

## Start and reading library

A normal launch selects Start and restores previous document tabs behind it. Restored tabs load when selected
and retain their saved position, zoom and access references. Start does not enter the saved document list.
An explicit file open selects that file. On Mac, View > Start Page returns to Start. On mobile, use Documents > Start Page.

Start lists recent files and workspaces. Reading Library searches and pages all files and known workspaces
with saved notes or annotations. It uses local metadata and does not scan Markdown contents. Separate file
badges show saved notes and annotation counts. Clearing viewing history keeps those records. Forgetting a
workspace removes its workspace entry, while file notes remain in the library. If access expires, open the file
or folder through the normal picker to grant access again.
