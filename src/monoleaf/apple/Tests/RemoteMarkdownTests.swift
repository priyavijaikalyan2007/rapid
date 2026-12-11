// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: 430506b2-02e3-42a9-9931-8581fe9a6cfb
// COMPONENT: Explicit remote Markdown opening tests
// PURPOSE: Verify URL normalization, bounded downloads and isolated local imports.
import Foundation
import Testing
@testable import MonoleafCore

struct RemoteMarkdownTests
{
    @Test func githubBlobLinksResolveToRawMarkdown() throws
    {
        let url = try RemoteMarkdownLocation.resolve("https://github.com/org/repo/blob/main/docs/Read%20Me.md#part")
        #expect(url.absoluteString == "https://raw.githubusercontent.com/org/repo/main/docs/Read%20Me.md")
    }

    @Test func sharedURLPreservesAnEncodedSourceAndRejectsOtherCommands() throws
    {
        let source = URL(string: "https://example.invalid/file.md?version=2&lang=en")!
        let deepLink = try RemoteMarkdownLocation.openURL(source)
        #expect(try RemoteMarkdownLocation.sharedURL(deepLink) == source)
        #expect(throws: RemoteMarkdownFailure.self)
        {
            try RemoteMarkdownLocation.sharedURL(URL(string: "monoleaf://unexpected?url=bad")!)
        }
    }

    @Test func nonMarkdownAndCredentialURLsAreRejected()
    {
        for input in [
            "http://example.invalid/a.md",
            "file:///a.md",
            "https://example.invalid/a.html",
            "https://person:password@example.invalid/a.md",
            "https://github.com/org/repo/issues/1"
        ]
        {
            #expect(throws: RemoteMarkdownFailure.self) { try RemoteMarkdownLocation.resolve(input) }
        }
    }

    @Test func downloadUsesAReadableFilenameAndAnIsolatedURLCache() async throws
    {
        let source = URL(string: "https://example.invalid/\(UUID().uuidString)/Guide.md")!
        let session = StubMarkdownProtocol.session(source, data: Data("# A public example".utf8))
        defer { session.invalidateAndCancel() }
        let cache = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: cache) }
        let file = try await RemoteMarkdownLoader().load(source.absoluteString, cache: cache, session: session)
        #expect(file.lastPathComponent == "Guide.md")
        #expect(try String(contentsOf: file, encoding: .utf8) == "# A public example")
        #expect(file.deletingLastPathComponent() != cache)
    }

    @Test func unknownLengthResponsesStillEnforceTheStreamingLimit() async throws
    {
        let source = URL(string: "https://example.invalid/\(UUID().uuidString).md")!
        let session = StubMarkdownProtocol.session(source, data: Data(repeating: 65, count: 9))
        defer { session.invalidateAndCancel() }
        await #expect(throws: RemoteMarkdownFailure.self)
        {
            try await RemoteMarkdownLoader(maximumBytes: 8).load(
                source.absoluteString, cache: FileManager.default.temporaryDirectory, session: session
            )
        }
    }

    @Test func htmlAndFailedResponsesCannotBecomeCachedDocuments() async throws
    {
        for (status, mime) in [(200, "text/html"), (404, "text/plain")]
        {
            let source = URL(string: "https://example.invalid/\(UUID().uuidString).md")!
            let session = StubMarkdownProtocol.session(
                source,
                status: status,
                mime: mime,
                data: Data("Not Markdown".utf8)
            )
            defer { session.invalidateAndCancel() }
            await #expect(throws: RemoteMarkdownFailure.self)
            {
                try await RemoteMarkdownLoader().load(
                    source.absoluteString, cache: FileManager.default.temporaryDirectory, session: session
                )
            }
        }
    }

    @Test func invalidUTF8CannotBeStoredAsAnImportedDocument() async throws
    {
        let source = URL(string: "https://example.invalid/\(UUID().uuidString).md")!
        let session = StubMarkdownProtocol.session(source, data: Data([0xFF, 0xFE]))
        defer { session.invalidateAndCancel() }
        await #expect(throws: RemoteMarkdownFailure.self)
        {
            try await RemoteMarkdownLoader().load(
                source.absoluteString, cache: FileManager.default.temporaryDirectory, session: session
            )
        }
    }
}
