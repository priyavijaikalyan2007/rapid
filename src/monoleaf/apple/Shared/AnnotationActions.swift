// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: 12db08f9-5095-488b-8bf1-a918ed3d4ea4
// COMPONENT: Discoverable bulk annotation actions
// PURPOSE: Keep expansion visible and require scoped confirmation before a durable, undoable clear.
import SwiftUI

struct AnnotationActions: View
{
    @ObservedObject var controller: AnnotationController
    let documentName: String
    @State private var confirmClear = false

    var body: some View
    {
        ViewThatFits(in: .horizontal)
        {
            HStack
            { expansion
                Spacer()
                deletion
            }
            VStack(alignment: .leading)
            {
                HStack
                {
                    expansion
                }
                HStack
                { Spacer()
                    deletion
                }
            }
        }
        .controlSize(.small)
        .alert(
            controller.records
                .count == 1 ? "Delete this annotation?" : "Delete all \(controller.records.count) annotations?",
            isPresented: $confirmClear
        )
        {
            Button("Delete All Annotations", role: .destructive)
            {
                controller.clearAllAnnotations()
            }
            .accessibilityIdentifier("confirm-clear-annotations")
            Button("Cancel", role: .cancel)
            {
            }
        } message: {
            Text(
                """
                This clears annotations in \(documentName). Notes and Markdown stay unchanged. Undo is available \
                until another annotation edit.
                """
            )
        }
    }

    private var expansion: some View
    {
        Group
        {
            Button
            {
                controller.expandAll()
            } label: {
                Label("Expand All", systemImage: "chevron.down.2")
            }
            .accessibilityIdentifier("expand-all-annotations")
            Button
            {
                controller.collapseAll()
            } label: {
                Label("Collapse All", systemImage: "chevron.up.2")
            }
            .accessibilityIdentifier("collapse-all-annotations")
        }.disabled(controller.records.isEmpty)
    }

    @ViewBuilder private var deletion: some View
    {
        if controller.canUndoClear
        {
            Button("Undo Delete")
            {
                controller.undoClearAnnotations()
            }
            .accessibilityIdentifier("undo-clear-annotations")
        }
        Button(role: .destructive)
        {
            confirmClear = true
        } label: {
            Label("Delete All Annotations", systemImage: "trash")
        }
        .labelStyle(.iconOnly).help("Delete all annotations in this document")
        .accessibilityIdentifier("clear-annotations")
        .disabled(controller.records.isEmpty || controller.pending > 0 || controller.bulkOperation)
    }
}
