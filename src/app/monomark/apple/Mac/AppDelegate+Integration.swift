// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: 1a200fd2-25eb-4f2d-9a0c-694b54d65850
// COMPONENT: Native document and URL integration
// PURPOSE: Expose explicit Markdown defaults, Finder Services and remote-opening commands.
import AppKit
import UniformTypeIdentifiers

extension AppDelegate
{
    @objc func highlightSelection(_ sender: Any?)
    {
        guard !(current?.window?.firstResponder is NSTextView)
        else
        {
            return
        }
        current?.session.command(["type": "highlightSelection", "focusComment": false])
    }

    @objc func commentSelection(_ sender: Any?)
    {
        guard !(current?.window?.firstResponder is NSTextView)
        else
        {
            return
        }
        current?.session.command(["type": "highlightSelection", "focusComment": true])
    }

    func application(_ application: NSApplication, open urls: [URL])
    {
        for url in urls.prefix(100)
        {
            if url.isFileURL
            {
                self.application(application, openFiles: [url.path])
                continue
            }
            if url.scheme == "monoleaf", url.host == "set-default-markdown"
            {
                setDefaultMarkdown(nil)
                continue
            }
            do
            {
                let source = try RemoteMarkdownLocation.sharedURL(url)
                let controller = current?.session.url == nil && current?.session.root == nil
                    ? (current ?? createWindow()) : createWindow(tabbedWith: current)
                controller.session.beginRemoteImport(source.absoluteString)
            }
            catch
            {
                (current ?? createWindow()).session.message = error.localizedDescription
            }
        }
    }

    @objc func openMarkdownURL(_ sender: Any?)
    {
        (current ?? createWindow()).session.showURLImport = true
    }

    @objc func refreshFinderActions(_ sender: Any?)
    {
        NSApp.servicesProvider = self
        NSUpdateDynamicServices()
        (current ?? createWindow()).session.message =
            """
            Finder: right-click files or folders, then Services > Open in Monoleaf. Enable it in Keyboard > \
            Keyboard Shortcuts > Services if hidden.
            """
    }

    @objc func openInMonoleaf(
        _ pasteboard: NSPasteboard, userData: String?, error: AutoreleasingUnsafeMutablePointer<NSString?>
    )
    {
        var urls = pasteboard.readObjects(forClasses: [NSURL.self], options: nil) as? [URL] ?? []
        if urls.isEmpty,
           let paths = pasteboard
               .propertyList(forType: NSPasteboard.PasteboardType("NSFilenamesPboardType")) as? [String]
        {
            urls = paths.map
            {
                URL(fileURLWithPath: $0)
            }
        }
        guard !urls.isEmpty
        else
        {
            error.pointee = "Select a Markdown file, folder or public Markdown URL."
            return
        }
        application(NSApp, open: urls)
    }

    @objc func setDefaultMarkdown(_ sender: Any?)
    {
        let alert = NSAlert()
        alert.messageText = "Use Monoleaf for Markdown files?"
        alert.informativeText = """
            This changes the default for .md, .markdown and .mdown files. Finder folders and other text files keep \
            their current defaults.
            """
        alert.addButton(withTitle: "Use Monoleaf")
        alert.addButton(withTitle: "Cancel")
        guard alert.runModal() == .alertFirstButtonReturn
        else
        {
            return
        }
        Task
        {
            do
            {
                let types = ["md", "markdown", "mdown"].compactMap
                {
                    UTType(filenameExtension: $0)
                }
                let broadTypes = [UTType.plainText, .text, .data, .content, .folder].map(\.identifier)
                let identifiers = Set(types.map(\.identifier)).subtracting(broadTypes)
                guard !identifiers.isEmpty
                else
                {
                    let notice = NSAlert()
                    notice.messageText = "Markdown file types are not registered yet."
                    notice.informativeText = "Move Monoleaf to Applications, reopen it, then try again."
                    notice.runModal()
                    return
                }
                for id in identifiers
                {
                    guard let type = UTType(id)
                    else
                    {
                        continue
                    }
                    try await NSWorkspace.shared.setDefaultApplication(at: Bundle.main.bundleURL, toOpen: type)
                }
                (current ?? createWindow(
                )).session.message = "Monoleaf is the default Markdown viewer. Shell open uses this default too."
            }
            catch
            {
                NSAlert(error: error).runModal()
            }
        }
    }
}
