// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: 19bf2c70-c1e3-4b2d-ae58-262c43bd847d
// COMPONENT: Monoleaf product information
// PURPOSE: Present bundle version details and local reading-data help.
import Foundation

struct ReaderInformation: Sendable
{
    let versionDescription: String
    let copyright: String

    init(metadata: [String: Any])
    {
        let version = metadata["CFBundleShortVersionString"] as? String ?? "development"
        let build = metadata["CFBundleVersion"] as? String ?? "development"
        let revision = metadata["MonoleafGitSHA"] as? String ?? "development"
        versionDescription = "Version \(version) (build \(build), \(revision))"
        copyright = metadata["NSHumanReadableCopyright"] as? String ?? "© 2026 Outcrop Inc."
    }

    static let help: [ReaderHelpTopic] = [
        ReaderHelpTopic(
            title: "Link previews",
            detail:
            """
            Hover over a local Markdown link or focus it from the keyboard to read a rendered preamble.
            Scroll inside the preview. Drag its bottom-right corner to resize, or focus that control and use arrow keys.
            Settings > Navigation controls the default dimensions and whether the last size is remembered.
            Smaller screens temporarily fit the preview without changing its saved size. Use Default Preview Size
            clears the remembered dimensions. HTML comments and front matter stay hidden. Previews show up to
            the first 16 KiB and 120 blocks. Images use descriptions and diagrams show source to keep hover loading
            bounded and offline. Open the file for its complete rendered content. Escape dismisses a preview.
            """
        ),
        ReaderHelpTopic(
            title: "Open files and folders",
            detail:
            """
            Open a Markdown file to read it. Open its folder to browse related documents and grant access to local \
            images and links. Files marks the current document. The title bar shows its path. Document Location opens a selectable path and Copy Path action. Each folder is a workspace. The menu above Files switches recent workspaces and \
            resumes the last available document. Click a file to reuse the current tab. On Mac, Command-click opens \
            a new tab. The context menu also offers Open in New Tab. Other tabs stay open.
            Back and Forward follow section jumps and file changes in one trail per tab. Scrolling updates the
            current stop. Following a new location after Back replaces the forward trail. Linked tabs inherit
            their starting trail. Forget This Workspace keeps files and notes.
            """
        ),
        ReaderHelpTopic(
            title: "Start and reading library",
            detail:
            """
            A normal launch selects Start and restores previous document tabs behind it. Each tab loads when
            selected and returns to its saved reading position. An explicit file open selects that file.
            Start lists recent files and workspaces. Reading Library lists files and known workspaces with saved
            annotations or notes. Search and Load More reach older records. Files shows separate note and annotation
            badges. Clearing viewing history keeps saved reading data in the library. Forgetting a workspace removes
            its workspace entry. Its saved file notes remain available. If file access expires, open the file or folder
            again to grant access. On Mac, View > Start Page returns to Start. On mobile, use Documents > Start Page.
            On Mac, windows open maximized by default. Settings > Reading layout offers separate Restore Last Window
            Position and Restore Last Window Size controls. Both default off. Size only centers the saved size.
            Position only maximizes on the remembered display. Enable both to restore size and position.
            Remember Sidebar Layout is on by default. Monoleaf restores each workspace's open or closed sidebars
            and selected tabs and widths. Standalone files keep their own layouts. Smaller windows use regular
            widths or temporary collapse without replacing preferred widths. Wider windows restore them. Disable this option in Reading layout to
            use the default panes. On iPhone, navigation stays a temporary sheet. Reader resets keep this app choice.
            Full-screen presentation does not replace the saved regular placement. If a display is unavailable, the window
            returns to a usable position on a current display.
            """
        ),
        ReaderHelpTopic(
            title: "Highlights and comments",
            detail:
            """
            Select document text, open Notes and Annotations, choose a color, and select Highlight. Add a comment \
            in the expanded panel. Click its quotation or a document highlight to jump to the marked line. New \
            panels start expanded. Use the toolbar to expand or collapse all panels. The inspector shows annotation \
            numbers, a count, and separators. Navigation centers the marked passage when space permits. After selecting \
            text, use Highlight or Comment in the selection toolbar. On Mac, Command-Shift-H highlights and \
            Command-Shift-K adds a comment. Return starts a new paragraph in comments. Command-Return or \
            Control-Return finishes editing. Normal word and paragraph selection gestures remain available.
            Comments are plain text. Drag the handle below a comment to resize it. Settings > Annotations sets
            the default comment height. Fonts and Text size also control annotation and note typography.
            Delete All Annotations affects only the current document and requires confirmation. Undo Delete
            restores the cleared set until another annotation edit. Notes and Markdown stay unchanged.
            """
        ),
        ReaderHelpTopic(
            title: "Search annotations and notes",
            detail:
            """
            Search annotations by quotation or comment. The Notes tab provides a separate text search and \
            previous/next matches. Notes can be Markdown or plain text. On Mac, Command-F and Command-G use notes \
            when the notes editor or its search field has focus.
            """
        ),
        ReaderHelpTopic(
            title: "Where reading data is stored",
            detail:
            """
            Highlights, comments, notes, reading positions, and settings stay on this device. On Mac, the \
            Application Support folder contains a Monoleaf folder. Existing reading data moves there on upgrade. Reading data is separate from Markdown files. \
            Optional author and device labels use values you enter in Settings > Annotations. Capture is off
            by default and applies to future changes. Display choices do not erase recorded metadata. Export
            includes timestamps or labels only when you select those options.
            Clearing viewing history does not delete notes or highlights. Quit the Mac app before copying that \
            folder for a backup. On iPhone and iPad, the data stays in the app container.
            """
        ),
        ReaderHelpTopic(
            title: "Export notes and annotations",
            detail:
            """
            Notes save automatically inside the app. On Mac, File > Export Notes and Annotations to This File \
            writes directly to the current file when permission allows. If macOS needs permission, select the
            existing file in Allow Export once. Monoleaf retains that file's write permission for later exports,
            including tabs that opened before approval. Ask every time controls only cleanup, not permission.
            The export dialog remembers content, placement, metadata and destination choices for this document.
            New documents inherit the latest export defaults. These choices do not authorize file access.
            Ask every time concerns only clearing local reading data after a successful write.
            Export writes a marked, auto-generated Markdown section. Each export replaces that section and preserves
            the surrounding source. Each exported annotation and notes entry is a complete Markdown quotation box.
            Settings > Annotations offers border width and separate light/dark border and background colors
            for Monoleaf viewing. Other Markdown apps use their own quotation styles.
            Highlighted text appears as a labeled quotation. Comments appear separately. Export a Copy keeps the original unchanged and is also available on mobile. Save \
            and Command-S do not write reading notes into the original file. Settings > Annotations controls \
            cleanup after successful write-back: Always, Ask every time or Never. Never is the default. Only \
            exported items are cleared. Copies and failed writes keep app data. Newer edits are kept. The \
            status bar offers Undo Cleanup until another edit or document change.
            """
        ),
        ReaderHelpTopic(
            title: "Changes and recovery",
            detail:
            """
            Another editor can change the source. Reload to read the latest content. A quotation that cannot be \
            attached stays in the inspector. If another window changes your notes, your visible draft remains \
            available. Copy the draft, use the explicit retry action, or reload saved notes. Normal document and \
            app closure waits for pending note edits.
            """
        ),
        ReaderHelpTopic(
            title: "Appearance and printing",
            detail:
            """
            Settings save automatically, including spacing, table styles and annotation or note typography.
            Each document keeps its saved reader choices. New documents inherit the latest app defaults.
            Customize Colors offers Blue / Amber, Grayscale and High Contrast for light and dark appearances.
            Enhanced text contrast targets 7:1. System Increase Contrast also selects enhanced reader colors.
            Links stay underlined and enhanced highlights have outlines. Author diagram colors are unchanged.

            The sun/moon toolbar control switches Light/Dark directly. Open its menu to follow System again.
            Settings offers the same System, Light, and Dark appearance, installed font families, and sizes for document \
            elements. Customize Colors provides separate Light and Dark palettes, presets, and reset controls. \
            Font menus group monospaced families before other installed families. \
            Text colors keep at least 4.5:1 contrast. Diagram colors remain separate. Settings save automatically, \
            including when no document is open. New documents inherit those settings. Existing documents retain \
            their saved reader settings. Use File > Print on Mac or \
            Document Actions > Print on mobile. Printing supports up to 5,000 blocks, 16 MiB of rendered HTML, and 100,000 rendered elements. \
            Each block must fit the 1 MiB rendered-object limit. Larger jobs report the limit before printing. Pages shows separate paper boxes. Pageless uses continuous \
            scrolling. Choose paper size in Settings. Counts are estimates \
            and change with width and typography. Optional source line numbers mark block starts, with ranges on hover. \
            Preserve source line breaks keeps single source newlines visible. Both options are in Reading layout. \
            Large objects stay on expanded sheets. Printed breaks can differ.
            """
        ),
        ReaderHelpTopic(
            title: "Section numbering",
            detail:
            """
            In Reading layout, hide existing numbers, show automatic section numbers, or enable both to replace them. \
            The reader and Contents use the same scheme. A single leading title stays unnumbered. \
            Skipped heading levels do not create extra numbers. Inline numbers use the heading style by default. \
            Choose Gutter to align numbers along the left edge. The preview shows the selected placement.

            Standard detection recognizes common labels and checks sequences for ambiguous numbers. \
            Conservative detection requires a matching sequence. Custom adds patterns such as [Part {n}]. \
            Choose a preset or customize each level. Appendix and Annex headings can start a separate sequence.

            Numbering only changes the display. The original Markdown, links and exported headings keep their text. \
            If you highlight a number and hide it, restore existing numbers to see the highlight again.
            """
        ),
        ReaderHelpTopic(
            title: "Open Markdown from the web",
            detail:
            """
            Choose Open Markdown URL in the Mac File menu or mobile Document Actions. Paste a public HTTPS \
            Markdown URL or GitHub file link. Monoleaf downloads a local UTF-8 copy up to 16 MiB. This action \
            retains the original source URL. Relative images use that source. Clicked Markdown links open in new tabs. Exports change the local copy, not the website. \
            On iPhone or iPad, open the GitHub file page or direct Markdown link. Tap Share and choose Monoleaf. \
            If necessary, tap More in the app row. Tap Add to Monoleaf, then switch to Monoleaf. \
            You can also share a UTF-8 Markdown file up to 16 MiB. Monoleaf saves a separate copy. \
            To open the original, use Files. Where available, touch and hold the file and choose Get Info > \
            Always Open With > Monoleaf. This choice applies to saved files.

            For immediate launch, create a shortcut with Open Markdown in Monoleaf. Set Markdown URL to \
            Shortcut Input. Enable Show in Share Sheet and accept URLs. Run that shortcut from the browser's share sheet.
            """
        ),
        ReaderHelpTopic(
            title: "Remote content and offline mode",
            detail:
            """
            Settings > Remote content provides app-wide controls. Load remote content defaults on. Turn it off \
            to block URL imports, remote Markdown navigation, and remote image loading. Offline mode uses cached \
            documents and images without downloads. Content that was never cached remains unavailable offline. \
            Local files and existing downloaded copies remain readable. Both settings persist across restarts. \
            Reset Reader Settings keeps these controls unchanged. Remote raster images load lazily. Each image \
            is limited to 20 MiB and 20 million pixels. The image cache keeps up to 128 MiB and 512 files. \
            Remote SVG images are not supported. Generated diagrams and equations keep their existing rendering.
            """
        ),
        ReaderHelpTopic(
            title: "Mac defaults and Finder actions",
            detail:
            """
            The File menu offers Use Monoleaf for Markdown Files. Confirm the change to use Monoleaf from Finder \
            and the shell open command. The installed monoleaf command also offers --set-default. This choice \
            applies to Markdown file types. To open selected files or folders, use Finder Services > Open in Monoleaf. \
            Refresh Finder Open Actions registers the service again. If hidden, enable the service in System Settings \
            > Keyboard > Keyboard Shortcuts > Services. Finder's folder default stays unchanged.
            """
        )
    ]
}
