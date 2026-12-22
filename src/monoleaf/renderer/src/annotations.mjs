// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: 1f7e9c31-0cf8-4b88-9f3e-af2ca9d18336
// COMPONENT: Reading annotation anchors
// PURPOSE: Capture quoted text and decorate only unambiguous visible matches.
// FLOW: DOM selection -> quote anchors -> native persistence -> viewport decorations.

import { boundedLabel } from './navigation-label.mjs';
import { readableNodes as textNodes } from './document-selection.mjs';
const colors = new Set(['yellow', 'green', 'blue', 'pink', 'purple']);
const blocksSelector = '.monoleaf-block:not([data-generated="true"])';

function sourceLocation(element)
{
    const line = Number(element.dataset.sourceLine);
    const endLine = Number(element.dataset.sourceEndLine);
    if (!Number.isInteger(line) || line < 1 || !Number.isInteger(endLine) || endLine < line) { return undefined; }
    return { line, endLine, section: boundedLabel(element.dataset.section || '') };
}

/** A selection may span mounted blocks. Equations and diagram internals are separate artifacts. */
export function captureSelection(window, root)
{
    const selection = window.getSelection();
    if (!selection.rangeCount || selection.isCollapsed) { return []; }
    const range = selection.getRangeAt(0);
    if (!root.contains(range.startContainer) || !root.contains(range.endContainer)) { return []; }
    const anchors = [];
    for (const block of root.querySelectorAll(blocksSelector))
    {
        const nodes = textNodes(window, block);
        const text = nodes.map(node => node.textContent).join('');
        let cursor = 0;
        let start;
        let end;
        for (const node of nodes)
        {
            if (!node.parentElement.closest('.monoleaf-authored-number') && range.intersectsNode(node))
            {
                start ??= cursor + (node === range.startContainer ? range.startOffset : 0);
                end = cursor + (node === range.endContainer ? range.endOffset : node.length);
            }
            cursor += node.length;
        }
        if (start === undefined || end <= start || !text.slice(start, end).trim()) { continue; }
        anchors.push({ blockID: block.dataset.anchor || block.id, quote: text.slice(start, end), start,
            ...(sourceLocation(block) ? { location: sourceLocation(block) } : {}),
            prefix: Array.from(text.slice(0, start)).slice(-32).join(''),
            suffix: Array.from(text.slice(end)).slice(0, 32).join('') });
    }
    if (anchors.length > 128 || anchors.some(anchor => anchor.quote.length > 16000)) { return []; }
    return anchors;
}

/** Resolve saved quotations in detached export blocks. Missing locations remain absent rather than guessed. */
export function resolveAnnotationLocations(window, root, annotations)
{
    const blocks = [...root.querySelectorAll(blocksSelector)].map(element =>
        ({ element, text: textNodes(window, element).map(node => node.textContent).join('') }));
    const known = new Set(blocks.flatMap(block => [block.element.id, block.element.dataset.anchor]));
    return annotations.map(annotation => ({ ...annotation, anchors: annotation.anchors
        .filter(anchor => anchor.quote.trim()).map(anchor =>
        {
            const match = locate(blocks, anchor, known) || locate(blocks, { ...anchor,
                quote: anchor.quote.replace(/^\n+|\n+$/g, ''), prefix: anchor.prefix.replace(/\n+$/g, ''),
                suffix: anchor.suffix.replace(/^\n+/g, '') }, known);
            return { ...anchor, location: match ? sourceLocation(match.element) : undefined };
        }) }));
}

function locate(blocks, anchor, knownBlockIDs)
{
    if (anchor.resolvedBlockID === null) { return null; }
    const blockID = anchor.resolvedBlockID || anchor.blockID;
    const matches = [];
    const preferred = blocks.filter(block => block.element.id === blockID ||
        block.element.dataset.anchor === blockID);
    if (!preferred.length && knownBlockIDs?.has(blockID)) { return null; }
    for (const block of preferred.length ? preferred : blocks)
    {
        if (Number.isSafeInteger(anchor.resolvedStart))
        {
            // A recovered list offset belongs only to this worker revision. Recheck the exact rendered quotation.
            const start = anchor.resolvedStart;
            if (block.element.id === anchor.resolvedBlockID && block.text.startsWith(anchor.quote, start))
            {
                matches.push({ ...block, start, end: start + anchor.quote.length });
            }
            continue;
        }
        for (let start = block.text.indexOf(anchor.quote); start >= 0; start = block.text.indexOf(anchor.quote, start + 1))
        {
            if (!block.text.slice(0, start).endsWith(anchor.prefix) ||
                !block.text.slice(start + anchor.quote.length).startsWith(anchor.suffix)) { continue; }
            matches.push({ ...block, start, end: start + anchor.quote.length });
        }
    }
    return matches.length === 1 ? matches[0] : null;
}

function decorate(window, match, annotation)
{
    let cursor = 0;
    for (const node of textNodes(window, match.element))
    {
        const length = node.length;
        const start = Math.max(0, match.start - cursor);
        const end = Math.min(length, match.end - cursor);
        if (end > start && !node.parentElement.closest('mark[data-annotation]'))
        {
            const range = window.document.createRange();
            range.setStart(node, start);
            range.setEnd(node, end);
            const mark = window.document.createElement('mark');
            mark.dataset.annotation = annotation.id;
            mark.tabIndex = 0;
            mark.dataset.color = colors.has(annotation.color) ? annotation.color : 'yellow';
            mark.title = annotation.comment || 'Highlight';
            range.surroundContents(mark);
        }
        cursor += length;
    }
}

/** Missing or ambiguous quotes remain available in the native sidebar without guessing an attachment. */
export function renderAnnotations(window, root, annotations, knownBlockIDs)
{
    for (const mark of root.querySelectorAll('mark[data-annotation]'))
    {
        const parent = mark.parentNode;
        mark.replaceWith(...mark.childNodes);
        parent.normalize();
    }
    const blocks = [...root.querySelectorAll(blocksSelector)].map(element =>
        ({ element, text: textNodes(window, element).map(node => node.textContent).join('') }));
    const mounted = new Set(blocks.map(block => block.element.id));
    const result = { attached: [], unresolved: [] };
    for (const annotation of annotations)
    {
        // Earlier versions saved trailing layout newlines and empty table anchors. Retain their visible quotation.
        const anchors = annotation.anchors.filter(anchor => anchor.quote.trim());
        if (anchors.some(anchor => anchor.resolution === 'pending')) { continue; }
        // The worker checks the whole file. Only a known, uniquely resolved block can be safely skipped here.
        const visible = anchors.filter(({ resolvedBlockID: id }) => !id || mounted.has(id) || !knownBlockIDs?.has(id));
        const matches = visible.map(anchor => locate(blocks, anchor, knownBlockIDs) || locate(blocks, { ...anchor,
            quote: anchor.quote.replace(/^\n+|\n+$/g, ''), prefix: anchor.prefix.replace(/\n+$/g, ''),
            suffix: anchor.suffix.replace(/^\n+/g, '') }, knownBlockIDs));
        if (!anchors.length || matches.some(match => !match)) { result.unresolved.push(annotation.id); continue; }
        matches.forEach(match => decorate(window, match, annotation));
        result.attached.push(annotation.id);
    }
    return result;
}

/** Use the first marked line rather than the beginning of a potentially long paragraph. */
export function scrollToAnnotation(window, root, id)
{
    const mark = [...root.querySelectorAll('mark[data-annotation]')].find(node => node.dataset.annotation === id);
    if (!mark) { return false; }
    const target = mark.closest('.monoleaf-authored-number') ? mark.closest('h1,h2,h3,h4,h5,h6') : mark;
    const rect = (target || mark).getBoundingClientRect();
    window.scrollTo(0, Math.max(0, rect.top + window.scrollY + rect.height / 2 - window.innerHeight / 2));
    return true;
}
