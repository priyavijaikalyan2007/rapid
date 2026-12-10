// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: 3fc8d398-faf7-4b18-8d68-f6f2a6ea3380
// COMPONENT: Adaptive native reader actions
// PURPOSE: Expose frequent reading controls at the available width and keep secondary actions in a native menu.
// FLOW: Toolbar or keyboard action -> existing reader session service.
import SwiftUI

struct MobileReaderToolbar: ToolbarContent
{
    @ObservedObject var session: ReaderSession
    var openFile: () -> Void
    var openFolder: () -> Void
    var exportCopy: () -> Void

    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.verticalSizeClass) private var verticalSizeClass

    private var expanded: Bool
    {
        horizontalSizeClass == .regular && verticalSizeClass != .compact
    }

    @ToolbarContentBuilder var body: some ToolbarContent
    {
        if expanded
        {
            ToolbarItemGroup(placement: .topBarLeading)
            {
                historyButtons
                sidebarButton
            }
        }
        ToolbarItemGroup(placement: .topBarTrailing)
        {
            Button(action: openFile)
            {
                Label("Open File", systemImage: "doc.badge.plus")
            }.keyboardShortcut("o")
            if expanded
            {
                ReaderAppearanceControl()
                layoutButton
                zoomOutButton
                zoomMenu
                zoomInButton
            }
            Button
            {
                session.annotations.shown.toggle()
            } label: {
                Label("Notes and Annotations", systemImage: "sidebar.right")
            }.disabled(session.url == nil)
            documentActions
        }
        if !expanded
        {
            ToolbarItemGroup(placement: .bottomBar)
            {
                historyButtons
                Spacer()
                sidebarButton
                Spacer()
                ReaderAppearanceControl()
                layoutButton
                zoomMenu
            }
        }
    }

    @ViewBuilder private var historyButtons: some View
    {
        Button
        {
            session.go(-1)
        } label: {
            Label("Back", systemImage: "chevron.backward")
        }
        .disabled(!session.canGoBack || session.isLoading)
        .accessibilityIdentifier("reader-back")
        Button
        {
            session.go(1)
        } label: {
            Label("Forward", systemImage: "chevron.forward")
        }
        .disabled(!session.canGoForward || session.isLoading)
        .accessibilityIdentifier("reader-forward")
    }

    private var sidebarButton: some View
    {
        Button
        {
            session.showSidebar.toggle()
        } label: {
            Label("Files and Contents", systemImage: "sidebar.left")
        }.accessibilityIdentifier("reader-sidebar-toggle")
    }

    private var layoutButton: some View
    {
        let paged = session.preferences.layoutMode == "pages"
        return Button
        {
            session.setLayout(paged ? "pageless" : "pages")
        } label: {
            Label(paged ? "Use Pageless View" : "Use Paged View", systemImage: paged ? "text.alignleft" : "doc.text")
        }
        .accessibilityIdentifier("reader-layout-toggle")
        .accessibilityValue(paged ? "Pages" : "Pageless")
        .help(paged ? "Switch to Pageless" : "Switch to Pages")
    }

    private var zoomOutButton: some View
    {
        Button
        {
            session.changeReaderZoom(-0.25)
        } label: {
            Label("Zoom Out", systemImage: "minus.magnifyingglass")
        }.disabled(session.url == nil || session.readerZoom <= 0.5)
        .accessibilityIdentifier("reader-zoom-out")
    }

    private var zoomInButton: some View
    {
        Button
        {
            session.changeReaderZoom(0.25)
        } label: {
            Label("Zoom In", systemImage: "plus.magnifyingglass")
        }.disabled(session.url == nil || session.readerZoom >= 3)
        .accessibilityIdentifier("reader-zoom-in")
    }

    private var zoomMenu: some View
    {
        Menu
        {
            if session.preferences.layoutMode == "pages"
            {
                Button("Fit Page Width")
                {
                    session.setReaderZoom(1)
                }
                Divider()
            }
            Picker("Zoom", selection: Binding(get: {
                session.readerZoom
            }, set: session.setReaderZoom))
            {
                ForEach([0.5, 0.75, 1, 1.25, 1.5, 2, 3], id: \.self)
                { value in
                    Text(value.formatted(.percent.precision(.fractionLength(0)))).tag(value)
                }
            }.pickerStyle(.inline)
            if !expanded
            {
                Divider()
                zoomOutButton
                zoomInButton
            }
        } label: {
            Text(session.preferences.layoutMode == "pages" && session.readerZoom == 1
                ? "Fit" : session.readerZoom.formatted(.percent.precision(.fractionLength(0))))
        }
        .disabled(session.url == nil)
        .accessibilityLabel("Zoom")
        .accessibilityValue(session.readerZoom.formatted(.percent.precision(.fractionLength(0))))
        .accessibilityIdentifier("reader-zoom-level")
        .help("Choose a reading zoom level")
    }

    private var documentActions: some View
    {
        Menu
        {
            Button("Open Folder", systemImage: "folder", action: openFolder)
            Button("Open Markdown URL", systemImage: "link")
            {
                session.showURLImport = true
            }
            Button("Files and Contents", systemImage: "sidebar.left")
            {
                session.showSidebar.toggle()
            }
            Button("Find in Document", systemImage: "magnifyingglass")
            {
                session.showFind = true
            }.keyboardShortcut("f").disabled(session.url == nil)
            Button("Settings", systemImage: "textformat.size")
            {
                session.showSettings = true
            }
            Menu("View and Navigation", systemImage: "rectangle.and.text.magnifyingglass")
            {
                navigationActions
            }
            Menu("Export and Print", systemImage: "square.and.arrow.up")
            {
                exportActions
            }
        } label: {
            Label("Document Actions", systemImage: "ellipsis.circle")
        }
    }

    @ViewBuilder private var navigationActions: some View
    {
        Button("Refresh", systemImage: "arrow.clockwise")
        {
            session.refresh()
        }.disabled(session.url == nil)
        Button("Copy Document Path", systemImage: "doc.on.doc")
        {
            if let url = session.url
            {
                session.copy(url.path)
            }
        }.disabled(session.url == nil)
        Menu("Reading Layout", systemImage: "rectangle.split.1x2")
        {
            Button("Pageless")
            {
                session.setLayout("pageless")
            }
            Button("Pages")
            {
                session.setLayout("pages")
            }
        }
        Button("Back", systemImage: "chevron.left")
        {
            session.go(-1)
        }
        Button("Forward", systemImage: "chevron.right")
        {
            session.go(1)
        }
    }

    @ViewBuilder private var exportActions: some View
    {
        Button("Export Reading Data…", systemImage: "square.and.arrow.up")
        {
            session.showExportOptions = true
        }.disabled(session.url == nil || !session.annotations.ready)
        Button("Export a Copy…", action: exportCopy)
            .disabled(session.url == nil || !session.annotations.ready)
        Button("Print…", systemImage: "printer")
        {
            session.command(["type": "print"])
        }.keyboardShortcut("p").disabled(session.url == nil)
    }
}
