// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// Repository: rapid
// File GUID: 0d0750cd-546c-4280-b989-9c6099db7a37
// Created: 2026
// COMPONENT: Display-only section hierarchy
// PURPOSE: Number original headings once without modifying their source, text or anchor IDs.
import { sectionOutline } from './section-display.mjs';

/** Only the display metadata changes. Source paths and original outline entries stay intact. */
export function numberSections(index, options)
{
    const outline = sectionOutline(index.outline, options);
    const byBlock = new Map();
    for (const entry of outline)
    {
        if (entry.kind === 'heading') { byBlock.set(entry.blockID, entry.sectionNumber); }
    }
    for (const block of index.blocks)
    {
        block.sectionNumber = byBlock.get(block.blockID) || '';
    }
    return outline;
}
