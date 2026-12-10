// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: 83b707e5-ee50-44dd-b242-e9a154d3b8b4
// COMPONENT: Native reading navigation
// PURPOSE: Present a folder workspace as a bounded, accessible native card.
import SwiftUI

struct WorkspaceCard: View
{
    let record: WorkspaceRecord
    var detail: String? = nil
    var selected = false
    var action: () -> Void

    var body: some View
    {
        Button(action: action)
        {
            VStack(alignment: .leading, spacing: 12)
            {
                HStack
                {
                    Image(systemName: "folder.fill").font(.title).foregroundStyle(.tint)
                    Spacer()
                    if selected
                    {
                        Image(systemName: "checkmark.circle.fill").foregroundStyle(.tint)
                    }
                }.accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 4)
                {
                    Text(record.title).font(.headline).foregroundStyle(.primary).lineLimit(2)
                    Text(record.folder.deletingLastPathComponent().lastPathComponent)
                        .font(.caption).foregroundStyle(.secondary).lineLimit(1)
                    if let detail
                    {
                        Text(detail).font(.caption).foregroundStyle(.secondary).lineLimit(2)
                    }
                }
            }
            .frame(maxWidth: .infinity, minHeight: 100, alignment: .topLeading)
            .padding(16)
            .background(.background, in: RoundedRectangle(cornerRadius: 10))
            .overlay(RoundedRectangle(cornerRadius: 10).strokeBorder(.separator, lineWidth: 1))
            .contentShape(RoundedRectangle(cornerRadius: 10))
        }
        .buttonStyle(.plain)
        .help(record.path)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(selected ? .isSelected : [])
        .accessibilityIdentifier("workspace-card-" + record.id)
    }
}
