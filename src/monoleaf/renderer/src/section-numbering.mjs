// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// Repository: rapid
// File GUID: 0d0750cd-546c-4280-b989-9c6099db7a37
// Created: 2026
// COMPONENT: Display-only section hierarchy
// PURPOSE: Number original headings once without modifying their source, text or anchor IDs.
import { generatedLine } from './generated-content.mjs';
import { sectionNumber as authoredNumber } from './implicit-links.mjs';

/** A sole leading H1 is the document title. Skipped levels compress to the actual heading hierarchy. */
export function numberSections(tokens, ranges)
{
    const headings = tokens.flatMap((token, index) => token.type === 'heading_open' &&
        !generatedLine(token.map?.[0] || 0, ranges) ? [{ token, index }] : []);
    const title = headings[0]?.token.tag === 'h1' && headings.filter(item => item.token.tag === 'h1').length === 1 ?
        headings[0].token : null;
    const trail = [];
    for (const { token, index } of headings)
    {
        if (token === title) { continue; }
        const explicit = authoredNumber(tokens[index + 1]?.content || '');
        const numbers = nextNumber(trail, Number(token.tag.slice(1)), explicit);
        token.meta = { ...token.meta, sectionNumber: explicit ? '' : numbers.join('.') };
    }
}

function nextNumber(trail, level, explicit)
{
    let previous;
    while (trail.at(-1)?.level >= level) { previous = trail.pop(); }
    let numbers = [...(trail.at(-1)?.numbers || []), (previous?.numbers.at(-1) || 0) + 1];
    const authored = explicit?.split('.').map(Number);
    if (authored?.every(value => Number.isSafeInteger(value) && value >= 0)) { numbers = authored; }
    trail.push({ level, numbers });
    return numbers;
}
