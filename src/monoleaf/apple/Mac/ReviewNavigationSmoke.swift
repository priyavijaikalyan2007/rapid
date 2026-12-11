// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// Repository: rapid
// File GUID: 39820c6c-c42a-4707-8949-08b8c752d4c0
// Created: 2026
// COMPONENT: Unified native navigation acceptance
// PURPOSE: Verify actual viewport restoration within files, across files and in linked tabs.
import AppKit
import WebKit

@MainActor enum ReviewNavigationSmoke
{
    static func run(application: AppDelegate) async throws -> [String: Bool]
    {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent("Monoleaf-Navigation-\(UUID())")
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        let a = root.appendingPathComponent("A.md")
        let b = root.appendingPathComponent("B.md")
        let paragraphs = (0 ..< 45).map
        {
            "Paragraph \($0) gives this document enough space for real navigation.\n\n"
        }
        .joined()
        try ("# Navigation A\n\n" + paragraphs + "## Section Two\n\n" + paragraphs + "## Section Three\n\n" +
            paragraphs)
            .write(to: a, atomically: true, encoding: .utf8)
        try "# Navigation B\n\nAnother document.\n".write(to: b, atomically: true, encoding: .utf8)
        let controller = application.createWindow(file: a, folder: root)
        defer { controller.close() }
        let session = controller.session
        try await loaded(session, file: a)
        let view = session.webView
        let epoch = session.documentEpoch
        let start = try await position(session)
        session.command(["type": "jump", "id": "section-two"])
        try await heading(session, id: "section-two")
        let second = try await position(session)
        session.go(-1)
        let back = await at(session, position: start)
        session.go(1)
        let forward = await at(session, position: second)
        var report = [
            "sectionBackRestoresDeparture": back,
            "sectionForwardRestoresTarget": forward,
            "sectionTraversalKeepsRenderer": session.webView === view && session.documentEpoch == epoch
        ]
        session.navigate("B.md")
        try await loaded(session, file: b)
        session.go(-1)
        try await loaded(session, file: a)
        report["fileBackRestoresExactDeparture"] = await at(session, position: second)
        session.go(-1)
        report["fileAndSectionStopsShareOneHistory"] = await at(session, position: start)
        session.go(1)
        _ = await at(session, position: second)
        session.command(["type": "jump", "id": "section-three"])
        try await heading(session, id: "section-three")
        report["newJumpDiscardsForwardFileBranch"] = !session.canGoForward
        let count = session.navigation.count
        let beforeFailure = session.documentEpoch
        session.open(root.appendingPathComponent("Missing.md"), folder: root)
        for _ in 0 ..< 100
        {
            if !session.isLoading
            {
                break
            }
            try await Task.sleep(for: .milliseconds(25))
        }
        report["failedOpenPreservesHistoryAndRendererEpoch"] = session.navigation.count == count &&
            session.documentEpoch == beforeFailure && session.url?.lastPathComponent == "A.md"
        session.go(-1)
        report["navigationStillWorksAfterFailedOpen"] = await at(session, position: second)
        let previous = application.controllers.count
        session.openNewTab?(b, root, nil)
        guard application.controllers.count == previous + 1, let linked = application.controllers.last
        else
        {
            throw ReaderFailure.unavailable
        }
        defer { linked.close() }
        try await loaded(linked.session, file: b)
        let inherited = linked.session.canGoBack
        linked.session.go(-1)
        try await loaded(linked.session, file: a)
        let linkedReturned = await at(linked.session, position: second)
        report["linkedTabInheritsIndependentOriginTrail"] = inherited && linkedReturned &&
            session.url?.lastPathComponent == "A.md"
        return report
    }

    private static func loaded(_ session: ReaderSession, file: URL) async throws
    {
        for _ in 0 ..< 200
        {
            if session.url?.resolvingSymlinksInPath() == file.resolvingSymlinksInPath(),
               !session.isLoading, session.rendererReady, session.annotations.ready
            {
                return
            }
            try await Task.sleep(for: .milliseconds(50))
        }
        throw ReaderFailure.unavailable
    }

    private static func position(_ session: ReaderSession) async throws -> [String: Any]
    {
        guard let value = try await session.webView?.callAsyncJavaScript(
            "return window.Monoleaf.readingPosition()", arguments: [:], in: nil, contentWorld: .page
        ) as? [String: Any] else
        {
            throw ReaderFailure.unavailable
        }
        return value
    }

    private static func heading(_ session: ReaderSession, id: String) async throws
    {
        for _ in 0 ..< 200
        {
            let found = try await session.webView?.callAsyncJavaScript(
                """
                const element = document.getElementById(id); return !!element && \
                Math.abs(element.getBoundingClientRect().top) < 3
                """,
                arguments: ["id": id], in: nil, contentWorld: .page
            ) as? Bool == true
            if found && session.navigation.canGoBack
            {
                return
            }
            try await Task.sleep(for: .milliseconds(25))
        }
        throw ReaderFailure.unavailable
    }

    private static func at(_ session: ReaderSession, position: [String: Any]) async -> Bool
    {
        for _ in 0 ..< 200
        {
            let found = try? await session.webView?.callAsyncJavaScript(
                """
                const element = document.getElementById(position.anchor); return !!element && \
                Math.abs(element.getBoundingClientRect().top + position.offset) < 3
                """,
                arguments: ["position": position], in: nil, contentWorld: .page
            ) as? Bool
            if found == true, !session.navigationInFlight, !session.isLoading
            {
                return true
            }
            try? await Task.sleep(for: .milliseconds(25))
        }
        return false
    }
}
