// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: 5bbb99d7-9d0f-4480-a0b9-2b89be99c2b1
// COMPONENT: Annotation metadata presentation
// PURPOSE: Share labeled attribution values without embedding display or Markdown syntax in stored data.
struct AnnotationMetadataField: Identifiable, Sendable
{
    let label: String
    let value: String
    var id: String
    {
        label
    }
}
