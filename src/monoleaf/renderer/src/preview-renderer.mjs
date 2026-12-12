// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: cd81969d-17e0-4ab7-9594-85e57c0789eb
// COMPONENT: Local Markdown previews
// PURPOSE: Render bounded local content and preserve preferred preview dimensions.
import { parseDocument } from './parser.mjs';

/** A throwaway parse must never replace the worker's reader index. Resources remain inert on hover. */
export function renderPreview(source)
{
    let text = String(source || '').slice(0, 16384).replace(/^\uFEFF/, '').replace(/\r\n?/g, '\n');
    if (text.startsWith('---\n') && !/\n---(?:\n|$)/.test(text.slice(4))) { return ''; }
    const blocks = parseDocument(text, { preview: true }).blocks;
    let html = '';
    for (const block of blocks.slice(0, 120))
    {
        if (html.length + block.html.length > 262144) { break; }
        html += block.html;
    }
    return html;
}
