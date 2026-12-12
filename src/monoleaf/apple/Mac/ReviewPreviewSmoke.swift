// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: e61ba4ba-955f-436c-b419-b58979118bc2
// COMPONENT: Local Markdown previews
// PURPOSE: Render bounded local content and preserve preferred preview dimensions.
import AppKit
import Foundation
import WebKit

@MainActor enum ReviewPreviewSmoke
{
    static func run(session: ReaderSession) async throws -> [String: Bool]
    {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent("monoleaf-preview-\(UUID())")
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: root) }
        let source = root.appendingPathComponent("Reader.md")
        let linked = root.appendingPathComponent("Preview.md")
        try "# Reader\n\n[Preview](Preview.md)\n".write(to: source, atomically: true, encoding: .utf8)
        let markdown = "<!-- Copyright private -->\n# Preview title\n\n**Bold** and `code`.\n\n" +
            (1 ... 80).map
            {
                "Paragraph \($0). Scrollable preview text.\n\n"
            }.joined()
        try markdown.write(to: linked, atomically: true, encoding: .utf8)
        session.previewSettings.preferences = LinkPreviewPreferences()
        session.preferences.layoutMode = "pageless"
        session.open(source, folder: root)
        guard let view = session.webView
        else
        {
            throw ReaderFailure.unavailable
        }
        try await wait(view, "!!document.querySelector('#monoleaf-document a')")
        _ = try await view.evaluateJavaScript(
            """
            document.querySelector('#monoleaf-document a').dispatchEvent(new \
            PointerEvent('pointerover',{bubbles:true,pointerType:'mouse'}))
            """
        )
        try await wait(view, "!!document.querySelector('#monoleaf-preview-text strong')")
        var checks = try await view.evaluateJavaScript(
            """
            (() => {
                const box=document.getElementById('monoleaf-preview');
                const text=document.getElementById('monoleaf-preview-text');
                text.scrollTop=100;
                return {
                    markdown:text.querySelector('h1').textContent==='Preview title' && text.querySelector('code').textContent==='code',
                    commentsHidden:!text.textContent.includes('Copyright private'),
                    contentScrolls:text.scrollTop>0 && getComputedStyle(text).overflowY==='auto' && !box.hidden,
                    noDocumentNavigation:window.Monoleaf.metrics().blocks===2
                };
            })()
            """
        ) as? [String: Bool] ?? [:]
        _ = try await view.evaluateJavaScript("document.getElementById('monoleaf-preview-text').scrollTop=0")
        try await snapshot(view)
        checks["zoomAndFit"] = try await geometry(view)
        _ = try await view.evaluateJavaScript(
            """
            window.Monoleaf.command({type:'zoom',value:0});
            document.getElementById('monoleaf-preview-resize').focus();
            document.getElementById('monoleaf-preview-resize').dispatchEvent(new KeyboardEvent('keydown',
                {key:'ArrowRight',bubbles:true,cancelable:true}));
            """
        )
        try await Task.sleep(for: .milliseconds(150))
        checks["keyboardSizeStored"] = session.previewSettings.preferences.lastWidth == 500
        checks["sourceUnchanged"] = try String(contentsOf: linked, encoding: .utf8) == markdown
        _ = try await view.evaluateJavaScript(
            "document.dispatchEvent(new KeyboardEvent('keydown',{key:'Escape',bubbles:true}))"
        )
        checks["dismissed"] = try await view.evaluateJavaScript(
            "document.getElementById('monoleaf-preview').hidden"
        ) as? Bool == true
        return checks
    }

    private static func snapshot(_ view: WKWebView) async throws
    {
        guard let path = ProcessInfo.processInfo.environment["MONOLEAF_PREVIEW_SNAPSHOT"]
        else
        {
            return
        }
        let image = try await view.takeSnapshot(configuration: nil)
        guard let tiff = image.tiffRepresentation,
              let data = NSBitmapImageRep(data: tiff)?.representation(using: .png, properties: [:])
        else
        {
            throw ReaderFailure.unavailable
        }
        try data.write(to: URL(fileURLWithPath: path), options: .atomic)
    }

    private static func geometry(_ view: WKWebView) async throws -> Bool
    {
        try await view.evaluateJavaScript(
            """
            (() => {
                const box=document.getElementById('monoleaf-preview');
                const original=window.innerWidth;
                const result=[0.5,1,2].every(scale => {
                    window.Monoleaf.command({type:'zoom',scale});
                    const rect=box.getBoundingClientRect();
                    return Math.abs(rect.width-480)<2 && rect.left>=6 && rect.top>=6 &&
                        rect.right<=window.innerWidth-6 && rect.bottom<=window.innerHeight-6;
                });
                return result && original===window.innerWidth;
            })()
            """
        ) as? Bool == true
    }

    private static func wait(_ view: WKWebView, _ condition: String) async throws
    {
        for _ in 0 ..< 100
        {
            if try await view.evaluateJavaScript(condition) as? Bool == true
            {
                return
            }
            try await Task.sleep(for: .milliseconds(100))
        }
        throw ReaderFailure.unavailable
    }
}
