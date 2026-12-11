// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: d93c2df6-c26d-4773-900e-2b525c7d1a98
// COMPONENT: Stable native multiline comment editing
// PURPOSE: Keep active native text storage authoritative during asynchronous annotation model updates.
import SwiftUI
#if os(macOS)
import AppKit

struct NativeCommentEditor: NSViewRepresentable
{
    @Binding var text: String
    var identifier: String
    var focusRequested: Bool
    var fontFamily = "ui-monospace"
    var fontSize = 14.0

    final class Coordinator: NSObject, NSTextViewDelegate
    {
        var text: Binding<String>
        var requestedFocus = false
        init(_ text: Binding<String>)
        {
            self.text = text
        }

        func textDidChange(_ notification: Notification)
        {
            if let editor = notification.object as? NSTextView
            {
                text.wrappedValue = editor.string
            }
        }
    }

    func makeCoordinator() -> Coordinator
    {
        Coordinator($text)
    }

    func makeNSView(context: Context) -> NSScrollView
    {
        let scroll = NSScrollView()
        scroll.hasVerticalScroller = true
        let editor = NativeCommentTextView(frame: NSRect(origin: .zero, size: scroll.contentSize))
        editor.isRichText = false
        editor.allowsUndo = true
        editor.font = NativeEditorFont.resolve(family: fontFamily, size: fontSize)
        editor.textColor = .textColor
        editor.backgroundColor = .textBackgroundColor
        editor.isVerticallyResizable = true
        editor.isHorizontallyResizable = false
        editor.autoresizingMask = [.width]
        editor.textContainer?.widthTracksTextView = true
        editor.textContainerInset = NSSize(width: 8, height: 8)
        editor.identifier = NSUserInterfaceItemIdentifier(identifier)
        editor.setAccessibilityLabel("Annotation comment")
        editor.delegate = context.coordinator
        editor.string = text
        scroll.documentView = editor
        return scroll
    }

    func updateNSView(_ scroll: NSScrollView, context: Context)
    {
        guard let editor = scroll.documentView as? NativeCommentTextView
        else
        {
            return
        }
        context.coordinator.text = $text
        editor.isEditable = context.environment.isEnabled
        let font = NativeEditorFont.resolve(family: fontFamily, size: fontSize)
        if editor.font != font
        {
            let selection = editor.selectedRanges
            editor.font = font
            editor.typingAttributes[.font] = font
            editor.selectedRanges = selection
        }
        if editor.window?.firstResponder !== editor, editor.string != text
        {
            editor.string = text
        }
        if focusRequested, !context.coordinator.requestedFocus
        {
            context.coordinator.requestedFocus = true
            DispatchQueue.main.async
            {
                editor.window?.makeFirstResponder(editor)
            }
        }
    }
}
#else
import UIKit

struct NativeCommentEditor: UIViewRepresentable
{
    @Binding var text: String
    var identifier: String
    var focusRequested: Bool
    var fontFamily = "ui-monospace"
    var fontSize = 14.0

    final class Coordinator: NSObject, UITextViewDelegate
    {
        var text: Binding<String>
        var requestedFocus = false
        init(_ text: Binding<String>)
        {
            self.text = text
        }

        func textViewDidChange(_ editor: UITextView)
        {
            text.wrappedValue = editor.text
        }
    }

    func makeCoordinator() -> Coordinator
    {
        Coordinator($text)
    }

    func makeUIView(context: Context) -> NativeCommentTextView
    {
        let editor = NativeCommentTextView()
        editor.font = NativeEditorFont.resolve(family: fontFamily, size: fontSize)
        editor.adjustsFontForContentSizeCategory = true
        editor.backgroundColor = .secondarySystemBackground
        editor.autocorrectionType = .no
        editor.smartQuotesType = .no
        editor.smartDashesType = .no
        editor.textContainerInset = UIEdgeInsets(top: 8, left: 8, bottom: 8, right: 8)
        editor.accessibilityIdentifier = identifier
        editor.accessibilityLabel = "Annotation comment"
        editor.delegate = context.coordinator
        editor.text = text
        return editor
    }

    func updateUIView(_ editor: NativeCommentTextView, context: Context)
    {
        context.coordinator.text = $text
        editor.isEditable = context.environment.isEnabled
        let font = NativeEditorFont.resolve(family: fontFamily, size: fontSize)
        if editor.font != font
        {
            let selection = editor.selectedRange
            editor.font = font
            editor.typingAttributes[.font] = font
            editor.selectedRange = selection
        }
        if !editor.isFirstResponder, editor.text != text
        {
            editor.text = text
        }
        if focusRequested, !context.coordinator.requestedFocus
        {
            context.coordinator.requestedFocus = true
            DispatchQueue.main.async
            {
                editor.becomeFirstResponder()
            }
        }
    }
}
#endif
