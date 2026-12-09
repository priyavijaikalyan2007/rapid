// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: e9a9249b-c8aa-46f8-aef5-f11082317922
// COMPONENT: Remote reading contracts
// PURPOSE: Verify independent controls, source-relative navigation and cache-only reading.
import Foundation
import Testing
@testable import MonoMarkCore

struct RemoteContentTests
{
    @Test @MainActor func remoteSettingsPersistSeparatelyFromReaderAppearance() async throws
    {
        let name = "Monoleaf.remote-tests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: name)!
        defer { defaults.removePersistentDomain(forName: name) }
        let settings = RemoteContentSettings(defaults: defaults)
        let second = RemoteContentSettings(defaults: defaults)
        settings.policy = RemoteLoadingPolicy(enabled: false, offline: true)
        try await Task.sleep(for: .milliseconds(50))
        #expect(second.policy == settings.policy)
        #expect(RemoteContentSettings(defaults: defaults).policy == settings.policy)
        #expect(ReaderPreferences.forDocument(saved: nil, defaultsData: nil).fontFamily == "ui-monospace")
    }

    @Test func resourcesAndMarkdownResolveAgainstTheOriginalRawAddress() throws
    {
        let source = try RemoteMarkdownLocation.resolve("https://github.com/org/repo/blob/main/docs/Readme.md")
        #expect(try RemoteMarkdownLocation.resource("../images/chart.png", relativeTo: source).absoluteString ==
            "https://raw.githubusercontent.com/org/repo/main/images/chart.png")
        #expect(RemoteMarkdownLocation.markdownLink("Guide.md#section-2", relativeTo: source)?.fragment == "section-2")
        #expect(RemoteMarkdownLocation.markdownLink("#section-2", relativeTo: source) == nil)
        #expect(RemoteMarkdownLocation.markdownLink("https://example.invalid/page.html", relativeTo: source) == nil)
        #expect(throws: RemoteMarkdownFailure.self)
        { try RemoteMarkdownLocation.resource("file:///tmp/image.png", relativeTo: source) }
    }

    @Test func cachedMarkdownRetainsItsOriginAndOpensOffline() async throws
    {
        let source = URL(string: "https://example.invalid/\(UUID().uuidString)/Guide.md")!
        let session = StubMarkdownProtocol.session(source, data: Data("# Offline guide".utf8))
        defer { session.invalidateAndCancel() }
        let cache = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: cache) }
        let file = try await RemoteMarkdownLoader().load(source.absoluteString, cache: cache, session: session)
        #expect(RemoteMarkdownLoader.origin(of: file, cache: cache) == source)
        let again = try await RemoteMarkdownLoader().load(
            source.absoluteString,
            cache: cache,
            policy: RemoteLoadingPolicy(enabled: true, offline: true),
            session: session
        )
        #expect(again == file)
        await #expect(throws: RemoteMarkdownFailure.self)
        { try await RemoteMarkdownLoader().load(
            source.absoluteString,
            cache: cache,
            policy: RemoteLoadingPolicy(enabled: false),
            session: session
        ) }
    }

    @Test func offlineMissCannotDownloadMarkdown() async throws
    {
        await #expect(throws: RemoteMarkdownFailure.self)
        { try await RemoteMarkdownLoader().load(
            "https://example.invalid/missing.md",
            cache: FileManager.default.temporaryDirectory
                .appendingPathComponent(UUID().uuidString),
            policy: RemoteLoadingPolicy(offline: true)
        ) }
    }

    @Test func imageCacheSupportsOfflineReadsAndHonorsTheMasterSwitch() async throws
    {
        let source = URL(string: "https://example.invalid/\(UUID().uuidString).png")!
        let png =
            Data(
                base64Encoded: "iVBORw0KGgoAAAANSUhEUgAAACAAAAAQCAIAAAD4YuoOAAAAHUlEQVR4nGPQbg6mKWIYtWDUglELRi0YtWAoWAAAIVoCH7kHcbAAAAAASUVORK5CYII="
            )!
        let session = StubMarkdownProtocol.session(source, mime: "image/png", data: png)
        defer { session.invalidateAndCancel() }
        let cache = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: cache) }
        let loader = RemoteImageLoader()
        let first = try await loader.load(source, cache: cache, policy: RemoteLoadingPolicy(), session: session)
        #expect(first.data == png)
        let offline = try await loader.load(
            source,
            cache: cache,
            policy: RemoteLoadingPolicy(offline: true),
            session: session
        )
        #expect(offline.mime == "image/png")
        await #expect(throws: RemoteMarkdownFailure.self)
        { try await loader.load(source, cache: cache, policy: RemoteLoadingPolicy(enabled: false), session: session) }
    }

    @Test func nonImageResponsesCannotEnterTheImageCache() async throws
    {
        let source = URL(string: "https://example.invalid/\(UUID().uuidString).png")!
        let session = StubMarkdownProtocol.session(
            source,
            mime: "image/png",
            data: Data("<html>not an image</html>".utf8)
        )
        defer { session.invalidateAndCancel() }
        await #expect(throws: RemoteMarkdownFailure.self)
        { try await RemoteImageLoader().load(
            source,
            cache: FileManager.default.temporaryDirectory,
            policy: RemoteLoadingPolicy(),
            session: session
        ) }
    }

    @Test func missingOfflineImagesDoNotStartDownloads() async throws
    {
        await #expect(throws: RemoteMarkdownFailure.self)
        {
            try await RemoteImageLoader().load(
                URL(string: "https://example.invalid/never-cached.png")!,
                cache: FileManager.default.temporaryDirectory
                    .appendingPathComponent(UUID().uuidString),
                policy: RemoteLoadingPolicy(offline: true)
            )
        }
    }

    @Test func imageCacheEvictsOldFilesBeforeItExceedsItsEntryLimit() async throws
    {
        let source = URL(string: "https://example.invalid/\(UUID().uuidString).png")!
        let png =
            Data(
                base64Encoded: "iVBORw0KGgoAAAANSUhEUgAAACAAAAAQCAIAAAD4YuoOAAAAHUlEQVR4nGPQbg6mKWIYtWDUglELRi0YtWAoWAAAIVoCH7kHcbAAAAAASUVORK5CYII="
            )!
        let session = StubMarkdownProtocol.session(source, mime: "image/png", data: png)
        defer { session.invalidateAndCancel() }
        let cache = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: cache) }
        try FileManager.default.createDirectory(at: cache, withIntermediateDirectories: true)
        for index in 0 ..< 512
        {
            let file = cache.appendingPathComponent("old-\(index).image")
            try png.write(to: file)
            try FileManager.default.setAttributes(
                [.modificationDate: Date(timeIntervalSince1970: 1000)],
                ofItemAtPath: file.path
            )
        }
        _ = try await RemoteImageLoader().load(source, cache: cache, policy: RemoteLoadingPolicy(), session: session)
        #expect(try FileManager.default.contentsOfDirectory(at: cache, includingPropertiesForKeys: nil).count == 512)
    }
}
