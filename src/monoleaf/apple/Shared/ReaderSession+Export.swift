// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: 07758b38-4599-45dd-85bd-4164256c401a
// COMPONENT: Export source resolution
// PURPOSE: Resolve saved quotations against the loaded document before explicit export.
import Foundation
import WebKit

extension ReaderSession
{
    func readingNotesForExport(
        includeAnnotations: Bool = true, requireSource: Bool = true,
        capture: ((ReadingNotes) -> Void)? = nil
    ) async throws -> ReadingNotes
    {
        guard url != nil, await annotations.drain()
        else
        {
            throw ReaderFailure.unavailable
        }
        let ticket = documentEpoch
        capture?(annotations.currentNotes)
        var notes = ReadingNotes(
            annotations: includeAnnotations ? annotations.records : [],
            text: annotations.text,
            format: annotations.format
        )
        if !requireSource
        {
            return notes
        }
        guard let webView
        else
        {
            throw ReaderFailure.unavailable
        }
        let payload = try JSONSerialization.jsonObject(with: JSONEncoder().encode(notes.annotations))
        let result = try await webView.callAsyncJavaScript(
            "return await window.Monoleaf.exportLocations(records)",
            arguments: ["records": payload], in: nil, contentWorld: .page
        )
        guard ticket == documentEpoch, let object = result as? [String: Any],
              let resolved = object["annotations"], let hash = object["sourceHash"] as? String
        else
        {
            throw AnnotationFailure.sourceChanged
        }
        notes.annotations = try JSONDecoder().decode(
            [ReadingAnnotation].self, from: JSONSerialization.data(withJSONObject: resolved)
        )
        notes.sourceHash = hash
        return notes
    }

    func writeReadingData(source: URL, destination: URL, options: ReadingExportOptions) async throws
    {
        let needsSource = !options.dataOnly || (options.includeAnnotations && !annotations.records.isEmpty)
        var cleanup: ReadingCleanupSnapshot?
        let notes = try await readingNotesForExport(
            includeAnnotations: options.includeAnnotations, requireSource: needsSource,
            capture: { original in
                cleanup = ReadingCleanupSnapshot(
                    notes: original,
                    includeAnnotations: options.includeAnnotations,
                    includeNotes: options.includeNotes,
                    documentToken: self.annotations.documentToken,
                    filename: source.lastPathComponent
                )
            }
        )
        let sameFile = source.resolvingSymlinksInPath().standardizedFileURL ==
            destination.resolvingSymlinksInPath().standardizedFileURL
        let output = exportURL(source: source, destination: destination)
        let input = sameFile ? output : source
        let accessing = output.startAccessingSecurityScopedResource()
        defer
        {
            if accessing
            {
                output.stopAccessingSecurityScopedResource()
            }
        }
        try await Task.detached(priority: .userInitiated)
        {
            try AnnotationExportWriter.write(source: input, destination: output, notes: notes, options: options)
        }.value
        message = "Exported reading data to \(destination.lastPathComponent)."
        if sameFile, url?.resolvingSymlinksInPath() == source.resolvingSymlinksInPath()
        {
            // Create the grant after atomic replacement so it refers to the new file identity.
            if let grant = writableBookmark(output)
            {
                state?.writeBookmark = grant
                checkpoint()
            }
            if let cleanup
            {
                await readingDataWasWrittenBack(cleanup)
            }
            refresh(reindexReferences: false)
        }
    }
}
