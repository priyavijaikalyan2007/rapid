// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// Repository: rapid
// File GUID: 9f129859-e22b-4e39-8c2f-204e093c917e
// Created: 2026
// COMPONENT: External synthetic export authorization regression
// PURPOSE: Distinguish read-only viewing from retained file-write access in the real Mac sandbox.
import Foundation

@MainActor enum ReviewExportAccessSmoke
{
    static func run(session: ReaderSession, id: UUID, write: Bool) async throws -> [String: Any]
    {
        let fixture = try externalFile(session)
        let key = "reader-grant-regression-\(id.uuidString)"
        try open(session, reading: fixture.reading, key: key, write: write)
        try await ready(session, file: fixture.source)
        session.preferences.autoReload = false
        session.preferences.exportCleanup = .ask
        var checks = initialChecks(session, source: fixture.source, reading: fixture.reading, write: write)
        if write
        {
            session.state?.writeBookmark = fixture.approved
        }
        for index in 0 ..< 2
        {
            try await export(session, source: session.url ?? fixture.reading, label: "Approved export \(index)")
        }
        checks["approvedExportsReusePermission"] = true
        checks["cleanupAskDoesNotChangePermission"] = session.pendingExportCleanup != nil
        checks["writeGrantIsDurable"] = await persisted(session)
        return try await finish(session, reading: fixture.reading, key: key, write: write, checks: checks)
    }

    private static func externalFile(_ session: ReaderSession) throws -> (source: URL, reading: URL, approved: Data)
    {
        guard Bundle.main.bundleIdentifier == "us.outcrop.Monoleaf.ExportGrantQA",
              let source = expectedFile(),
              let readingData = UserDefaults.standard.data(forKey: "readOnly"),
              let reading = session.resolve(readingData),
              reading.resolvingSymlinksInPath() == source.resolvingSymlinksInPath(),
              let approved = UserDefaults.standard.data(forKey: "after")
        else
        {
            throw ReaderFailure.denied
        }
        return (source, reading, approved)
    }

    private static func initialChecks(
        _ session: ReaderSession, source: URL, reading: URL, write: Bool
    ) -> [String: Bool]
    {
        if write
        {
            return ["freshReadOnlyGrantDoesNotAuthorizeWrites": !canWrite(session.url ?? reading)]
        }
        return ["approvedFileRestoresReadingAccess": session.resolve(session.state?.bookmark)?
            .resolvingSymlinksInPath() == source.resolvingSymlinksInPath()]
    }

    private static func finish(
        _ session: ReaderSession, reading: URL, key: String, write: Bool, checks initial: [String: Bool]
    ) async throws -> [String: Any]
    {
        var checks = initial
        var diagnostic = ""
        if write
        {
            let stale = await staleTab(session, file: reading)
            checks["staleTabUsesDurableWriteGrant"] = stale.passed
            diagnostic = stale.diagnostic
        }
        if let state = session.state
        {
            UserDefaults.standard.set(try JSONEncoder().encode(state), forKey: key)
            // Flush this isolated QA snapshot before a separate test process starts.
            UserDefaults.standard.synchronize()
        }
        let passed = checks.values.allSatisfy
        {
            $0
        }
        return [
            "phase": write ? "write" : "verify",
            "checks": checks,
            "diagnostic": diagnostic,
            "passed": passed
        ]
    }

    private static func expectedFile() -> URL?
    {
        let args = ProcessInfo.processInfo.arguments
        guard let index = args.firstIndex(of: "--export-access-file"), args.indices.contains(index + 1)
        else
        {
            return nil
        }
        return URL(fileURLWithPath: args[index + 1]).standardizedFileURL
    }

    private static func open(_ session: ReaderSession, reading: URL, key: String, write: Bool) throws
    {
        if write
        {
            session.open(reading)
            return
        }
        guard let data = UserDefaults.standard.data(forKey: key)
        else
        {
            throw ReaderFailure.unavailable
        }
        session.reopen(try JSONDecoder().decode(ReadingState.self, from: data))
    }

    private static func canWrite(_ file: URL) -> Bool
    {
        do
        {
            let handle = try FileHandle(forWritingTo: file)
            try handle.close()
            return true
        }
        catch
        {
            return false
        }
    }

    private static func export(_ session: ReaderSession, source: URL, label: String) async throws
    {
        session.annotations.editNotes(label)
        guard await session.annotations.drain()
        else
        {
            throw ReaderFailure.invalidStore
        }
        try await session.writeReadingData(
            source: source,
            destination: source,
            options: ReadingExportOptions(includeAnnotations: false)
        )
        try await ready(session, file: source)
    }

    private static func staleTab(_ session: ReaderSession, file: URL) async -> (passed: Bool, diagnostic: String)
    {
        session.state?.writeBookmark = nil
        do
        {
            try await export(session, source: file, label: "An older tab reuses approved export access")
            return (true, "")
        }
        catch
        {
            let failure = error as NSError
            return (false, "\(failure.domain):\(failure.code)")
        }
    }

    private static func persisted(_ session: ReaderSession) async -> Bool
    {
        guard let state = session.state, let expected = state.writeBookmark
        else
        {
            return false
        }
        for _ in 0 ..< 100
        {
            if let saved = try? session.store?.state(id: state.id, path: state.path), saved.writeBookmark == expected
            {
                return true
            }
            try? await Task.sleep(for: .milliseconds(25))
        }
        return false
    }

    private static func ready(_ session: ReaderSession, file: URL) async throws
    {
        for _ in 0 ..< 200
        {
            if session.url?.resolvingSymlinksInPath() == file.resolvingSymlinksInPath(),
               session.rendererReady, !session.isLoading, session.annotations.ready
            {
                return
            }
            try await Task.sleep(for: .milliseconds(50))
        }
        throw ReaderFailure.unavailable
    }
}
