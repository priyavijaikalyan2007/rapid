// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: 12c193b3-7758-47ea-a972-9d25260d3833
// COMPONENT: Native export acceptance
// PURPOSE: Verify actual renderer locations through copy, inline replacement, and selective sidecar output.
import Foundation
import WebKit

@MainActor enum ReviewExportSmoke
{
    static func run(session: ReaderSession, source: URL, notes: ReadingNotes) async throws -> [String: Any]
    {
        let original = try Data(contentsOf: source)
        let copy = source.deletingLastPathComponent().appendingPathComponent("Inline copy.md")
        var selected = notes
        selected.text = "A native export note."
        if !selected.annotations
            .isEmpty
        {
            selected.annotations[0].comment = "A comment about the highlighted heading."
        }
        let options = ReadingExportOptions(layout: .inline)
        try AnnotationExportWriter.write(source: source, destination: copy, notes: selected, options: options)
        let first = try String(contentsOf: copy, encoding: .utf8)
        let clean = try GeneratedReadingSections.clean(first).text
        let originalPreserved = Data(clean.utf8) == original
        session.open(copy, folder: copy.deletingLastPathComponent())
        try await waitForDocument(copy, session: session)
        guard let annotation = selected.annotations.first
        else
        {
            throw ReaderFailure.unavailable
        }
        session.annotations.update(annotation)
        session.annotations.editNotes(selected.text)
        guard await session.annotations.drain()
        else
        {
            throw ReaderFailure.unavailable
        }
        let resolved = try await session.readingNotesForExport()
        try AnnotationExportWriter.write(source: copy, destination: copy, notes: resolved, options: options)
        let repeated = try String(contentsOf: copy, encoding: .utf8)
        let sidecar = copy.deletingLastPathComponent().appendingPathComponent("Notes only.md")
        try AnnotationExportWriter.write(
            source: copy,
            destination: sidecar,
            notes: resolved,
            options: ReadingExportOptions(includeAnnotations: false, dataOnly: true)
        )
        let sidecarText = try String(contentsOf: sidecar, encoding: .utf8)
        let oneHighlight = try await session.webView?.evaluateJavaScript(
            """
            document.querySelectorAll('mark[data-annotation]').length === 1 && \
            !document.querySelector('[data-generated=true] mark')
            """
        ) as? Bool == true
        let cleanup = try await cleanupChecks(session: session, source: copy)
        let unchanged = try Data(contentsOf: source) == original
        var result: [String: Any] = [
            "sourcePreserved": originalPreserved && unchanged,
            "repeatInlineExportStable": first == repeated,
            "onlyOriginalHighlighted": oneHighlight,
            "notesOnlySidecar": sidecarText.contains("A native export note.") && !sidecarText
                .contains("### Annotation"),
            "inlineComment": first.contains("> **Comment:**\n> \n> A comment about the highlighted heading\\."),
            "exportCleanup": cleanup.values.allSatisfy
            {
                $0
            }
        ]
        result.merge(try await boxedEntries(session: session, folder: copy.deletingLastPathComponent()))
        { _, new in
            new
        }
        for (key, value) in cleanup
        {
            result[key] = value
        }
        return result
    }

    private static func boxedEntries(session: ReaderSession, folder: URL) async throws -> [String: Bool]
    {
        let file = folder.appendingPathComponent("Boxed entries.md")
        var checks: [String: Bool] = [:]
        for layout in [ReadingExportLayout.inline, .endSection]
        {
            let text = try boxFixture(layout: layout)
            try text.write(to: file, atomically: true, encoding: .utf8)
            session.open(file)
            try await waitForDocument(file, session: session)
            session.preferences.exportBorderWidth = 0.5
            session.updatePreferences()
            for mode in ["light", "dark"]
            {
                session.command(["type": "appearance", "mode": mode])
                try await Task.sleep(for: .milliseconds(150))
                for (key, value) in try await boxGeometry(session)
                {
                    checks["\(layout.rawValue)-\(mode)-\(key)"] = value
                }
            }
        }
        return checks
    }

    private static func boxFixture(layout: ReadingExportLayout) throws -> String
    {
        let source = "# Export boxes\n\nSynthetic source.\n\n"
        let anchor = TextAnchor(
            blockID: "block-1",
            quote: "Synthetic",
            prefix: "",
            suffix: " source.",
            start: 0,
            location: SourceLocation(line: 3, endLine: 3, section: "Export boxes")
        )
        let notes = ReadingNotes(
            annotations: [ReadingAnnotation(anchors: [anchor], comment: "A complete comment.")],
            text: "A **Markdown** note.",
            sourceHash: DocumentStamp.make(source)
        )
        return try ReadingExportOptions(layout: layout).render(source: source, notes: notes)
    }

    private static func boxGeometry(_ session: ReaderSession) async throws -> [String: Bool]
    {
        let result = try await session.webView?.evaluateJavaScript(
            """
            (() => {
                const annotation = document.querySelector('.monoleaf-export-annotation');
                const notes = document.querySelector('.monoleaf-export-notes');
                if (!annotation || !notes) return { annotationMounted: !!annotation, notesMounted: !!notes };
                const a = getComputedStyle(annotation), n = getComputedStyle(notes);
                return {
                    fullOutline: a.borderTopStyle === 'solid',
                    fractionalAnnotationBorder: a.borderTopWidth === '0.5px',
                    fractionalNotesBorder: n.borderTopWidth === '0.5px',
                    distinctBackgrounds: a.backgroundColor !== n.backgroundColor,
                    containsQuote: annotation.textContent.includes('Highlighted text:'),
                    containsComment: annotation.textContent.includes('A complete comment.'),
                    containsNotes: notes.textContent.includes('A Markdown note.')
                };
            })()
            """
        )
        return result as? [String: Bool] ?? ["geometryUnavailable": false]
    }

    private static func cleanupChecks(session: ReaderSession, source: URL) async throws -> [String: Bool]
    {
        session.preferences.autoReload = false
        let original = session.annotations.currentNotes
        let options = ReadingExportOptions(includeAnnotations: false)
        session.preferences.exportCleanup = .always
        let copy = source.deletingLastPathComponent().appendingPathComponent("Cleanup copy.md")
        try await session.writeReadingData(source: source, destination: copy, options: options)
        let copyKept = session.annotations.currentNotes == original
        let copyDidNotGrant = session.state?.writeBookmark == nil
        var rejected = false
        do
        {
            try await session.writeReadingData(
                source: source,
                destination: source.appendingPathComponent("invalid.md"),
                options: options
            )
        }
        catch
        {
            rejected = true
        }
        let failedKept = rejected && session.annotations.currentNotes == original
        session.preferences.exportCleanup = .never
        try await session.writeReadingData(source: source, destination: source, options: options)
        try await waitForDocument(source, session: session)
        let neverKept = session.annotations.currentNotes == original
        let writeGrant = session.state?.writeBookmark
        let retainedGrant = writeGrant != nil && session.resolve(writeGrant)?.resolvingSymlinksInPath() ==
            source.resolvingSymlinksInPath()
        let persistedGrant = await persistedWriteGrant(session: session, source: source, expected: writeGrant)
        let other = source.deletingLastPathComponent().appendingPathComponent("Unapproved.md")
        let unrelated = session.exportURL(source: other, destination: other) == other
        let copyUnchanged = session.exportURL(source: source, destination: copy) == copy
        session.preferences.exportCleanup = .ask
        try await session.writeReadingData(source: source, destination: source, options: options)
        try await waitForDocument(source, session: session)
        let asked = session.pendingExportCleanup != nil && session.annotations.currentNotes == original
        // Dismissing Ask leaves both local fields intact.
        session.pendingExportCleanup = nil
        let canceledKept = session.annotations.currentNotes == original
        session.preferences.exportCleanup = .always
        try await session.writeReadingData(source: source, destination: source, options: options)
        try await waitForDocument(source, session: session)
        let cleared = session.annotations.text.isEmpty && session.annotations.records == original.annotations &&
            session.annotations.canUndoExportCleanup
        session.annotations.undoExportCleanup()
        let restored = await session.annotations.drain() && session.annotations.currentNotes == original
        session.preferences.exportCleanup = .ask
        try await session.writeReadingData(source: source, destination: source, options: options)
        try await waitForDocument(source, session: session)
        guard let snapshot = session.pendingExportCleanup
        else
        {
            throw ReaderFailure.unavailable
        }
        session.annotations.editNotes("A newer note after write-back")
        await session.clearExportedData(snapshot)
        let newerKept = session.annotations.text == "A newer note after write-back"
        return [
            "copyKeepsData": copyKept,
            "copyDoesNotRetainWriteGrant": copyDidNotGrant,
            "explicitWriteBackRetainsGrant": retainedGrant,
            "durableWriteGrantRestores": persistedGrant,
            "unrelatedPathCannotUseWriteGrant": unrelated,
            "copyKeepsItsDestination": copyUnchanged,
            "failedWriteKeepsData": failedKept,
            "neverKeepsData": neverKept,
            "askKeepsUntilConfirmed": asked,
            "dismissAskKeepsData": canceledKept,
            "alwaysClearsOnlyExportedFields": cleared,
            "undoRestoresData": restored,
            "newerDraftSurvives": newerKept
        ]
    }

    private static func persistedWriteGrant(
        session: ReaderSession, source: URL, expected: Data?
    ) async -> Bool
    {
        guard let expected, let store = session.store
        else
        {
            return false
        }
        for _ in 0 ..< 100
        {
            if let saved = try? store.state(id: session.state?.id ?? "", path: source.path),
               saved.writeBookmark == expected
            {
                // A stale tab position must not discard the newer explicit write grant.
                var stale = saved
                stale.writeBookmark = nil
                stale.updatedAt = 0
                return ReadingState.latestForRestore(snapshot: stale, stored: saved)?.writeBookmark == expected
            }
            try? await Task.sleep(for: .milliseconds(25))
        }
        return false
    }

    private static func waitForDocument(_ file: URL, session: ReaderSession) async throws
    {
        for _ in 0 ..< 80
        {
            if session.url == file.resolvingSymlinksInPath(), !session.isLoading, session.annotations.ready
            {
                return
            }
            if session.url == file, !session.isLoading, session.annotations.ready
            {
                return
            }
            try await Task.sleep(for: .milliseconds(100))
        }
        throw ReaderFailure.unavailable
    }
}
