// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: b69b2fe7-ce6c-4922-9652-5f0d9a65245d
// COMPONENT: Isolated URL loading fixture
// PURPOSE: Supply per-URL synthetic responses without contacting a server or reading credentials.
import Foundation

final class StubMarkdownProtocol: URLProtocol, @unchecked Sendable
{
    private static let lock = NSLock()
    nonisolated(unsafe) private static var responses: [URL: (Int, String, Data)] = [:]

    static func session(_ url: URL, status: Int = 200, mime: String = "text/plain", data: Data) -> URLSession
    {
        lock.lock()
        responses[url] = (status, mime, data)
        lock.unlock()
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [Self.self]
        return URLSession(configuration: configuration)
    }

    override class func canInit(with request: URLRequest) -> Bool
    {
        true
    }

    override class func canonicalRequest(for request: URLRequest) -> URLRequest
    {
        request
    }

    override func startLoading()
    {
        Self.lock.lock()
        let response = request.url.flatMap
        {
            Self.responses.removeValue(forKey: $0)
        }
        Self.lock.unlock()
        guard let url = request.url, let (status, mime, data) = response,
              let header = HTTPURLResponse(
                  url: url,
                  statusCode: status,
                  httpVersion: nil,
                  headerFields: ["Content-Type": mime]
              )
        else
        {
            client?.urlProtocol(self, didFailWithError: URLError(.badServerResponse))
            return
        }
        client?.urlProtocol(self, didReceive: header, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: data)
        client?.urlProtocolDidFinishLoading(self)
    }

    override func stopLoading()
    {
    }
}
