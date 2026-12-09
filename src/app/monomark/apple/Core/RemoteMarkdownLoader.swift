// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: 4d45756d-ef56-492b-95dd-86214bc62ddf
// COMPONENT: Bounded explicit Markdown downloads
// PURPOSE: Stream a user-requested HTTPS document to an app-owned local UTF-8 copy.
// FLOW: Validated URL -> bounded response -> atomic cached source -> existing offline renderer.
import Foundation
import CryptoKit

struct RemoteMarkdownLoader: Sendable
{
    var maximumBytes = 16 * 1024 * 1024

    func load(_ input: String, cache: URL, session: URLSession? = nil) async throws -> URL
    {
        guard maximumBytes > 0
        else
        {
            throw RemoteMarkdownFailure.oversized
        }
        let source = try RemoteMarkdownLocation.resolve(input)
        let connection = session ?? URLSession(configuration: .ephemeral)
        defer
        {
            if session == nil
            {
                connection.invalidateAndCancel()
            }
        }
        var request = URLRequest(url: source, timeoutInterval: 30)
        request.setValue("text/markdown, text/plain", forHTTPHeaderField: "Accept")
        let (bytes, response) = try await connection.bytes(for: request)
        try validate(response)
        var data = Data()
        data.reserveCapacity(min(maximumBytes, max(0, Int(response.expectedContentLength))))
        for try await byte in bytes
        {
            guard data.count < maximumBytes
            else
            {
                throw RemoteMarkdownFailure.oversized
            }
            if data.count.isMultiple(of: 16384)
            {
                try Task.checkCancellation()
            }
            data.append(byte)
        }
        guard String(data: data, encoding: .utf8) != nil
        else
        {
            throw RemoteMarkdownFailure.encoding
        }
        try Task.checkCancellation()
        return try store(data, source: source, cache: cache)
    }

    private func validate(_ response: URLResponse) throws
    {
        guard let http = response as? HTTPURLResponse, http.statusCode == 200,
              http.url?.scheme == "https"
        else
        {
            throw RemoteMarkdownFailure.response
        }
        guard response.expectedContentLength <= maximumBytes
        else
        {
            throw RemoteMarkdownFailure.oversized
        }
        let types = ["text/plain", "text/markdown", "text/x-markdown", "application/octet-stream"]
        guard response.mimeType == nil || types.contains(response.mimeType?.lowercased() ?? "")
        else
        {
            throw RemoteMarkdownFailure.content
        }
    }

    private func store(_ data: Data, source: URL, cache: URL) throws -> URL
    {
        let key = SHA256.hash(data: Data(source.absoluteString.utf8)).map
        {
            String(format: "%02x", $0)
        }.joined()
        let folder = cache.appendingPathComponent(key)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let safe = source.lastPathComponent.map
        {
            $0.isLetter || $0.isNumber || "._- ".contains($0) ? $0 : "_"
        }
        let name = String(decoding: String(safe).utf8.prefix(180), as: UTF8.self)
        let destination = folder.appendingPathComponent(name)
        try data.write(to: destination, options: .atomic)
        return destination
    }
}
