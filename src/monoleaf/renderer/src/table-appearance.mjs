// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: 12f57eb8-0674-4dff-a811-110b6bcb7861
// COMPONENT: Table and character-spacing renderer boundary
// PURPOSE: Apply bounded native appearance values without interpolating arbitrary CSS.
function bound(value, minimum, maximum, fallback)
{
    return typeof value === 'number' && Number.isFinite(value) ? Math.min(maximum, Math.max(minimum, value)) : fallback;
}

export function applyTableAppearance(document, value = {})
{
    value = value || {};
    document.documentElement.style.setProperty('--table-border-width', `${bound(value.borderWidth, 0, 6, 1)}px`);
    for (const [key, name, fallback] of [['innerBorders', 'inner', true], ['outerBorders', 'outer', true],
        ['headerRow', 'header', true], ['footerRow', 'footer', false], ['firstColumn', 'first-column', false], ['lastColumn', 'last-column', false]])
    {
        const enabled = typeof value[key] === 'boolean' ? value[key] : fallback;
        document.body.classList.toggle(`monoleaf-table-${name}`, enabled);
    }
}

export function applyCharacterSpacing(document, value)
{
    document.documentElement.style.setProperty('--reader-letter-spacing', `${bound(value, -0.05, 0.25, 0)}em`);
}
