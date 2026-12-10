// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// Repository: rapid
// File GUID: 25037606-3aba-4db2-a0d1-9b4ee63533e6
// Created: 2026
// COMPONENT: Native Settings navigation
// PURPOSE: Configure native reading preferences without editing source documents.
// RELATES: ReaderSession.swift
// FLOW: Native view -> validated session -> document surface.

import SwiftUI

/// Native categories retain automatic saves and collapse into a navigation stack at compact widths.
struct ReaderSettings: View
{
    @ObservedObject var session: ReaderSession
    @AppStorage("appearance-mode") var appearance = "system"
    @State var palette = false
    @State var tablePaletteDark = false
    @State private var compactColumn: NavigationSplitViewColumn = .sidebar

    var body: some View
    {
        VStack(spacing: 0)
        {
            NavigationSplitView(preferredCompactColumn: $compactColumn)
            {
                List(ReaderSettingsCategory.allCases, selection: $session.settingsCategory)
                { item in
                    NavigationLink(value: item)
                    {
                        Label(item.rawValue, systemImage: item.symbol)
                    }
                    .accessibilityIdentifier("settings-category-" + item.rawValue)
                }
                .navigationTitle("Settings")
                .navigationSplitViewColumnWidth(min: 180, ideal: 210, max: 240)
            }
            detail:
            {
                detail
            }
            .navigationSplitViewStyle(.balanced)
            footer
        }
        .sheet(isPresented: $palette)
        {
            ReaderPaletteSettings(session: session)
        }
        #if os(macOS)
        .frame(minWidth: 760, idealWidth: 880, minHeight: 560, idealHeight: 640)
        #endif
    }

    /// Reserve real layout height so native Form content cannot extend behind the action bar.
    private var footer: some View
    {
        VStack(spacing: 0)
        {
            Divider()
            HStack
            {
                reset
                Spacer()
                done
            }.padding(12)
        }.background(.regularMaterial)
    }

    private var detail: some View
    {
        Form
        {
            categorySections(session.settingsCategory ?? .appearance)
        }
        .formStyle(.grouped)
        .navigationTitle((session.settingsCategory ?? .appearance).rawValue)
        .id(session.settingsCategory)
    }

    @ViewBuilder private func categorySections(_ category: ReaderSettingsCategory) -> some View
    {
        switch category
        {
        case .appearance: appearanceSection
            colorsSection
        case .readingLayout: readingLayoutSection
        case .fonts: fontsSection
        case .textSize: textSizeSection
        case .navigation: navigationSection
        case .tables: tablesSection
        case .remoteContent: RemoteContentOptions(settings: session.remoteSettings)
        case .history: historySection
        case .annotations: annotationsSection
        case .help: ReaderHelpContent()
        case .about: ReaderAboutContent()
        }
    }

    private var reset: some View
    {
        Button("Reset Reader Settings")
        {
            session.preferences = ReaderPreferences()
        }
        .help("Restore reader settings for this document and defaults for new documents")
    }

    private var done: some View
    {
        Button("Done")
        {
            session.updatePreferences()
            session.showSettings = false
        }.keyboardShortcut(.defaultAction)
    }
}
