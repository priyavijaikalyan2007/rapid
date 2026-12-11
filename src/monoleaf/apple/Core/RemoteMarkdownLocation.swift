// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: 2279e79f-d690-4618-96d1-853cd193dfe1
// COMPONENT: Explicit remote Markdown location policy
// PURPOSE: Resolve public GitHub file links and supported share URLs without claiming website ownership.
import Foundation

enum RemoteMarkdownLocation
{
    static func resolve(_ input: String) throws -> URL
    {
        guard var location = URLComponents(string: input.trimmingCharacters(in: .whitespacesAndNewlines)),
              location.scheme?.lowercased() == "https", location.user == nil, location.password == nil,
              let host = location.host, !host.isEmpty, let source = location.url,
              ["md", "markdown", "mdown"].contains(source.pathExtension.lowercased())
        else
        {
            throw RemoteMarkdownFailure.invalidURL
        }
        location.fragment = nil
        if host.lowercased() == "github.com" || host.lowercased() == "www.github.com"
        {
            let parts = location.percentEncodedPath.split(separator: "/").map(String.init)
            guard parts.count >= 5, parts[2] == "blob"
            else
            {
                throw RemoteMarkdownFailure.invalidURL
            }
            location.host = "raw.githubusercontent.com"
            location.percentEncodedPath = "/" + parts.enumerated().filter
            {
                $0.offset != 2
            }.map(\.element)
            .joined(separator: "/")
            location.query = nil
        }
        guard let result = location.url
        else
        {
            throw RemoteMarkdownFailure.invalidURL
        }
        return result
    }

    static func resource(_ input: String, relativeTo source: URL?) throws -> URL
    {
        guard let url = URL(string: input.hasPrefix("//") ? "https:" + input : input, relativeTo: source)?.absoluteURL,
              var parts = URLComponents(url: url, resolvingAgainstBaseURL: false),
              parts.scheme?.lowercased() == "https", parts.user == nil, parts.password == nil,
              let host = parts.host, !host.isEmpty
        else
        {
            throw RemoteMarkdownFailure.invalidURL
        }
        parts.fragment = nil
        if ["github.com", "www.github.com"].contains(host.lowercased())
        {
            let path = parts.percentEncodedPath.split(separator: "/").map(String.init)
            if path.count >= 5, path[2] == "blob"
            {
                parts.host = "raw.githubusercontent.com"
                parts.percentEncodedPath = "/" + path.enumerated().filter
                {
                    $0.offset != 2
                }.map(\.element)
                .joined(separator: "/")
                parts.query = nil
            }
        }
        guard let result = parts.url
        else
        {
            throw RemoteMarkdownFailure.invalidURL
        }
        return result
    }

    static func markdownLink(_ input: String, relativeTo source: URL?) -> URL?
    {
        guard !input.hasPrefix("#"), let original = URL(string: input, relativeTo: source)?.absoluteURL,
              let url = try? resolve(original.absoluteString),
              var parts = URLComponents(url: url, resolvingAgainstBaseURL: false)
        else
        {
            return nil
        }
        parts.fragment = original.fragment
        return parts.url
    }

    static func openURL(_ source: URL) throws -> URL
    {
        var location = URLComponents()
        location.scheme = "monoleaf"
        location.host = "open"
        location.queryItems = [URLQueryItem(name: "url", value: source.absoluteString)]
        guard let result = location.url
        else
        {
            throw RemoteMarkdownFailure.invalidURL
        }
        return result
    }

    static func sharedURL(_ incoming: URL) throws -> URL
    {
        if incoming.scheme?.lowercased() == "https"
        {
            return try resolve(incoming.absoluteString)
        }
        guard incoming.scheme == "monoleaf", incoming.host == "open",
              let items = URLComponents(url: incoming, resolvingAgainstBaseURL: false)?.queryItems,
              items.filter({
                  $0.name == "url"
              }).count == 1,
              let source = items.first(where: {
                  $0.name == "url"
              })?.value
        else
        {
            throw RemoteMarkdownFailure.invalidURL
        }
        return try resolve(source)
    }
}
