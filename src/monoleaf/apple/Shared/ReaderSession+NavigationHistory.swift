// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// Repository: rapid
// File GUID: dc667939-1fd3-4267-a767-1593311b7201
// Created: 2026
// COMPONENT: Native reading-location history adapter
// PURPOSE: Capture immediate viewport positions and restore without adding history stops.
import Foundation
import WebKit

extension ReaderSession
{
    func navigationState(_ position: [String: Any], base: ReadingState) -> ReadingState
    {
        var saved = base
        saved.anchor = String((position["anchor"] as? String ?? saved.anchor).prefix(512))
        saved.offset = ReaderPreferences.bound(
            position["offset"] as? Double ?? saved.offset,
            -100000 ... 100000,
            fallback: 0
        )
        saved.progress = ReaderPreferences.bound(
            position["progress"] as? Double ?? saved.progress,
            0 ... 1,
            fallback: 0
        )
        saved.zoom = ReaderPreferences.bound(position["zoom"] as? Double ?? saved.zoom, 0.5 ... 3, fallback: 1)
        return saved
    }

    func captureNavigationState(base: ReadingState?, view: WKWebView?, epoch: String) async -> ReadingState?
    {
        guard let base
        else
        {
            return nil
        }
        guard let view,
              let value = try? await view.callAsyncJavaScript(
                  "return window.Monoleaf.readingPosition()", arguments: [:], in: nil, contentWorld: .page
              ) as? [String: Any], value["epoch"] as? String == epoch
        else
        {
            return base
        }
        return navigationState(value, base: base)
    }

    func recordNavigationJump(_ message: [String: Any])
    {
        guard let state, let origin = message["from"] as? [String: Any],
              let destination = message["target"] as? [String: Any]
        else
        {
            return
        }
        let departure = navigationState(origin, base: state)
        let target = navigationState(destination, base: state)
        navigation.record(target, from: departure)
        self.state = target
        checkpoint()
        objectWillChange.send()
    }

    func navigationForNewTab() -> ReadingNavigationHistory
    {
        var trail = navigation
        if let state
        {
            trail.updateCurrent(state)
        }
        return trail
    }

    func go(_ direction: Int)
    {
        guard !isLoading, !navigationInFlight,
              direction == -1 ? navigation.canGoBack : direction == 1 && navigation.canGoForward
        else
        {
            return
        }
        navigationInFlight = true
        let epoch = documentEpoch
        let base = state
        let view = webView
        Task
        {
            defer { navigationInFlight = false }
            guard let departure = await captureNavigationState(base: base, view: view, epoch: epoch),
                  documentEpoch == epoch
            else
            {
                return
            }
            var candidate = navigation
            guard let target = candidate.move(direction, from: departure)
            else
            {
                return
            }
            if ReadingNavigationHistory.sameDocument(departure, target)
            {
                navigation = candidate
                restoreNavigationPosition(target)
            }
            else
            {
                let file = resolve(target.bookmark) ?? URL(fileURLWithPath: target.path)
                let folder = resolve(target.rootBookmark) ?? target.rootPath.map
                {
                    URL(fileURLWithPath: $0)
                }
                open(file, folder: folder, addHistory: false, resume: target, restoringNavigation: candidate)
            }
            objectWillChange.send()
        }
    }

    private func restoreNavigationPosition(_ target: ReadingState)
    {
        guard var saved = state
        else
        {
            return
        }
        saved.anchor = target.anchor
        saved.offset = target.offset
        saved.progress = target.progress
        saved.zoom = target.zoom
        state = saved
        readerZoom = target.zoom
        command(["type": "restorePosition", "value": [
            "anchor": target.anchor, "offset": target.offset, "progress": target.progress, "zoom": target.zoom
        ]])
        checkpoint()
    }
}
