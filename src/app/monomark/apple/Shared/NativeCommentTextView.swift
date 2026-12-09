// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: 421e101e-e5b4-4004-9ca1-11139870e9d3
// COMPONENT: Native multiline annotation keystrokes
// PURPOSE: Preserve Return as text and finish editing with standard modified Return keys.
#if os(macOS)
import AppKit

final class NativeCommentTextView: NSTextView
{
    override func performKeyEquivalent(with event: NSEvent) -> Bool
    {
        if finishEditing(event)
        {
            return true
        }
        return super.performKeyEquivalent(with: event)
    }

    override func keyDown(with event: NSEvent)
    {
        if !finishEditing(event)
        {
            super.keyDown(with: event)
        }
    }

    private func finishEditing(_ event: NSEvent) -> Bool
    {
        guard [36, 76].contains(event.keyCode), !event.modifierFlags.intersection([.command, .control]).isEmpty
        else
        {
            return false
        }
        window?.makeFirstResponder(nil)
        return true
    }
}
#else
import UIKit

final class NativeCommentTextView: UITextView
{
    override var keyCommands: [UIKeyCommand]?
    {
        (super.keyCommands ?? []) + [UIKeyModifierFlags.command, .control].map
        {
            let command = UIKeyCommand(input: "\r", modifierFlags: $0, action: #selector(finishEditing))
            command.wantsPriorityOverSystemBehavior = true
            command.discoverabilityTitle = "Finish Comment"
            return command
        }
    }

    @objc private func finishEditing()
    {
        window?.endEditing(true)
    }
}
#endif
