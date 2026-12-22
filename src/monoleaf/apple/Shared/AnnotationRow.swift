// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: 2ab615d9-cd45-4f84-8bda-a3d111d7ac43
// COMPONENT: Native reading annotations
// PURPOSE: Show numbered exact quotations followed by a resizable plain-text comment and saved metadata.
import SwiftUI

struct AnnotationRow: View
{
    let annotation: ReadingAnnotation
    var number: Int
    var focusRequested = false
    var unresolved: Bool
    let appearance: InspectorAppearance
    let attribution: AnnotationAttributionSettings
    @Binding var expanded: Bool
    @Binding var commentHeight: Double
    var update: (ReadingAnnotation) -> Void
    var remove: (ReadingAnnotation) -> Void
    var navigate: () -> Void
    private var quotation: String
    {
        annotation.anchors.map(\.quote).joined(separator: "\n")
    }

    var body: some View
    {
        DisclosureGroup(isExpanded: $expanded)
        {
            VStack(alignment: .leading, spacing: 8)
            {
                quotedText
                if unresolved
                {
                    Text("Monoleaf could not match this quotation to a single passage in the document.")
                        .font(.caption).foregroundStyle(.secondary)
                }
                comment
                footer
                AnnotationMetadataView(annotation: annotation, settings: attribution)
            }
        } label: {
            Button
            {
                expanded = true
                navigate()
            } label: {
                VStack(alignment: .leading, spacing: 4)
                {
                    Text("Annotation \(number)").font(.headline)
                    if !expanded
                    {
                        Text(verbatim: quotation).lineLimit(2).font(contentFont)
                    }
                }.frame(maxWidth: .infinity, alignment: .leading).contentShape(Rectangle())
            }.buttonStyle(.plain).help("Expand and jump to this quotation")
        }
        .padding(10)
        .background(.quaternary.opacity(0.3), in: RoundedRectangle(cornerRadius: 8))
    }

    private var contentFont: Font
    {
        NativeEditorFont.display(family: appearance.annotationFontFamily, size: appearance.annotationSize)
    }

    private var quotedText: some View
    {
        Button(action: navigate)
        {
            Text(verbatim: quotation).font(contentFont).multilineTextAlignment(.leading).lineLimit(8)
                .frame(maxWidth: .infinity, alignment: .leading).padding(8)
                .background(.quaternary.opacity(0.35), in: RoundedRectangle(cornerRadius: 4))
        }
        .buttonStyle(.plain).help("Jump to the highlighted passage")
        .accessibilityLabel("Highlighted text: " + quotation)
    }

    private var comment: some View
    {
        VStack(alignment: .leading, spacing: 2)
        {
            Text("Comment").font(.caption).foregroundStyle(.secondary)
            NativeCommentEditor(
                text: Binding(get: {
                    annotation.comment
                }, set: {
                    var changed = annotation
                    changed.comment = $0
                    update(changed)
                }),
                identifier: "annotation-comment-\(annotation.id)",
                focusRequested: focusRequested,
                fontFamily: appearance.annotationFontFamily,
                fontSize: appearance.annotationSize
            )
            .frame(height: CGFloat(commentHeight))
            CommentResizeHandle(height: $commentHeight, identifier: "resize-comment-\(annotation.id)")
        }
    }

    private var footer: some View
    {
        HStack
        {
            Picker("Highlight color", selection: Binding(get: {
                annotation.color
            }, set: {
                var changed = annotation
                changed.color = $0
                update(changed)
            }))
            {
                ForEach(ReadingAnnotation.colors, id: \.self)
                {
                    Text($0.capitalized).tag($0)
                }
            }
            Spacer()
            Button(role: .destructive)
            {
                remove(annotation)
            } label: {
                Image(systemName: "trash")
            }
            .help("Delete annotation").accessibilityLabel("Delete annotation")
        }
    }
}
