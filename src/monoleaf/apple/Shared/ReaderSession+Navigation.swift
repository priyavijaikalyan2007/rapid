// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// Repository: rapid
// File GUID: af2d0f79-aad7-4c55-a9db-6d28d0d17d02
// Created: 2026
// COMPONENT: Monoleaf session adapter
// PURPOSE: Isolate Navigation from document lifecycle and persistence.
// RELATES: ReaderSession.swift
// FLOW: Native action -> validated session operation.

import Foundation
import SwiftUI
import WebKit
#if os(macOS)
import AppKit
#else
import UIKit
#endif

extension ReaderSession
{
    var canGoBack: Bool
    {
        !isLoading && !navigationInFlight && navigation.canGoBack
    }

    var canGoForward: Bool
    {
        !isLoading && !navigationInFlight && navigation.canGoForward
    }

    /// A preset replaces reader magnification instead of accumulating relative steps.
    func setReaderZoom(_ scale: Double)
    {
        guard url != nil
        else
        {
            return
        }
        readerZoom = ReaderPreferences.bound(scale, 0.5 ... 3, fallback: 1)
        state?.zoom = readerZoom
        #if os(iOS)
        webView?.scrollView.setZoomScale(1, animated: false)
        #endif
        command(["type": "zoom", "scale": readerZoom])
        checkpoint()
    }

    func changeReaderZoom(_ delta: Double)
    {
        setReaderZoom(readerZoom + delta)
    }

    func navigate(_ href: String, newTab: Bool = false)
    {
        guard let url, let root
        else
        {
            return
        }
        if let remote = RemoteMarkdownLocation.markdownLink(href, relativeTo: remoteSource)
        {
            beginRemoteImport(remote.absoluteString, fragment: remote.fragment, preferCached: true)
            return
        }
        if let remoteSource, !href.hasPrefix("#"),
           let remote = URL(string: href, relativeTo: remoteSource)?.absoluteURL,
           remote.scheme == "https"
        {
            #if os(macOS)
            NSWorkspace.shared.open(remote)
            #else
            UIApplication.shared.open(remote)
            #endif
            return
        }
        switch LinkPolicy.resolve(href, relativeTo: url, root: root)
        {
        case .fragment(let id): command(["type": "jump", "id": id])
        case .document(let target, let fragment):
            if newTab, let openNewTab { openNewTab(target, root, fragment) }
            else { open(target, folder: root, fragment: fragment) }
        case .external(let target):
            #if os(macOS)
            NSWorkspace.shared.open(target)
            #else
            UIApplication.shared.open(target)
            #endif
        case .file(let target):
            #if os(macOS)
            NSWorkspace.shared.open(target)
            #else
            UIApplication.shared.open(target)
            #endif
        case .denied:
            message = root == url
                ? """
                    Open the containing folder to follow links to other local files. Use Open Folder in Files and \
                    Contents.
                    """
                : ReaderFailure.denied.localizedDescription
        }
    }

    func preview(_ href: String, request: Int)
    {
        guard let url, let root
        else
        {
            return
        }
        let ticket = documentEpoch
        Task
        {
            var reply: [String: Any] = [
                "type": "preview",
                "href": href,
                "previewID": request,
                "text": "Preview available for Markdown files inside the opened folder."
            ]
            if case .document(let target, _) = LinkPolicy.resolve(href, relativeTo: url, root: root)
            {
                if let markdown = try? await Task.detached(operation: {
                    try PreviewLoader.load(target, root: root)
                }).value
                {
                    reply["markdown"] = markdown
                    reply["baseURL"] = target.absoluteString
                }
                else
                {
                    reply["text"] = "The preview is unavailable. Open the file or its folder to check access."
                }
            }
            guard ticket == documentEpoch
            else
            {
                return
            }
            command(reply)
        }
    }
}
