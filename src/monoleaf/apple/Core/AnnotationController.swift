// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: 49151397-6ed9-4775-b591-74af289c5200
// COMPONENT: Native reading annotations
// PURPOSE: Keep highlights, comments, and notes separate from source Markdown.
// FLOW: Native action -> ordered local persistence -> reader decoration.

import Foundation
import Combine

/// Ordered writes preserve each edit. A failed draft stays visible and prevents silent document closure.
@MainActor
final class AnnotationController: ObservableObject
{
    @Published private(set) var records: [ReadingAnnotation] = []
    @Published private(set) var text = ""
    @Published private(set) var format = "markdown"
    @Published private(set) var ready = false
    @Published private(set) var pending = 0
    @Published private(set) var notesDirty = false
    @Published private(set) var error: String?
    private(set) var hasFailedEdits = false
    @Published var selection: [TextAnchor] = []
    @Published var shown = false
    {
        didSet
        {
            if shown != oldValue
            {
                sidebarLayoutChanged?(true)
            }
            if !shown
            {
                commentFocusID = nil
            }
        }
    }

    @Published var selectedID: String?
    @Published var commentFocusID: String?
    @Published var color = "yellow"
    /// Only confirmed failures need a warning. New comments await a whole-document check.
    @Published var unresolvedIDs: Set<String> = []
    @Published var inspectorTab = "Annotations"
    {
        didSet
        {
            if inspectorTab != oldValue
            {
                sidebarLayoutChanged?(false)
            }
        }
    }

    var sidebarLayoutChanged: ((Bool) -> Void)?
    @Published var annotationQuery = ""
    @Published var collapsedIDs: Set<String> = []
    @Published var commentHeights: [String: Double] = [:]
    @Published var revealToken = UUID()
    @Published var noteQuery = ""
    {
        didSet { refreshNoteMatches(selectFirst: true) }
    }

    @Published private(set) var noteMatches: [NSRange] = []
    @Published private(set) var noteSelection: NSRange?
    @Published private(set) var noteSelectionGeneration = UUID()
    @Published var noteSearchFocus = UUID()
    var notesEditorFocused = false
    var notesSearchFocused = false
    var noteMatchIndex = -1
    var changed: (() -> Void)?
    var identityProvider: (() -> AnnotationIdentity?)?
    @Published private(set) var bulkOperation = false
    private var undoAnnotations: [ReadingAnnotation]?
    private var undoExportSnapshot: ReadingCleanupSnapshot?
    var currentNotes: ReadingNotes
    {
        ReadingNotes(annotations: records, text: text, format: format)
    }

    var canUndoExportCleanup: Bool
    {
        guard let snapshot = undoExportSnapshot
        else
        {
            return false
        }
        return pending == 0 && !notesDirty && !bulkOperation && snapshot.matches(currentNotes, cleared: true)
    }

    var canUndoClear: Bool
    {
        undoAnnotations != nil && records.isEmpty && !bulkOperation && pending == 0
    }

    var commentChanged: ((ReadingAnnotation) -> Void)?
    private(set) var store: AnnotationStore?
    private var document = ""
    private var path = ""
    private var generation = UUID()
    var documentToken: UUID
    {
        generation
    }

    private var tail: Task<Void, Never>?
    private var loading: Task<Void, Never>?
    private var noteTimer: Task<Void, Never>?
    private var queuedText = ""

    init(databaseURL: URL? = nil, initializationError: Error? = nil)
    {
        do
        {
            if let initializationError
            {
                throw initializationError
            }
            let testing = ProcessInfo.processInfo.arguments.contains("--smoke-test") ||
                ProcessInfo.processInfo.arguments.contains("--demo")
            let base: URL
            if databaseURL != nil || testing
            {
                base = FileManager.default.temporaryDirectory.appendingPathComponent("monoleaf-notes-\(UUID())")
            }
            else
            {
                base = try ReadingDataDirectory.prepare(in: .applicationSupportDirectory)
            }
            store = try AnnotationStore(url: databaseURL ?? base.appendingPathComponent("annotations.sqlite"))
        }
        catch
        {
            self.error = error.localizedDescription
        }
    }

    func open(document: String, path: String)
    {
        self.document = document
        self.path = path
        generation = UUID()
        selection = []
        unresolvedIDs = []
        selectedID = nil
        commentFocusID = nil
        records = []
        undoAnnotations = nil
        undoExportSnapshot = nil
        commentHeights = [:]
        text = ""
        collapsedIDs = []
        annotationQuery = ""
        noteQuery = ""
        ready = false
        reload()
    }

    /// Keep drafts, selection, and pending edits while an atomic replacement changes filesystem identity.
    func adoptIdentity(_ identity: String, path: String)
    {
        guard document != identity, self.path == path, !document.isEmpty
        else
        {
            return
        }
        noteTimer?.cancel()
        queueNotes()
        let loading = loading
        enqueue
        {
            await loading?.value
            try await $0.identify(document: identity, path: path)
        }
        document = identity
    }

    /// Call only after drain succeeds, so an empty workspace cannot display or edit the previous file's notes.
    func detach()
    {
        loading?.cancel()
        noteTimer?.cancel()
        generation = UUID()
        document = ""
        path = ""
        records = []
        undoAnnotations = nil
        undoExportSnapshot = nil
        commentHeights = [:]
        text = ""
        queuedText = ""
        selection = []
        selectedID = nil
        unresolvedIDs = []
        collapsedIDs = []
        annotationQuery = ""
        noteQuery = ""
        ready = false
        error = nil
        hasFailedEdits = false
    }

    func reload()
    {
        noteTimer?.cancel()
        notesDirty = false
        guard let store
        else
        {
            return
        }
        let id = document
        let file = path
        let ticket = generation
        let previous = tail
        loading = Task
        {
            await previous?.value
            do
            {
                let saved = try await store.load(document: id, path: file)
                guard ticket == generation
                else
                {
                    return
                }
                records = saved.annotations
                text = saved.text
                refreshNoteMatches(selectFirst: false)
                format = saved.format
                queuedText = saved.text
                notesDirty = false
                error = nil
                hasFailedEdits = false
                ready = true
                changed?()
            }
            catch
            {
                if ticket == generation
                {
                    self.error = error.localizedDescription
                }
            }
        }
    }

    func waitForLoad() async
    {
        await loading?.value
    }

    func addSelection(focusComment: Bool = false)
    {
        guard ready, !selection.isEmpty
        else
        {
            return
        }
        let annotation = ReadingAnnotation(anchors: selection, color: color)
        update(annotation)
        annotationQuery = ""
        selectAnnotation(annotation.id)
        commentFocusID = focusComment ? annotation.id : nil
        selection = []
    }

    func update(_ value: ReadingAnnotation)
    {
        guard ready, !bulkOperation
        else
        {
            return
        }
        undoAnnotations = nil
        undoExportSnapshot = nil
        var annotation = value
        annotation.updatedAt = Date().timeIntervalSince1970
        let previous = records.first
        {
            $0.id == annotation.id
        }
        annotation.createdAt = previous?.createdAt ?? annotation.createdAt
        annotation.createdIdentity = previous?.createdIdentity ?? (previous == nil ? identityProvider?() : nil)
        annotation.updatedIdentity = identityProvider?()
        if let index = records.firstIndex(where: {
            $0.id == annotation.id
        })
        {
            records[index] = annotation
        }
        else
        {
            records.append(annotation)
        }
        let id = document
        let file = path
        let savedAnnotation = annotation
        enqueue
        {
            try await $0.put(savedAnnotation, expected: previous, document: id, path: file)
        }
        if previous?.anchors != annotation.anchors || previous?.color != annotation.color
        {
            changed?()
        }
        else if previous?.comment != annotation.comment
        {
            commentChanged?(annotation)
        }
    }

    func remove(_ annotation: ReadingAnnotation)
    {
        guard !bulkOperation
        else
        {
            return
        }
        undoAnnotations = nil
        undoExportSnapshot = nil
        records.removeAll
        {
            $0.id == annotation.id
        }
        let id = document
        let file = path
        enqueue
        {
            try await $0.remove(annotation.id, document: id, path: file)
        }
        changed?()
    }

    /// The inspector confirms scope before invoking this durable, undoable operation.
    func clearAllAnnotations()
    {
        guard ready, !bulkOperation, pending == 0, !records.isEmpty
        else
        {
            return
        }
        let snapshot = records
        let ticket = generation
        let id = document
        let file = path
        bulkOperation = true
        enqueue(onSuccess: { [weak self] in
            guard let self, generation == ticket
            else
            {
                return
            }
            records = []
            undoAnnotations = snapshot
            changed?()
        }, onCompletion: { [weak self] in
            self?.bulkOperation = false
        })
        {
            try await $0.removeAll(expected: snapshot, document: id, path: file)
        }
    }

    func undoClearAnnotations()
    {
        guard ready, !bulkOperation, pending == 0, let snapshot = undoAnnotations, records.isEmpty
        else
        {
            return
        }
        let ticket = generation
        let id = document
        let file = path
        bulkOperation = true
        enqueue(onSuccess: { [weak self] in
            guard let self, generation == ticket
            else
            {
                return
            }
            records = snapshot
            undoAnnotations = nil
            undoExportSnapshot = nil
            changed?()
        }, onCompletion: { [weak self] in
            self?.bulkOperation = false
        })
        {
            try await $0.restoreAll(snapshot, document: id, path: file)
        }
    }

    func clearExportedData(_ snapshot: ReadingCleanupSnapshot) -> Bool
    {
        guard ready, !bulkOperation, pending == 0, !notesDirty, !hasFailedEdits,
              snapshot.documentToken == generation, snapshot.matches(currentNotes), snapshot.hasData
        else
        {
            return false
        }
        replaceExportData(snapshot, undo: false)
        return true
    }

    func undoExportCleanup()
    {
        guard canUndoExportCleanup, let snapshot = undoExportSnapshot
        else
        {
            return
        }
        replaceExportData(snapshot, undo: true)
    }

    private func replaceExportData(_ snapshot: ReadingCleanupSnapshot, undo: Bool)
    {
        let expected = undo ? snapshot.cleared : snapshot.notes
        let replacement = undo ? snapshot.notes : snapshot.cleared
        let ticket = generation
        let id = document
        let file = path
        bulkOperation = true
        applyExportData(replacement, snapshot: snapshot)
        enqueue(onSuccess: { [weak self] in
            guard let self, generation == ticket
            else
            {
                return
            }
            undoExportSnapshot = undo ? nil : snapshot
        }, onCompletion: { [weak self] in
            self?.bulkOperation = false
        }, onFailure: { [weak self] in
            guard let self, generation == ticket
            else
            {
                return
            }
            let current = currentNotes
            if !snapshot.includeAnnotations || current.annotations == replacement.annotations
            {
                if snapshot.includeAnnotations
                {
                    records = expected.annotations
                }
            }
            if snapshot.includeNotes && current.text == replacement.text
            {
                text = expected.text
                queuedText = expected.text
            }
            undoExportSnapshot = nil
            changed?()
        })
        {
            try await $0.replaceExportedData(
                replacement,
                expected: expected,
                includeAnnotations: snapshot.includeAnnotations,
                includeNotes: snapshot.includeNotes,
                document: id,
                path: file
            )
        }
    }

    private func applyExportData(_ value: ReadingNotes, snapshot: ReadingCleanupSnapshot)
    {
        if snapshot.includeAnnotations
        {
            records = value.annotations
            collapsedIDs = []
            selectedID = nil
        }
        if snapshot.includeNotes
        {
            noteTimer?.cancel()
            text = value.text
            format = value.format
            queuedText = value.text
            notesDirty = false
            refreshNoteMatches(selectFirst: false)
        }
        changed?()
    }

    func editNotes(_ value: String, format: String? = nil)
    {
        guard ready
        else
        {
            return
        }
        text = value
        refreshNoteMatches(selectFirst: false)
        if let format
        {
            self.format = format
        }
        notesDirty = true
        noteTimer?.cancel()
        noteTimer = Task
        {
            do
            {
                try await Task.sleep(for: .milliseconds(300))
            }
            catch
            {
                return
            }
            queueNotes()
        }
    }

    private func queueNotes()
    {
        guard ready, notesDirty
        else
        {
            return
        }
        let previous = queuedText
        let value = text
        let kind = format
        let id = document
        let file = path
        queuedText = value
        notesDirty = false
        enqueue
        {
            try await $0.writeNotes(value, format: kind, expected: previous, document: id, path: file)
        }
    }

    /// The explicit retry button lets this draft replace the latest stored note after a conflict.
    func retryDraft()
    {
        let id = document
        let file = path
        let draft = ReadingNotes(annotations: records, text: text, format: format)
        noteTimer?.cancel()
        notesDirty = false
        enqueue(recovering: true)
        {
            let saved = try await $0.load(document: id, path: file)
            try await $0.writeNotes(draft.text, format: draft.format, expected: saved.text, document: id, path: file)
            for annotation in saved.annotations where !draft.annotations.contains(where: {
                $0.id == annotation.id
            })
            {
                try await $0.remove(annotation.id, document: id, path: file)
            }
            for annotation in draft.annotations
            {
                try await $0.put(annotation, document: id, path: file)
            }
        }
    }

    func drain() async -> Bool
    {
        while true
        {
            noteTimer?.cancel()
            queueNotes()
            await tail?.value
            if pending == 0 && !notesDirty
            {
                return !hasFailedEdits
            }
        }
    }

    private func enqueue(
        recovering: Bool = false,
        onSuccess: (() -> Void)? = nil, onCompletion: (() -> Void)? = nil, onFailure: (() -> Void)? = nil,
        _ operation: @escaping @Sendable (AnnotationStore) async throws -> Void
    )
    {
        guard let store
        else
        {
            return
        }
        let previous = tail
        pending += 1
        tail = Task
        {
            await previous?.value
            do
            {
                try await operation(store)
                onSuccess?()
                if recovering
                {
                    error = nil
                    hasFailedEdits = false
                    queuedText = text
                }
            }
            catch
            {
                onFailure?()
                self.error = error.localizedDescription
                hasFailedEdits = true
                shown = true
            }
            pending -= 1
            onCompletion?()
        }
    }

    func updateNoteMatches(_ ranges: [NSRange])
    {
        noteMatches = ranges
    }

    func selectNoteRange(_ range: NSRange?)
    {
        noteSelection = range
        noteSelectionGeneration = UUID()
    }
}
