// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: d41085dc-221f-4aef-b840-e09cb8537235
// COMPONENT: Source line gutter
// PURPOSE: Label rendered block starts without adding selectable document text.

import { readableNodes } from './document-selection.mjs';

/** Source maps are zero-based. Labels use the full document's digit width, with a two-digit minimum. */
export function sourceLineLabel(line, total)
{
    return String(line + 1).padStart(Math.max(2, String(total).length), '0');
}

/** A rendered paragraph or artifact can cover several source lines. Its tooltip states the full range. */
export function decorateSourceLine(document, element, block, total)
{
    if (!Number.isInteger(block.line)) { return; }
    const label = document.createElement('span');
    label.className = 'monoleaf-source-number';
    label.textContent = sourceLineLabel(block.line, total);
    label.title = `Source lines ${block.line + 1}–${Math.max(block.line + 1, block.endLine || block.line + 1)}`;
    numberGutter(document, element).append(label);
}

/** A section label is a view decoration, excluded from document selection like source lines. */
export function decorateSectionNumber(document, element, block)
{
    if (!block.sectionNumber || block.sectionNumber.length > 256) { return; }
    const label = document.createElement('span');
    label.className = 'monoleaf-section-number';
    label.textContent = block.displayLabel ?? `§ ${block.sectionNumber}`;
    label.title = `Section ${block.sectionNumber}`;
    numberGutter(document, element).append(label);
}

function numberGutter(document, element)
{
    let gutter = element.querySelector(':scope > .monoleaf-line-number');
    if (gutter) { return gutter; }
    gutter = document.createElement('span');
    gutter.className = 'monoleaf-line-number';
    gutter.setAttribute('aria-hidden', 'true');
    gutter.setAttribute('contenteditable', 'false');
    element.prepend(gutter);
    return gutter;
}

/** Keep every original UTF-16 unit in place for stored anchors, including inside emphasis and links. */
function conceal(document, heading, prefix)
{
    const nodes = readableNodes(document.defaultView, heading);
    if (!nodes.map(node => node.data).join('').startsWith(prefix)) { return; }
    let remaining = prefix.length;
    for (const node of nodes)
    {
        if (!remaining) { break; }
        if (node.length > remaining) { node.splitText(remaining); }
        remaining -= node.length;
        const span = document.createElement('span');
        span.className = 'monoleaf-authored-number';
        span.hidden = true;
        node.replaceWith(span);
        span.append(node);
    }
}

export function decorateHeadings(document, element, entries, automatic, inline)
{
    for (const heading of element.querySelectorAll('h1,h2,h3,h4,h5,h6'))
    {
        const entry = entries.get(heading.id);
        if (!entry) { continue; }
        if (entry.prefix) { conceal(document, heading, entry.prefix); }
        if (!automatic || !entry.sectionNumber) { continue; }
        if (!inline && heading.parentElement === element)
        {
            decorateSectionNumber(document, element, entry);
            continue;
        }
        const label = document.createElement('span');
        label.className = 'monoleaf-inline-number';
        label.textContent = entry.sectionNumber + ' ';
        heading.prepend(label);
    }
}
