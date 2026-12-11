// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: 2951df06-70fa-425b-a69a-655d3f40dff2
// COMPONENT: Saved reader destinations
// PURPOSE: Resolve previous generated object identifiers without overriding authored targets.

export function compatibleDestination(id, metadata, outline)
{
    const exists = target => metadata.some(block => block.id === target || block.blockID === target) ||
        outline.some(item => item.id === target);
    if (exists(id) || !id.startsWith('monomark-')) { return id; }
    const canonical = 'monoleaf-' + id.slice('monomark-'.length);
    return exists(canonical) ? canonical : id;
}
