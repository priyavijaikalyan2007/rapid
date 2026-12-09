// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: b0b2c450-5dd5-497a-91ef-bf95d721753f
// COMPONENT: Bounded remote data transfer
// PURPOSE: Share explicit HTTP response validation and cancellation between reader resource loaders.
import Foundation

enum RemoteDownload
{
    static func data(from source: URL, maximumBytes: Int, types: [String]?, session: URLSession?) async throws -> Data
    {
        guard maximumBytes > 0
        else
        {
            throw RemoteMarkdownFailure.oversized
        }
        let connection = session ?? URLSession(configuration: .ephemeral)
        defer
        {
            if session == nil
            {
                connection.invalidateAndCancel()
            }
        }
        var request = URLRequest(url: source, timeoutInterval: 30)
        request.setValue(types?.joined(separator: ", ") ?? "image/*", forHTTPHeaderField: "Accept")
        let (bytes, response) = try await connection.bytes(for: request)
        try validate(response, maximumBytes: maximumBytes, types: types)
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
        try Task.checkCancellation()
        return data
    }

    private static func validate(_ response: URLResponse, maximumBytes: Int, types: [String]?) throws
    {
        guard let http = response as? HTTPURLResponse, http.statusCode == 200,
              http.url?.scheme?.lowercased() == "https"
        else
        {
            throw RemoteMarkdownFailure.response
        }
        guard response.expectedContentLength <= maximumBytes
        else
        {
            throw RemoteMarkdownFailure.oversized
        }
        if let types, let mime = response.mimeType, !types.contains(mime.lowercased())
        {
            throw RemoteMarkdownFailure.content
        }
    }
}
