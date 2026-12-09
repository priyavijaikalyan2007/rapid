// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: 544919d4-24f8-4bf5-a832-80a9973087aa
// COMPONENT: Cached remote raster images
// PURPOSE: Bound active transfers, encoded bytes, decoded dimensions and retained disk content.
import Foundation
import CryptoKit
import ImageIO
import UniformTypeIdentifiers

actor RemoteImageLoader
{
    static let shared = RemoteImageLoader()
    private let connection = URLSession(configuration: .ephemeral)
    private var active = 0
    private var waiting: [CheckedContinuation<Void, Never>] = []
    private let maximumBytes = 20 * 1024 * 1024

    func load(
        _ source: URL,
        cache: URL,
        policy: RemoteLoadingPolicy,
        session: URLSession? = nil
    ) async throws -> (data: Data, mime: String)
    {
        try policy.requireEnabled()
        let source = try RemoteMarkdownLocation.resource(source.absoluteString, relativeTo: nil)
        let key = SHA256.hash(data: Data(source.absoluteString.utf8)).map
        {
            String(format: "%02x", $0)
        }.joined()
        let file = cache.appendingPathComponent(key + ".image")
        if let data = try? Data(contentsOf: file), let mime = try? validate(data)
        {
            try? FileManager.default.setAttributes([.modificationDate: Date()], ofItemAtPath: file.path)
            return (data, mime)
        }
        if policy.offline
        {
            throw RemoteMarkdownFailure.offline
        }
        await acquire()
        defer { release() }
        try Task.checkCancellation()
        let data = try await RemoteDownload.data(
            from: source,
            maximumBytes: maximumBytes,
            types: nil,
            session: session ?? connection
        )
        let mime = try validate(data)
        try FileManager.default.createDirectory(at: cache, withIntermediateDirectories: true)
        try data.write(to: file, options: .atomic)
        trim(cache)
        return (data, mime)
    }

    private func acquire() async
    {
        if active < 4
        {
            active += 1
            return
        }
        await withCheckedContinuation
        {
            waiting.append($0)
        }
    }

    private func release()
    {
        if waiting.isEmpty
        {
            active -= 1
        }
        else
        {
            waiting.removeFirst().resume()
        }
    }

    private func validate(_ data: Data) throws -> String
    {
        guard data.count <= maximumBytes, let image = CGImageSourceCreateWithData(data as CFData, nil),
              let type = CGImageSourceGetType(image) as String?, let mime = UTType(type)?.preferredMIMEType,
              let properties = CGImageSourceCopyPropertiesAtIndex(image, 0, nil) as? [String: Any],
              let width = properties[kCGImagePropertyPixelWidth as String] as? Double,
              let height = properties[kCGImagePropertyPixelHeight as String] as? Double,
              width > 0, height > 0, width * height <= 20_000_000,
              width * height * Double(CGImageSourceGetCount(image)) <= 80_000_000
        else
        {
            throw RemoteMarkdownFailure.image
        }
        return mime
    }

    private func trim(_ cache: URL)
    {
        let keys: Set<URLResourceKey> = [.fileSizeKey, .contentModificationDateKey]
        let entries = (try? FileManager.default.contentsOfDirectory(
            at: cache,
            includingPropertiesForKeys: Array(keys)
        )) ?? []
        let files = entries.filter
        {
            $0.pathExtension == "image"
        }.compactMap
        { file -> (URL, Int, Date)? in
            guard let values = try? file.resourceValues(forKeys: keys)
            else
            {
                return nil
            }
            return (file, values.fileSize ?? 0, values.contentModificationDate ?? .distantPast)
        }.sorted
        {
            $0.2 < $1.2
        }
        var bytes = files.reduce(0)
        {
            $0 + $1.1
        }
        var count = files.count
        for (file, size, _) in files where bytes > 128 * 1024 * 1024 || count > 512
        {
            if (try? FileManager.default.removeItem(at: file)) != nil
            {
                bytes -= size
                count -= 1
            }
        }
    }
}
