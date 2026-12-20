// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: 5b1256d7-e098-40e4-8cb5-3cd3b291433c
// COMPONENT: Reader review acceptance
// PURPOSE: Verify heading selection, table geometry, and typography in actual WebKit.
import AppKit
import WebKit

@MainActor enum ReviewSmoke
{
    private static func settingsPersistence() async throws -> [String: Bool]
    {
        // Bookmark and watcher activity must not reload the document used by selection checks.
        let source = try createFixture()
        let name = "monoleaf-settings-smoke-\(UUID())"
        guard let defaults = UserDefaults(suiteName: name)
        else
        {
            throw ReaderFailure.unavailable
        }
        defer { defaults.removePersistentDomain(forName: name) }
        let directory = source.deletingLastPathComponent().appendingPathComponent("Reading Data")
        let start = ReaderSession(defaults: defaults, storageDirectory: directory)
        defer { start.close() }
        let edited = ReaderSession(defaults: defaults, storageDirectory: directory)
        defer { edited.close() }
        edited.preferences.showLineNumbers = true
        edited.preferences.fontFamily = "JetBrains Mono"
        edited.preferences.bodySize = 19
        edited.preferences.autoReload = false
        edited.preferences.layoutMode = "pages"
        edited.preferences.palette.preset("ocean", dark: true)
        edited.preferences.characterSpacing = 0.12
        edited.preferences.lineHeight = 2.1
        edited.preferences.headingFontFamily = "Courier"
        edited.preferences.tableFontFamily = "Menlo"
        edited.preferences.tableAppearance.headerRow = false
        edited.preferences.tableAppearance.footerRow = true
        edited.preferences.tableAppearance.lastColumn = true
        edited.preferences.inspectorAppearance.notesFontFamily = "Courier"
        edited.preferences.inspectorAppearance.annotationSize = 20
        start.showSettings = true
        let existingStartRefreshed = start.preferences == edited.preferences
        start.showSettings = false
        // An older document's Settings are an override, not an implicit edit to app defaults.
        start.restorePreferences(ReaderPreferences())
        start.finishSettings()
        let passiveSettingsKeptDefaults = ReaderPreferences.forDocument(
            saved: nil, defaultsData: defaults.data(forKey: "reader-defaults")
        ) == edited.preferences
        let blockedStore = directory.appendingPathComponent("not-a-directory")
        try Data("synthetic storage failure".utf8).write(to: blockedStore)
        let unavailable = ReaderSession(defaults: defaults, storageDirectory: blockedStore)
        defer { unavailable.close() }
        let defaultsIndependentOfHistory = unavailable.store == nil && unavailable.preferences == edited.preferences
        let reopened = ReaderSession(defaults: defaults, storageDirectory: directory)
        defer { reopened.close() }
        let retained = reopened.preferences == edited.preferences
        reopened.open(source)
        try await waitForOpen(reopened)
        let inherited = reopened.preferences == edited.preferences
        guard let snapshot = reopened.state
        else
        {
            throw ReaderFailure.invalidStore
        }
        reopened.preferences.characterSpacing = 0.19
        reopened.preferences.tableAppearance.firstColumn = true
        reopened.preferences.inspectorAppearance.notesSize = 23
        reopened.updatePreferences()
        reopened.close()
        let restored = ReaderSession(defaults: defaults, storageDirectory: directory)
        defer { restored.close() }
        restored.reopen(snapshot)
        try await waitForOpen(restored)
        return [
            "existingStartUsesLatestAppDefaults": existingStartRefreshed,
            "passiveSettingsDoNotOverwriteDefaults": passiveSettingsKeptDefaults,
            "appDefaultsSurviveUnavailableHistory": defaultsIndependentOfHistory,
            "emptyWindowEditsPersistWithoutSheet": retained,
            "firstDocumentUsesSavedSettings": inherited,
            "restoredTabUsesLatestDurableSettings": restored.preferences == reopened.preferences,
            "passiveRestoreKeepsAppDefaults": ReaderPreferences.forDocument(
                saved: nil, defaultsData: defaults.data(forKey: "reader-defaults")
            ) == reopened.preferences
        ]
    }

    private static func waitForOpen(_ session: ReaderSession) async throws
    {
        for _ in 0 ..< 200
        {
            if session.url != nil, session.state != nil
            {
                return
            }
            try await Task.sleep(for: .milliseconds(25))
        }
        throw ReaderFailure.unavailable
    }

    static func createFixture() throws -> URL
    {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent("monoleaf-review-\(UUID())")
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let source = """
            # Reader review

            **Status:** Draft
            **Date:** 16 November 2026

            Inline operators: `and`, `or`, `not`.

            ## 3. Three forms

            | Form | Reader | Location |
            | --- | --- | --- |
            | Text | A person who reads queries | The current document |
            | Tree | Code | A local file |

            ### Author-controlled subsection

            """
        let middle = (1 ... 150).map
        {
            "Paragraph \($0). A synthetic reading fixture.\n\n"
        }.joined()
        let file = folder.appendingPathComponent("Review.md")
        try Data((source + "\n\n" + middle + "## Far location\n\nEnd.\n").utf8).write(to: file)
        try Data("# Another tab\n\nIndependent document.\n".utf8)
            .write(to: folder.appendingPathComponent("Other.md"))
        return file
    }

    static func run(session: ReaderSession, output: String) async throws -> [String: Any]
    {
        guard let view = session.webView, let source = session.url
        else
        {
            throw ReaderFailure.unavailable
        }
        let original = try Data(contentsOf: source)
        let initialEpoch = session.documentEpoch
        session.preferences.fontFamily = "Atkinson Hyperlegible"
        session.preferences.showLineNumbers = true
        session.preferences.preserveLineBreaks = true
        session.updatePreferences()
        try await waitFor(
            """
            !!document.getElementById('3-three-forms') && !!document.querySelector('th') && \
            !!document.querySelector('.monoleaf-line-number')
            """,
            view: view
        )
        try await Task.sleep(for: .milliseconds(200))
        trace("initial geometry")
        let before = try await geometry(view)
        trace("epochChanged=\(initialEpoch != session.documentEpoch), " +
            "suspended=\(session.isSuspended), attached=\(view.window != nil)")
        let accessible = try await ReviewPresentationSmoke.accessiblePalettes(session, view: view)
        let gutter = try await sectionGutter(session, view: view)
        trace("heading selection")
        try await selectHeading(view)
        try await Task.sleep(for: .milliseconds(200))
        let captured = session.annotations.selection.count
        session.annotations.addSelection()
        guard let annotation = session.annotations.records.last, await session.annotations.drain()
        else
        {
            throw NSError(domain: "MonoleafReview", code: 1, userInfo: [
                NSLocalizedDescriptionKey: "The heading annotation was not created.",
                "capturedAnchors": captured, "notesReady": session.annotations.ready,
                "notesError": session.annotations.error ?? ""
            ])
        }
        trace("annotation navigation")
        session.command(["type": "jump", "id": "far-location"])
        try await waitFor("!!document.querySelector('#far-location')", view: view)
        session.command(["type": "annotation", "id": annotation.id])
        try await waitFor("!!document.querySelector('h2 mark') && !!document.querySelector('th')", view: view)
        var report = try await geometry(view)
        report["accessiblePalettes"] = accessible
        report["sectionGutter"] = gutter
        report["selectionKeptDocumentEpoch"] = initialEpoch == session.documentEpoch
        report["beforeJump"] = before
        report["headingQuote"] = annotation.anchors.map(\.quote).joined(separator: "\n")
        report["anchorCount"] = annotation.anchors.count
        report["sourceUnchanged"] = try Data(contentsOf: source) == original
        trace("annotation export with replacement numbers")
        let saved = session.preferences
        try await replaceNumbers(session, view: view)
        let notes = try await session.readingNotesForExport()
        let exported = try AnnotationExporter.render(source: String(decoding: original, as: UTF8.self), notes: notes)
        session.preferences = saved
        try await waitFor(
            "document.getElementById('3-three-forms')?.querySelector('mark')?.textContent === '3. Three forms'",
            view: view
        )
        report["originalNumberAfterReplacement"] = exported.contains("## 3. Three forms") &&
            notes.annotations.first?.anchors.first?.quote == "3. Three forms" && session.documentEpoch == initialEpoch
        report["exportSourceHash"] = notes.sourceHash == DocumentStamp.make(String(decoding: original, as: UTF8.self))
        report["exportSectionAndLine"] = exported.contains("**Source lines:** 8") && exported.contains("Three forms")
        report["passed"] = accessible && gutter && report["originalNumberAfterReplacement"] as? Bool == true &&
            checksPass(report, typography: false) && checksPass(before) &&
            annotation
            .anchors
            .count == 1 &&
            annotation.anchors.first?.quote == "3. Three forms" && report["sourceUnchanged"] as? Bool == true
        report["passed"] = report["passed"] as? Bool == true && report["exportSourceHash"] as? Bool == true &&
            report["exportSectionAndLine"] as? Bool == true && report["selectionKeptDocumentEpoch"] as? Bool == true
        trace("inline export")
        let inline = try await ReviewExportSmoke.run(session: session, source: source, notes: notes)
        report["inlineAndSelectiveExports"] = inline
        report["passed"] = report["passed"] as? Bool == true && inline.values.allSatisfy
        {
            $0 as? Bool == true
        }
        trace("implicit links")
        let links = try await ReviewLinkSmoke.run(session: session)
        report["implicitLinks"] = links
        report["passed"] = report["passed"] as? Bool == true && links.values.allSatisfy
        {
            $0 as? Bool == true
        }
        trace("rendered previews")
        let previews = try await ReviewPreviewSmoke.run(session: session)
        report["renderedPreviews"] = previews
        report["passed"] = report["passed"] as? Bool == true && previews.values.allSatisfy
        {
            $0
        }
        trace("large selection")
        let selection = try await ReviewSelectionSmoke.run(session: session)
        report["longSelection"] = selection
        report["passed"] = report["passed"] as? Bool == true && selection.values.allSatisfy
        {
            $0
        }
        trace("table print")
        let tables = try await ReviewTableSmoke.run(session: session)
        report["largeTableAndPrint"] = tables
        report["passed"] = report["passed"] as? Bool == true && tables["passed"] as? Bool == true
        trace("quote recovery")
        let reattachment = try await ReviewReattachmentSmoke.run(session: session)
        report["externalEditReattachment"] = reattachment
        report["passed"] = report["passed"] as? Bool == true && reattachment.values.allSatisfy
        {
            $0
        }
        let image = try await view.takeSnapshot(configuration: nil)
        if let tiff = image.tiffRepresentation, let bitmap = NSBitmapImageRep(data: tiff),
           let png = bitmap.representation(using: .png, properties: [:])
        {
            try png.write(to: URL(fileURLWithPath: output + ".png"))
        }
        trace("settings persistence")
        let settings = try await settingsPersistence()
        report["settingsPersistence"] = settings
        report["passed"] = report["passed"] as? Bool == true && settings.values.allSatisfy
        {
            $0
        }
        return report
    }

    /// Check index compatibility, cached width and bounded labels independently of native row layout.
    private static func contentsGutter(_ session: ReaderSession) throws -> Bool
    {
        let entry = session.outline.first
        {
            $0.id == "author-controlled-subsection"
        }
        let legacyData = Data(#"{"id":"old","title":"Old","kind":"heading","level":1,"blockID":"old"}"#.utf8)
        let legacy = try JSONDecoder().decode(NavigationEntry.self, from: legacyData)
        var long = legacy
        long.sectionNumber = "1.2.3.4.5.6.7.8.9"
        var artifact = long
        artifact.kind = "table"
        return entry?.sectionLabel == "§ 3.1" && legacy.sectionLabel == nil && artifact.sectionLabel == nil &&
            NavigationEntry.gutterSample(in: [long]).count == 12 &&
            NavigationEntry.gutterSample(in: [legacy, artifact]).isEmpty &&
            session.outlineGutterSample == NavigationEntry.gutterSample(in: session.outline)
    }

    private static func sectionGutter(_ session: ReaderSession, view: WKWebView) async throws -> Bool
    {
        let originalPlacement = session.preferences.sections.inline
        session.preferences.sections.inline = false
        session.preferences.showSectionNumbers = true
        session.updatePreferences()
        session.command(["type": "jump", "id": "author-controlled-subsection"])
        try await waitFor("!!document.querySelector('.monoleaf-section-number')", view: view)
        let both = try await view.evaluateJavaScript(
            """
            (() => {
                const heading = document.getElementById('author-controlled-subsection');
                const block = heading?.closest('section');
                const label = block?.querySelector('.monoleaf-section-number');
                if (!block || !label) { return false; }
                const selection = window.getSelection();
                selection.selectAllChildren(block);
                const selected = selection.toString().trim();
                selection.removeAllRanges();
                return selected === 'Author-controlled subsection' && label.textContent === '§ 3.1' &&
                    !!block.querySelector('.monoleaf-source-number') &&
                    label.getBoundingClientRect().left === label.parentElement.getBoundingClientRect().left &&
                    label.getBoundingClientRect().right < heading.getBoundingClientRect().left;
            })()
            """
        ) as? Bool == true
        session.preferences.showLineNumbers = false
        session.updatePreferences()
        try await waitFor("!document.querySelector('.monoleaf-source-number')", view: view)
        let independent = try await view
            .evaluateJavaScript("!!document.querySelector('.monoleaf-section-number')") as? Bool == true
        let contents = try contentsGutter(session)
        session.preferences.showSectionNumbers = false
        session.preferences.sections.inline = originalPlacement
        session.preferences.showLineNumbers = true
        session.updatePreferences()
        session.command(["type": "jump", "id": "3-three-forms"])
        try await waitFor("!!document.getElementById('3-three-forms')", view: view)
        return both && independent && contents
    }

    /// Exercise live replacement, including a highlight that crosses the hidden prefix.
    private static func replaceNumbers(_ session: ReaderSession, view: WKWebView) async throws
    {
        var preferences = session.preferences
        preferences.showSectionNumbers = true
        preferences.sections.hide = true
        preferences.sections.inline = true
        preferences.sections.scheme = "Mixed hierarchy"
        session.preferences = preferences
        try await waitFor(
            """
            (() => {
                const heading = document.getElementById('3-three-forms');
                const number = heading?.querySelector('.monoleaf-inline-number');
                return number && heading.innerText.trim() === 'A Three forms' &&
                    number.getBoundingClientRect().left === heading.getBoundingClientRect().left &&
                    ['fontFamily', 'fontSize', 'fontWeight', 'color'].every(
                        key => getComputedStyle(number)[key] === getComputedStyle(heading)[key]) &&
                    heading.querySelector('[hidden] mark')?.textContent === '3. ' &&
                    heading.querySelector(':scope > mark')?.textContent === 'Three forms';
            })()
            """,
            view: view
        )
        guard let heading = session.outline.first(where: {
                  $0.id == "3-three-forms"
              }),
              heading.title == "Three forms", heading.sectionNumber == "A"
        else
        {
            throw ReaderFailure.unavailable
        }
    }

    private static func trace(_ stage: String)
    {
        FileHandle.standardError.write(Data("Monoleaf review: \(stage)\n".utf8))
    }

    private static func checksPass(_ report: [String: Any], typography: Bool = true) -> Bool
    {
        (typography ? [
            "columnsAligned",
            "uniqueIDs",
            "validTableMarks",
            "monospaceCode",
            "separatePreambleLines",
            "sourceGutter"
        ] :
            ["columnsAligned", "uniqueIDs", "validTableMarks", "sourceGutter", "headingMarked"])
            .allSatisfy
            {
                report[$0] as? Bool == true
            }
    }

    private static func waitFor(_ condition: String, view: WKWebView) async throws
    {
        for _ in 0 ..< 80
        {
            if try await view.evaluateJavaScript(condition) as? Bool == true
            {
                return
            }
            try await Task.sleep(for: .milliseconds(100))
        }
        throw ReaderFailure.unavailable
    }

    private static func selectHeading(_ view: WKWebView) async throws
    {
        _ = try await view.evaluateJavaScript("""
            (() => {
                const range = document.createRange();
                range.setStart(document.getElementById('3-three-forms').firstChild, 0);
                range.setEnd(document.querySelector('thead'), 1);
                window.getSelection().removeAllRanges(); window.getSelection().addRange(range);
                document.dispatchEvent(new MouseEvent('mouseup', {bubbles:true}));
            })()
            """)
    }

    private static func geometry(_ view: WKWebView) async throws -> [String: Any]
    {
        let result = try await view.evaluateJavaScript("""
            (() => {
                const headers = [...document.querySelectorAll('thead th')].map(x => x.getBoundingClientRect());
                const cells = [...document.querySelectorAll('tbody tr:first-child td')].map(x => x.getBoundingClientRect());
                const ids = [...document.querySelectorAll('[id]')].map(x => x.id);
                const strong = [...document.querySelectorAll('p strong')];
                const code = document.querySelector('code');
                const font = code ? getComputedStyle(code).fontFamily : ''; 
                const label = document.querySelector('.monoleaf-line-number')?.textContent;
                return {
                    scrollY: window.scrollY, viewportHeight: window.innerHeight,
                    layout: window.Monoleaf.metrics().layout,
                    columnsAligned: headers.length === 3 && cells.length === 3 && headers.every((x,i) =>
                        Math.abs(x.left-cells[i].left) < 0.5 && Math.abs(x.width-cells[i].width) < 0.5),
                    columnLefts: headers.map(x => x.left), bodyLefts: cells.map(x => x.left),
                    uniqueIDs: new Set(ids).size === ids.length,
                    validTableMarks: !document.querySelector('table > mark, thead > mark, tbody > mark, tr > mark'),
                    monospaceCode: font.includes('monospace'), codeFont: font,
                    separatePreambleLines: strong.length >= 2 &&
                        strong[1].getBoundingClientRect().top > strong[0].getBoundingClientRect().top,
                    sourceGutter: /^\\d{3}$/.test(label || ''),
                    headingText: document.getElementById('3-three-forms')?.textContent,
                    headingMarked: !!document.getElementById('3-three-forms')?.querySelector('mark')
                };
            })()
            """)
        guard let report = result as? [String: Any]
        else
        {
            throw ReaderFailure.unavailable
        }
        return report
    }
}
