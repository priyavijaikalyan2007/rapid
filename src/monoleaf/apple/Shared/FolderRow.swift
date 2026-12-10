// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// Repository: rapid
// File GUID: 62315c7e-5a17-4053-b8bc-dc0b23f637ae
// Created: 2026
// COMPONENT: Monoleaf native UI
// PURPOSE: Present a lazy, native, keyboard-navigable folder tree.
// RELATES: ReaderSession.swift
// FLOW: Native view -> validated session -> document surface.

import SwiftUI
#if os(macOS)
import AppKit
#endif

/// Expand only the selected directory so deep trees do not block document opening.
struct FolderRow: View
{
    let entry: FolderEntry
    @ObservedObject var session: ReaderSession
    @ObservedObject private var library: ReadingLibrary
    init(entry: FolderEntry, session: ReaderSession)
    {
        self.entry = entry
        self.session = session
        library = session.library
    }

    @State private var children: [FolderEntry] = []
    @State private var expanded = false

    var body: some View
    {
        if entry.isFolder
        {
            DisclosureGroup(isExpanded: $expanded)
            {
                ForEach(children)
                { child in
                    FolderRow(entry: child, session: session)
                }
            }
            label: {
                Label(entry.title, systemImage: "folder")
            }
            .onChange(of: expanded)
            { _, value in
                guard value
                else
                {
                    return
                }
                Task
                {
                    do
                    {
                        children = try await Task.detached
                        {
                            try FolderEntry.children(of: entry.url)
                        }.value
                        await library.observeFiles(children.filter
                        {
                            !$0.isFolder
                        }.map
                        {
                            $0.url.path
                        })
                    }
                    catch
                    {
                        session.message = "This folder cannot be listed. Check its permissions."
                    }
                }
            }
            .task(id: session.url)
            {
                if DocumentPresentation.reveals(entry.url, document: session.url)
                {
                    expanded = true
                    do
                    {
                        children = try await Task.detached
                        {
                            try FolderEntry.children(of: entry.url)
                        }.value
                        await library.observeFiles(children.filter
                        {
                            !$0.isFolder
                        }.map
                        {
                            $0.url.path
                        })
                    }
                    catch
                    {
                        session.message = "This folder cannot be listed. Check its permissions."
                    }
                }
            }
        }
        else
        {
            Button
            {
                openFile()
            }
            label: {
                HStack
                {
                    Label(entry.title, systemImage: "doc.text")
                    Spacer()
                    if let saved = library.badges[entry.url.standardizedFileURL.path]
                    {
                        ReadingDataBadges(summary: saved)
                    }
                    if DocumentPresentation.isSelected(session.url, file: entry.url)
                    {
                        Image(systemName: "checkmark").accessibilityLabel("Current document")
                    }
                }
                .padding(4)
                .background(
                    DocumentPresentation.isSelected(session.url, file: entry.url) ? Color.accentColor
                        .opacity(0.18) : Color.clear,
                    in: RoundedRectangle(cornerRadius: 4)
                )
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .help(entry.url
                .path + "\nUse Open in New Tab from the context menu. On Mac, Command-click also opens a new tab.")
            .accessibilityLabel(entry.title)
            .accessibilityValue(accessibilitySummary)
            .contextMenu
            {
                Button("Open in New Tab")
                {
                    session.openNewTab?(entry.url, session.root, nil)
                }
            }
        }
    }

    private var accessibilitySummary: String
    {
        var values: [String] = []
        if DocumentPresentation.isSelected(session.url, file: entry.url)
        {
            values.append("Current document")
        }
        if let summary = library.badges[entry.url.standardizedFileURL.path]
        {
            if summary.annotationCount > 0
            {
                values.append("\(summary.annotationCount) saved annotations")
            }
            if summary.hasNotes
            {
                values.append("Saved notes")
            }
        }
        return values.joined(separator: ", ")
    }

    /// Follow Mac file navigation conventions while preserving the ordinary single-tab action.
    private func openFile()
    {
        #if os(macOS)
        let modifiers = NSApp.currentEvent?.modifierFlags ?? NSEvent.modifierFlags
        if modifiers.contains(.command), let openNewTab = session.openNewTab
        {
            openNewTab(entry.url, session.root, nil)
            return
        }
        #endif
        session.open(entry.url, folder: session.root)
    }
}
