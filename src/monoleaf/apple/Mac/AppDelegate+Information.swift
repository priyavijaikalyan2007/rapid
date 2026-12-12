// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: 07fb9c7a-3367-41d4-bc34-3aa4fbba72ac
// COMPONENT: Mac information menu routing
// PURPOSE: Present About and Help through their existing native Settings categories.
import AppKit

extension AppDelegate
{
    @objc func showAbout(_ sender: Any?)
    {
        showInformationCategory(.about)
    }

    @objc func showHelp(_ sender: Any?)
    {
        showInformationCategory(.help)
    }

    /// Reuse the reader's Settings sheet, including when another category is already open.
    private func showInformationCategory(_ category: ReaderSettingsCategory)
    {
        let controller = current ?? createWindow()
        controller.session.settingsCategory = category
        controller.session.showSettings = true
        controller.window?.makeKeyAndOrderFront(nil)
    }
}
