// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: d41085dc-221f-4aef-b840-e09cb8537235
// COMPONENT: Source line gutter
// PURPOSE: Label rendered block starts without adding selectable document text.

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
    if (!block.sectionNumber || !/^\d+(?:\.\d+)*$/.test(block.sectionNumber)) { return; }
    const label = document.createElement('span');
    label.className = 'monoleaf-section-number';
    label.textContent = `§ ${block.sectionNumber}`;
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
