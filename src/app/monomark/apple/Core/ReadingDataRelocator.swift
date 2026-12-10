// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: 4abcfd59-39d4-46c2-aac2-8529969fb0dc
// COMPONENT: Stored reading-path relocation
// PURPOSE: Rewrite app-owned metadata in bounded SQLite batches while retaining all reading content.
// FLOW: Directory migration marker -> per-store transaction -> idempotent path updates.
import Foundation

enum ReadingDataRelocator
{
    private static let batchSize = 128

    static func relocate(in directory: URL, from previous: URL, to destination: URL) throws
    {
        try history(in: directory, from: previous, to: destination)
        try annotations(in: directory, from: previous, to: destination)
        try workspaces(in: directory, from: previous, to: destination)
    }

    private static func history(in directory: URL, from previous: URL, to destination: URL) throws
    {
        guard let database = try existing("history.sqlite", in: directory, maximumVersion: 2)
        else
        {
            return
        }
        try database.transaction
        {
            try visit(database, table: "history", columns: "payload", pathColumn: "path", previous: previous)
            { row in
                let state = try JSONDecoder().decode(ReadingState.self, from: Data(row[1].utf8))
                let moved = state.relocated(from: previous, to: destination)
                if moved != state
                {
                    let payload = String(decoding: try JSONEncoder().encode(moved), as: UTF8.self)
                    try database.execute(
                        "UPDATE history SET path=?, payload=? WHERE rowid=?",
                        [moved.path, payload, row[0]]
                    )
                }
            }
        }
    }

    private static func annotations(in directory: URL, from previous: URL, to destination: URL) throws
    {
        guard let database = try existing("annotations.sqlite", in: directory, maximumVersion: 1)
        else
        {
            return
        }
        try database.transaction
        {
            try visit(database, table: "documents", columns: "path", pathColumn: "path", previous: previous)
            { row in
                let path = ReadingDataDirectory.relocatedPath(row[1], from: previous, to: destination)
                if path != row[1]
                {
                    try database.execute("UPDATE documents SET path=? WHERE rowid=?", [path, row[0]])
                }
            }
        }
    }

    private static func workspaces(in directory: URL, from previous: URL, to destination: URL) throws
    {
        guard let database = try existing("workspaces.sqlite", in: directory, maximumVersion: 1)
        else
        {
            return
        }
        try database.transaction
        {
            try visit(database, table: "workspaces", columns: "payload", pathColumn: "id", previous: previous)
            { row in
                let record = try JSONDecoder().decode(WorkspaceRecord.self, from: Data(row[1].utf8))
                let moved = relocated(record, from: previous, to: destination)
                if moved != record
                {
                    try moved.validate()
                    let payload = String(decoding: try JSONEncoder().encode(moved), as: UTF8.self)
                    try database.execute(
                        "UPDATE workspaces SET id=?, payload=? WHERE rowid=?",
                        [moved.id, payload, row[0]]
                    )
                }
            }
        }
    }

    private static func relocated(_ record: WorkspaceRecord, from previous: URL, to destination: URL) -> WorkspaceRecord
    {
        var result = record
        result.path = ReadingDataDirectory.relocatedPath(record.path, from: previous, to: destination)
        result.lastDocument = record.lastDocument?.relocated(from: previous, to: destination)
        return result
    }

    private static func existing(_ name: String, in directory: URL, maximumVersion: Int) throws -> SQLiteDatabase?
    {
        let file = directory.appendingPathComponent(name)
        guard FileManager.default.fileExists(atPath: file.path)
        else
        {
            return nil
        }
        let database = try SQLiteDatabase(url: file)
        let version = try database.execute("PRAGMA user_version").first?.first.flatMap(Int.init) ?? 0
        guard version <= maximumVersion
        else
        {
            throw ReaderFailure.invalidStore
        }
        return database
    }

    /// Table and column names are internal schema constants. Row identifiers stay stable while paths change.
    private static func visit(
        _ database: SQLiteDatabase, table: String, columns: String, pathColumn: String,
        previous: URL, transform: ([String]) throws -> Void
    ) throws
    {
        var cursor = "0"
        let path = previous.standardizedFileURL.path
        while true
        {
            let rows = try database.execute(
                "SELECT rowid, \(columns) FROM \(table) WHERE rowid>? AND " +
                    "(\(pathColumn)=? OR (\(pathColumn)>=? AND \(pathColumn)<?)) ORDER BY rowid LIMIT ?",
                [cursor, path, path + "/", path + "0", String(batchSize)]
            )
            guard !rows.isEmpty
            else
            {
                return
            }
            for row in rows
            {
                try transform(row)
                cursor = row[0]
            }
        }
    }
}
