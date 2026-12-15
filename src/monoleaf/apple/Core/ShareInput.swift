// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// Repository: rapid
// File GUID: f0a2ef9b-d4f8-4de3-b863-7f87d8a64a87
// Created: 2026
// COMPONENT: Monoleaf share provider adapter
// PURPOSE: Prefer the actual URL over a browser title and copy temporary files before the callback ends.
// RELATES: ShareInbox.swift, RemoteMarkdownLocation.swift
// FLOW: One host attachment -> typed, bounded input -> explicit user confirmation.
import Foundation
import UniformTypeIdentifiers

enum ShareInput: Sendable
{
    case link(URL)
    case file(String, Data)

    var title: String
    {
        switch self
        {
        case .link(let url): url.lastPathComponent
        case .file(let name, _): name
        }
    }

    var detail: String
    {
        switch self
        {
        case .link(let url): "Monoleaf will open this link from \(url.host ?? "") when you switch to the app."
        case .file: "Monoleaf will open a copy when you switch to the app. The original file stays unchanged."
        }
    }

    func save() async throws
    {
        guard let inbox = ShareInbox.shared
        else
        {
            throw ReaderFailure.invalidStore
        }
        switch self
        {
        case .link(let url): try inbox.enqueue(link: url.absoluteString)
        case .file(let name, let data): try inbox.enqueue(name: name, data: data)
        }
    }

    static func load(_ items: [NSExtensionItem]) async throws -> ShareInput
    {
        let providers = items.flatMap
        {
            $0.attachments ?? []
        }
        let urls = providers.filter
        {
            $0.hasItemConformingToTypeIdentifier(UTType.url.identifier)
        }
        guard urls.count <= 1, let provider = urls.first ?? providers.first,
              providers.count == 1 || urls.count == 1
        else
        {
            throw ReaderFailure.unavailable
        }
        if provider.hasItemConformingToTypeIdentifier(UTType.fileURL.identifier)
        {
            let file = try await address(provider, type: .fileURL)
            return try localURL(file)
        }
        if !urls.isEmpty
        {
            let url = try await address(provider, type: .url)
            return try linkInput(url.absoluteString)
        }
        return try await textOrFile(provider)
    }

    // Providers may vend an NSURL, its serialized representation, or the URL string.
    private static func address(_ provider: NSItemProvider, type: UTType) async throws -> URL
    {
        let value = try await provider.loadItem(forTypeIdentifier: type.identifier)
        if let url = value as? URL
        {
            return url
        }
        if let bytes = value as? Data, bytes.count <= ShareInbox.linkLimit,
           let url = URL(dataRepresentation: bytes, relativeTo: nil)
        {
            return url
        }
        if let text = value as? String, text.utf8.count <= ShareInbox.linkLimit, let url = URL(string: text)
        {
            return url
        }
        throw RemoteMarkdownFailure.invalidURL
    }

    private static func localURL(_ file: URL) throws -> ShareInput
    {
        guard file.isFileURL, ShareInbox.accepts(file.lastPathComponent)
        else
        {
            throw ReaderFailure.unavailable
        }
        let access = file.startAccessingSecurityScopedResource()
        defer
        {
            if access
            {
                file.stopAccessingSecurityScopedResource()
            }
        }
        return try local(file, name: file.lastPathComponent)
    }

    private static func linkInput(_ input: String) throws -> ShareInput
    {
        let text = input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard text.utf8.count <= ShareInbox.linkLimit, !text.contains(where: \.isWhitespace)
        else
        {
            throw RemoteMarkdownFailure.invalidURL
        }
        return try .link(RemoteMarkdownLocation.resolve(text))
    }

    private static func local(_ file: URL, name: String) throws -> ShareInput
    {
        guard ShareInbox.accepts(name)
        else
        {
            throw ReaderFailure.unavailable
        }
        return try .file(name, DocumentAccess.boundedRead(file, limit: ShareInbox.limit))
    }

    private static func textOrFile(_ provider: NSItemProvider) async throws -> ShareInput
    {
        let markdown = "net.daringfireball.markdown"
        let isMarkdown = provider.hasItemConformingToTypeIdentifier(markdown)
        let type = isMarkdown ? markdown : UTType.plainText.identifier
        guard provider.hasItemConformingToTypeIdentifier(type)
        else
        {
            throw ReaderFailure.unavailable
        }
        let suggested = provider.suggestedName
        return try await withCheckedThrowingContinuation
        { continuation in
            provider.loadFileRepresentation(forTypeIdentifier: type)
            { file, _ in
                continuation.resume(with: Result
                {
                    guard let file
                    else
                    {
                        throw ReaderFailure.unavailable
                    }
                    return try copyRepresentation(file, suggested: suggested, markdown: isMarkdown)
                })
            }
        }
    }

    private static func copyRepresentation(_ file: URL, suggested: String?, markdown: Bool) throws -> ShareInput
    {
        if let name = [suggested, file.lastPathComponent].compactMap({
            $0
        }).first(where: ShareInbox.accepts)
        {
            return try local(file, name: name)
        }
        if markdown
        {
            return try local(file, name: "Shared.md")
        }
        let data = try DocumentAccess.boundedRead(file, limit: ShareInbox.linkLimit)
        return try linkInput(String(decoding: data, as: UTF8.self))
    }
}
