// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: 87b7d779-401c-4e7b-823b-653881961b3f
// COMPONENT: Native highlight recovery acceptance
// PURPOSE: Verify external edits, offscreen ambiguity, and source references through the actual worker bridge.
import Foundation
import WebKit

@MainActor enum ReviewReattachmentSmoke
{
    static func run(session: ReaderSession) async throws -> [String: Bool]
    {
        var report = try await consecutiveComments(session)
        let (file, view, annotation, changed) = try await prepareEditedFixture(session)
        let notes = try await session.readingNotesForExport()
        let location = notes.annotations.first?.anchors.first?.location
        let unique = location?.line == 1203 && location?.section.contains("Reattachment review") == true
        report["reattachedBeyondViewport"] = unique
        report["exportUsesCurrentSectionAndLine"] = unique
        report["ambiguousQuoteUnattached"] = try await verifyAmbiguity(
            session,
            view: view,
            file: file,
            source: changed,
            annotation: annotation
        )
        report["deletedQuoteUnattached"] = try await verifyDeletion(
            session,
            view: view,
            file: file,
            source: changed,
            annotation: annotation
        )
        report["savedAnchorPreserved"] = session.annotations.records.first?.anchors.first?.blockID == "block-1"
        report["boundedViewport"] = try await view
            .evaluateJavaScript("window.Monoleaf.metrics().mounted<=80") as? Bool == true
        return report
    }

    private static func consecutiveComments(_ session: ReaderSession) async throws -> [String: Bool]
    {
        let file = try fixture()
        let source = (1 ... 120).map
        {
            $0 == 2 ? "- **Passage** *two* in a list." : "Passage \($0) has unique text."
        }.joined(separator: "\n\n")
        try source.write(to: file, atomically: true, encoding: .utf8)
        session.open(file, folder: file.deletingLastPathComponent())
        guard let view = session.webView
        else
        {
            throw ReaderFailure.unavailable
        }
        try await waitDOM(view, "window.Monoleaf.metrics().blocks === 120 && !!document.querySelector('#block-0 p')")
        try await wait
        {
            session.annotations.ready
        }
        for (number, block) in [0, 1, 100].enumerated()
        {
            try await addComment(session, view: view, block: block, number: number + 1)
        }
        return try await verifyComments(session, view: view, file: file, source: source)
    }

    private static func verifyComments(_ session: ReaderSession, view: WKWebView, file: URL, source: String)
        async throws -> [String: Bool]
    {
        let saved = session.annotations.records
        let exported = try await session.readingNotesForExport()
        let attached = session.annotations.unresolvedIDs.isEmpty
        session.annotations.reload()
        await session.annotations.waitForLoad()
        session.navigateAnnotation(saved[1])
        try await waitDOM(view, "document.querySelector('#block-1 strong mark')?.title === 'Note 2'")
        return [
            "consecutiveCommentsAttached": attached,
            "commentsAfterReload": session.annotations.records.map(\.comment) == ["Note 1", "Note 2", "Note 3"],
            "commentLocations": exported.annotations.map
            {
                $0.anchors.first?.location?.line
            } == [1, 3, 201],
            "commentSourceUnchanged": try String(contentsOf: file, encoding: .utf8) == source
        ]
    }

    private static func addComment(_ session: ReaderSession, view: WKWebView, block: Int, number: Int) async throws
    {
        let selector = "#block-\(block)"
        if block > 1
        {
            session.command(["type": "jump", "id": "block-\(block)"])
            try await waitDOM(view, "!!document.querySelector('\(selector) p')")
        }
        _ = try await view.evaluateJavaScript("""
            (() => {
                const text = document.querySelector('\(selector) :is(p, strong)').firstChild;
                window.getSelection().setBaseAndExtent(text, 0, text, 7);
                document.dispatchEvent(new MouseEvent('mouseup', {bubbles: true}));
                document.getElementById('monoleaf-comment-selection').click();
            })()
            """)
        try await wait
        {
            session.annotations.records.count == number
        }
        var note = session.annotations.records[number - 1]
        note.comment = "Note \(number)"
        session.annotations.update(note)
        try await waitDOM(view, "document.querySelector('\(selector) mark')?.title === 'Note \(number)'")
        try await wait
        {
            !session.annotations.unresolvedIDs.contains(note.id)
        }
    }

    private static func prepareEditedFixture(_ session: ReaderSession) async throws
        -> (URL, WKWebView, ReadingAnnotation, String)
    {
        let file = try fixture()
        session.open(file, folder: file.deletingLastPathComponent())
        guard let view = session.webView
        else
        {
            throw ReaderFailure.unavailable
        }
        try await waitDOM(
            view,
            "!!document.getElementById('reattachment-review') && !!document.querySelector('#block-1 p')"
        )
        session.preferences.autoReload = false
        let annotation = try await createAnnotation(session, view: view)
        let inserted = (0 ..< 600).map
        {
            "Inserted paragraph \($0).\n\n"
        }.joined()
        let changed = "# Reattachment review\n\n" + inserted + "Before chosen phrase after.\n\n## End\n\nDone.\n"
        try changed.write(to: file, atomically: true, encoding: .utf8)
        session.refresh(reindexReferences: false)
        try await waitDOM(view, "window.Monoleaf.metrics().blocks===604")
        session.navigateAnnotation(annotation)
        try await waitDOM(view, "!!document.querySelector('#block-601 mark')")
        return (file, view, annotation, changed)
    }

    private static func fixture() throws -> URL
    {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent("monoleaf-reattach-\(UUID())")
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let file = folder.appendingPathComponent("Reading.md")
        try "# Reattachment review\n\nBefore chosen phrase after.\n\n## End\n\nDone.\n"
            .write(to: file, atomically: false, encoding: .utf8)
        return file
    }

    private static func createAnnotation(_ session: ReaderSession, view: WKWebView) async throws -> ReadingAnnotation
    {
        try await wait
        {
            session.annotations.ready
        }
        _ = try await view.evaluateJavaScript("""
            (()=>{
                const range=document.createRange();
                range.selectNodeContents(document.querySelector('#block-1 p'));
                window.getSelection().removeAllRanges();window.getSelection().addRange(range);
                document.dispatchEvent(new MouseEvent('mouseup',{bubbles:true}));
            })()
            """)
        try await wait
        {
            session.annotations.selection.count == 1
        }
        session.annotations.addSelection()
        guard await session.annotations.drain(), let annotation = session.annotations.records.first
        else
        {
            throw ReaderFailure.unavailable
        }
        return annotation
    }

    private static func verifyAmbiguity(
        _ session: ReaderSession,
        view: WKWebView,
        file: URL,
        source: String,
        annotation: ReadingAnnotation
    ) async throws -> Bool
    {
        let duplicate = source + "\nBefore chosen phrase after.\n"
        try duplicate.write(to: file, atomically: true, encoding: .utf8)
        session.refresh(reindexReferences: false)
        try await waitDOM(view, "window.Monoleaf.metrics().blocks===605")
        session.navigateAnnotation(annotation)
        try await wait
        {
            session.message.contains("more than one matching location")
        }
        let notes = try await session.readingNotesForExport()
        let unchanged = try String(contentsOf: file, encoding: .utf8) == duplicate
        let noMark = try await view.evaluateJavaScript("document.querySelector('mark')===null") as? Bool == true
        return notes.annotations.first?.anchors.first?.location == nil && unchanged && noMark &&
            session.annotations.unresolvedIDs.contains(annotation.id)
    }

    private static func verifyDeletion(
        _ session: ReaderSession,
        view: WKWebView,
        file: URL,
        source: String,
        annotation: ReadingAnnotation
    ) async throws -> Bool
    {
        let deleted = source.replacingOccurrences(of: "Before chosen phrase after.\n\n", with: "")
        try deleted.write(to: file, atomically: true, encoding: .utf8)
        session.refresh(reindexReferences: false)
        try await waitDOM(view, "window.Monoleaf.metrics().blocks===603")
        session.navigateAnnotation(annotation)
        try await wait
        {
            session.message.contains("no longer matches")
        }
        let notes = try await session.readingNotesForExport()
        let unchanged = try String(contentsOf: file, encoding: .utf8) == deleted
        return notes.annotations.first?.anchors.first?.location == nil && unchanged &&
            session.annotations.unresolvedIDs.contains(annotation.id)
    }

    private static func wait(_ condition: () -> Bool) async throws
    {
        for _ in 0 ..< 150
        {
            if condition()
            {
                return
            }
            try await Task.sleep(for: .milliseconds(100))
        }
        throw ReaderFailure.unavailable
    }

    private static func waitDOM(_ view: WKWebView, _ condition: String) async throws
    {
        for _ in 0 ..< 150
        {
            if try await view.evaluateJavaScript(condition) as? Bool == true
            {
                return
            }
            try await Task.sleep(for: .milliseconds(100))
        }
        throw ReaderFailure.unavailable
    }
}
