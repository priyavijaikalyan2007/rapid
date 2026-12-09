// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: 4d45756d-ef56-492b-95dd-86214bc62ddf
// COMPONENT: Bounded explicit Markdown downloads
// PURPOSE: Retain source provenance and support cached remote reading without changing source files.
import Foundation
import CryptoKit

struct RemoteMarkdownLoader: Sendable
{
    var maximumBytes = 16 * 1024 * 1024

    func load(
        _ input: String,
        cache: URL,
        policy: RemoteLoadingPolicy = RemoteLoadingPolicy(),
        preferCached: Bool = false,
        session: URLSession? = nil
    ) async throws -> URL
    {
        try policy.requireEnabled()
        let source = try RemoteMarkdownLocation.resolve(input)
        let file = Self.destination(source, cache: cache)
        if policy.offline || preferCached
        {
            if let data = try? Data(contentsOf: file), data.count <= maximumBytes,
               String(data: data, encoding: .utf8) != nil
            {
                return file
            }
            if policy.offline
            {
                throw RemoteMarkdownFailure.offline
            }
        }
        let types = ["text/plain", "text/markdown", "text/x-markdown", "application/octet-stream"]
        let data = try await RemoteDownload.data(
            from: source,
            maximumBytes: maximumBytes,
            types: types,
            session: session
        )
        guard String(data: data, encoding: .utf8) != nil
        else
        {
            throw RemoteMarkdownFailure.encoding
        }
        let folder = file.deletingLastPathComponent()
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        try data.write(to: file, options: .atomic)
        try Data(source.absoluteString.utf8).write(to: folder.appendingPathComponent("origin.txt"), options: .atomic)
        return file
    }

    static func origin(of file: URL, cache: URL) -> URL?
    {
        guard DocumentAccess.contains(file, in: cache),
              let text = try? String(
                  contentsOf: file.deletingLastPathComponent().appendingPathComponent("origin.txt"),
                  encoding: .utf8
              ),
              let source = try? RemoteMarkdownLocation.resolve(text),
              destination(source, cache: cache) == file
        else
        {
            return nil
        }
        return source
    }

    static func destination(_ source: URL, cache: URL) -> URL
    {
        let key = SHA256.hash(data: Data(source.absoluteString.utf8)).map
        {
            String(format: "%02x", $0)
        }.joined()
        let safe = source.deletingPathExtension().lastPathComponent.map
        {
            $0.isLetter || $0.isNumber || "._- ".contains($0) ? $0 : "_"
        }
        let name = String(decoding: String(safe).utf8.prefix(150), as: UTF8.self) + "." + source.pathExtension
        return cache.appendingPathComponent(key).appendingPathComponent(name)
    }
}
