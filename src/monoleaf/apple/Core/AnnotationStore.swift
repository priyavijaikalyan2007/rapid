// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: 21567cfb-f635-4ae6-ac07-2c0a0dc7fb41
// COMPONENT: Monoleaf local annotations
// PURPOSE: Persist reading data separately from Markdown source.
// FLOW: Validated reading action -> local store -> native view.

import Foundation

/// Actor isolation keeps note writes off the main actor. SQLite also serializes separate windows and connections.
actor AnnotationStore
{
    let database: SQLiteDatabase
    nonisolated let storagePath: String

    init(url: URL) throws
    {
        let db = try SQLiteDatabase(url: url)
        let version = try db.execute("PRAGMA user_version").first?.first.flatMap(Int.init) ?? 0
        guard version <= 1
        else
        {
            throw AnnotationFailure.unsupportedVersion
        }
        try db.execute("PRAGMA foreign_keys=ON")
        try db.execute("PRAGMA journal_mode=WAL")
        try db.transaction
        {
            try db.execute("""
                CREATE TABLE IF NOT EXISTS documents (
                    id TEXT PRIMARY KEY, path TEXT NOT NULL UNIQUE, notes TEXT NOT NULL DEFAULT '',
                    format TEXT NOT NULL DEFAULT 'markdown')
                """)
            try db.execute("""
                CREATE TABLE IF NOT EXISTS annotations (
                    document_id TEXT NOT NULL REFERENCES documents(id) ON UPDATE CASCADE ON DELETE CASCADE,
                    id TEXT NOT NULL, payload TEXT NOT NULL, PRIMARY KEY(document_id, id))
                """)
            try db.execute("PRAGMA user_version=1")
        }
        database = db
        storagePath = url.standardizedFileURL.path
    }

    /// Rekey metadata and its cascading annotation rows without reading or replacing note content.
    func identify(document: String, path: String) throws
    {
        try database.transaction
        {
            try ensure(document, path)
        }
        notifyDataChanged()
    }

    func load(document: String, path: String) throws -> ReadingNotes
    {
        try database.transaction
        {
            try ensure(document, path)
            let row = try database.execute("SELECT notes, format FROM documents WHERE id=?", [document]).first!
            let values = try database.execute(
                "SELECT payload FROM annotations WHERE document_id=? ORDER BY rowid",
                [document]
            )
            return try ReadingNotes(
                annotations: values.map
                {
                    try JSONDecoder().decode(ReadingAnnotation.self, from: Data($0[0].utf8))
                },
                text: row[0],
                format: row[1]
            )
        }
    }

    func put(_ annotation: ReadingAnnotation, expected: ReadingAnnotation? = nil, document: String, path: String) throws
    {
        try annotation.validate()
        let payload = String(decoding: try JSONEncoder().encode(annotation), as: UTF8.self)
        try database.transaction
        {
            try ensure(document, path)
            if let expected
            {
                let previous = try database.execute(
                    "SELECT payload FROM annotations WHERE document_id=? AND id=?",
                    [document, annotation.id]
                ).first?[0]
                guard let previous,
                      try JSONDecoder().decode(ReadingAnnotation.self, from: Data(previous.utf8)) == expected
                else
                {
                    throw AnnotationFailure.notesConflict
                }
            }
            try database.execute("""
                INSERT INTO annotations VALUES(?,?,?) ON CONFLICT(document_id,id) DO UPDATE SET payload=excluded.payload
                """, [document, annotation.id, payload])
        }
        notifyDataChanged()
    }

    func remove(_ id: String, document: String, path: String) throws
    {
        try database.transaction
        {
            try ensure(document, path)
            try database.execute("DELETE FROM annotations WHERE document_id=? AND id=?", [document, id])
        }
        notifyDataChanged()
    }

    func writeNotes(_ text: String, format: String, expected: String, document: String, path: String) throws
    {
        guard text.utf8.count <= 1024 * 1024, ["plain", "markdown"].contains(format)
        else
        {
            throw AnnotationFailure.invalidData
        }
        try database.transaction
        {
            try ensure(document, path)
            let previous = try database.execute("SELECT notes FROM documents WHERE id=?", [document]).first?[0]
            guard previous == expected
            else
            {
                throw AnnotationFailure.notesConflict
            }
            try database.execute("UPDATE documents SET notes=?, format=? WHERE id=?", [text, format, document])
        }
        notifyDataChanged()
    }

    /// Clear exactly the reviewed set. Concurrent edits reject the entire transaction.
    func removeAll(expected: [ReadingAnnotation], document: String, path: String) throws
    {
        try replaceAnnotations([], expected: expected, document: document, path: path)
    }

    /// Undo a clear only while the document remains empty, so another reader's changes survive.
    func restoreAll(_ annotations: [ReadingAnnotation], document: String, path: String) throws
    {
        guard Set(annotations.map(\.id)).count == annotations.count
        else
        {
            throw AnnotationFailure.invalidData
        }
        try annotations.forEach
        {
            try $0.validate()
        }
        try replaceAnnotations(annotations, expected: [], document: document, path: path)
    }

    private func replaceAnnotations(
        _ annotations: [ReadingAnnotation], expected: [ReadingAnnotation], document: String, path: String
    ) throws
    {
        try database.transaction
        {
            try ensure(document, path)
            let current = try database.execute(
                "SELECT payload FROM annotations WHERE document_id=? ORDER BY rowid",
                [document]
            )
            .map
            {
                try JSONDecoder().decode(ReadingAnnotation.self, from: Data($0[0].utf8))
            }
            guard current == expected
            else
            {
                throw AnnotationFailure.notesConflict
            }
            try database.execute("DELETE FROM annotations WHERE document_id=?", [document])
            for value in annotations
            {
                let payload = String(decoding: try JSONEncoder().encode(value), as: UTF8.self)
                try database.execute("INSERT INTO annotations VALUES(?,?,?)", [document, value.id, payload])
            }
        }
        notifyDataChanged()
    }

    /// Replace only exported fields, conditioned on their unchanged snapshot.
    func replaceExportedData(
        _ replacement: ReadingNotes, expected: ReadingNotes,
        includeAnnotations: Bool, includeNotes: Bool, document: String, path: String
    ) throws
    {
        if includeNotes
        {
            guard replacement.text.utf8.count <= 1024 * 1024, ["plain", "markdown"].contains(replacement.format)
            else
            {
                throw AnnotationFailure.invalidData
            }
        }
        if includeAnnotations
        {
            guard Set(replacement.annotations.map(\.id)).count == replacement.annotations.count
            else
            {
                throw AnnotationFailure.invalidData
            }
            try replacement.annotations.forEach
            {
                try $0.validate()
            }
        }
        try database.transaction
        {
            try ensure(document, path)
            try checkExportSnapshot(expected, annotations: includeAnnotations, notes: includeNotes, document: document)
            if includeAnnotations
            {
                try database.execute("DELETE FROM annotations WHERE document_id=?", [document])
                for value in replacement.annotations
                {
                    let payload = String(decoding: try JSONEncoder().encode(value), as: UTF8.self)
                    try database.execute("INSERT INTO annotations VALUES(?,?,?)", [document, value.id, payload])
                }
            }
            if includeNotes
            {
                try database.execute(
                    "UPDATE documents SET notes=?,format=? WHERE id=?",
                    [replacement.text, replacement.format, document]
                )
            }
        }
        notifyDataChanged()
    }

    private func checkExportSnapshot(_ expected: ReadingNotes, annotations: Bool, notes: Bool, document: String) throws
    {
        if annotations
        {
            let current = try database.execute(
                "SELECT payload FROM annotations WHERE document_id=? ORDER BY rowid",
                [document]
            )
            .map
            {
                try JSONDecoder().decode(ReadingAnnotation.self, from: Data($0[0].utf8))
            }
            guard current == expected.annotations
            else
            {
                throw AnnotationFailure.notesConflict
            }
        }
        if notes
        {
            let current = try database.execute("SELECT notes,format FROM documents WHERE id=?", [document]).first
            guard current == [expected.text, expected.format]
            else
            {
                throw AnnotationFailure.notesConflict
            }
        }
    }

    private func ensure(_ id: String, _ path: String) throws
    {
        let match = try database.execute(
            "SELECT id FROM documents WHERE id=? OR path=? ORDER BY (id=?) DESC LIMIT 1",
            [id, path, id]
        ).first?[0]
        if let match
        {
            try database.execute("UPDATE documents SET id=?, path=? WHERE id=?", [id, path, match])
        }
        else
        {
            try database.execute("INSERT INTO documents(id,path) VALUES(?,?)", [id, path])
        }
    }
}
