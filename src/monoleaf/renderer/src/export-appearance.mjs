// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// Repository: rapid
// File GUID: 99e740c5-538e-4f9b-b0f2-09011b0fe2a2
// Created: 2026
// COMPONENT: Exported reading-data borders
// PURPOSE: Apply bounded display preferences without adding executable styles to Markdown.

/** Fractional borders remain supported, including zero. Invalid input inherits the default. */
export function applyExportAppearance(document, value)
{
    const width = typeof value === 'number' && Number.isFinite(value) ? Math.min(6, Math.max(0, value)) : 1;
    document.documentElement.style.setProperty('--export-border-width', `${width}px`);
}
