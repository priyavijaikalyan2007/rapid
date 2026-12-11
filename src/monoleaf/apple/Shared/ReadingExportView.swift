// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: b4e5085b-713d-4dc7-b89e-72defa4cc663
// COMPONENT: Native reading-data export options
// PURPOSE: Make content, placement, and destination explicit before a Markdown write.
import SwiftUI

struct ReadingExportView: View
{
    @Binding var cleanupPolicy: ExportCleanupPolicy
    var export: (ReadingExportOptions, ReadingExportDestination) -> Void
    var cancel: () -> Void
    @State private var options = ReadingExportOptions()
    @State private var destination = ReadingExportDestination.readingDataFile

    var body: some View
    {
        VStack(spacing: 0)
        {
            Form
            {
                Section("Include")
                {
                    Toggle("Annotations", isOn: $options.includeAnnotations)
                    Toggle("Notes", isOn: $options.includeNotes)
                    Toggle("Annotation timestamps", isOn: $options.metadata.timestamps)
                        .disabled(!options.includeAnnotations)
                    Toggle("Recorded author/device labels", isOn: $options.metadata.identities)
                        .disabled(!options.includeAnnotations)
                }
                Section("Destination")
                {
                    Picker("Destination", selection: $destination)
                    {
                        #if os(macOS)
                        Text("Current Markdown file").tag(ReadingExportDestination.currentFile)
                        #endif
                        Text("Annotated document copy").tag(ReadingExportDestination.documentCopy)
                        Text("Separate reading-data file").tag(ReadingExportDestination.readingDataFile)
                    }
                }
                if destination == .currentFile
                {
                    Section("After write-back")
                    {
                        Picker("Clear exported app data", selection: $cleanupPolicy)
                        {
                            ForEach(ExportCleanupPolicy.allCases)
                            {
                                Text($0.label).tag($0)
                            }
                        }
                        Text(
                            """
                            Applies only after a successful write. Newer edits stay in Monoleaf. Undo Cleanup \
                            restores cleared data.
                            """
                        )
                        .font(.caption).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                    }
                }
                Section("Placement")
                {
                    Picker("Annotation placement", selection: $options.layout)
                    {
                        Text("Section at the end").tag(ReadingExportLayout.endSection)
                        Text("Inline after highlighted blocks").tag(ReadingExportLayout.inline)
                    }.disabled(!options.includeAnnotations || destination == .readingDataFile)
                    Text(
                        "Inline annotations follow complete blocks, including tables and code. Notes appear at the end."
                    )
                    .font(.caption).foregroundStyle(.secondary)
                    Text(
                        """
                        Exports replace marked Monoleaf sections. Copies retain app data. Current-file cleanup \
                        follows the selected policy.
                        """
                    )
                    .font(.caption).foregroundStyle(.secondary)
                }
            }.formStyle(.grouped)
            Divider()
            HStack
            {
                Button("Cancel", action: cancel).keyboardShortcut(.cancelAction)
                Spacer()
                Button("Export")
                {
                    var selected = options
                    selected.dataOnly = destination == .readingDataFile
                    export(selected, destination)
                }
                .keyboardShortcut(.defaultAction)
                .disabled(!options.includeAnnotations && !options.includeNotes)
            }.padding()
        }
        #if os(macOS)
        .frame(minWidth: 320, idealWidth: 560, minHeight: 440)
        #else
        .frame(minWidth: 320)
        #endif
    }
}
