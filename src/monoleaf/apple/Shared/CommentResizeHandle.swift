// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: adf03b84-ec54-4ce9-97c1-b7c48f9945fd
// COMPONENT: Accessible comment resizing
// PURPOSE: Resize one comment independently, with native preset and accessibility alternatives.
import SwiftUI

struct CommentResizeHandle: View
{
    @Binding var height: Double
    let identifier: String
    @State private var startingHeight: Double?

    var body: some View
    {
        HStack
        {
            Spacer()
            Image(systemName: "line.3.horizontal").foregroundStyle(.secondary)
            Spacer()
        }
        #if os(iOS)
        .frame(height: 44)
        #else
        .frame(height: 24)
        #endif
        .contentShape(Rectangle())
        .highPriorityGesture(DragGesture(minimumDistance: 2).onChanged
        { value in
            if startingHeight == nil
            {
                startingHeight = height
            }
            height = ReaderPreferences.bound(
                (startingHeight ?? height) + value.translation.height,
                96 ... 600,
                fallback: 140
            )
        }.onEnded
        { _ in
            startingHeight = nil
        })
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Resize comment")
        .accessibilityValue("\(Int(height)) points")
        .accessibilityIdentifier(identifier)
        .accessibilityAdjustableAction
        { direction in
            height = min(600, max(96, height + (direction == .increment ? 40 : -40)))
        }
        .help("Drag to resize this comment. The context menu offers preset sizes.")
        .contextMenu
        {
            Button("Compact Comment")
            {
                height = 96
            }
            Button("Medium Comment")
            {
                height = 180
            }
            Button("Large Comment")
            {
                height = 320
            }
        }
    }
}
