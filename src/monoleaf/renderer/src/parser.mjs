// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// Repository: rapid
// File GUID: 0431d396-c844-46e9-a366-2fbd6845182d
// Created: 2026
// COMPONENT: Monoleaf renderer
// PURPOSE: Parse Markdown once and derive source-aligned rendering and navigation indexes.
// RELATES: specs/monoleaf.implementation.md
// FLOW: Source -> indexed blocks -> visible content.

import MarkdownIt from 'markdown-it';
import footnote from 'markdown-it-footnote';
import { full as emoji } from 'markdown-it-emoji';
import { numberSections } from './section-numbering.mjs';
import { recordGeneratedMarker, generatedLine } from './generated-content.mjs';
import { fileResolver, headingTargets, implicitTokens } from './implicit-links.mjs';
import { boundedLabel } from './navigation-label.mjs';
import { blockSelectionText, inlineText } from './selection-text.mjs';
import { tableGroups, tableCopyRows, tableColumns } from './table-groups.mjs';

const escape = new MarkdownIt().utils.escapeHtml;

/** Math is recognized by the Markdown parser, so literal code never enters the math renderer. */
function mathPlugin(md)
{
    md.inline.ruler.after('escape', 'math_inline', (state, silent) =>
    {
        const start = state.pos;
        if (state.src[start] !== '$' || state.src[start + 1] === '$') { return false; }
        const end = state.src.indexOf('$', start + 1);
        if (end < 0 || state.src.slice(start + 1, end).includes('\n')) { return false; }
        if (!silent)
        {
            const token = state.push('math_inline', 'span', 0);
            token.content = state.src.slice(start + 1, end);
        }
        state.pos = end + 1;
        return true;
    });
    md.block.ruler.before('fence', 'math_block', (state, startLine, endLine, silent) =>
    {
        const start = state.bMarks[startLine] + state.tShift[startLine];
        if (state.src.slice(start, start + 2) !== '$$') { return false; }
        if (silent) { return true; }
        const first = state.src.slice(start + 2, state.eMarks[startLine]);
        let line = startLine;
        let content = first;
        if (first.endsWith('$$')) { content = first.slice(0, -2); }
        else
        {
            while (++line < endLine)
            {
                const value = state.src.slice(state.bMarks[line], state.eMarks[line]);
                if (value.trim() === '$$') { break; }
                content += '\n' + value;
            }
        }
        const token = state.push('math_block', 'div', 0);
        token.content = content;
        token.map = [startLine, Math.min(line + 1, endLine)];
        state.line = token.map[1];
        return true;
    });
    for (const name of ['math_inline', 'math_block'])
    {
        md.renderer.rules[name] = (tokens, index) =>
            `<${name === 'math_block' ? 'div' : 'span'} data-math="${escape(encodeURIComponent(tokens[index].content))}" data-display="${name === 'math_block'}"></${name === 'math_block' ? 'div' : 'span'}>`;
    }
}

/** Standalone callers receive the same default numbering as the interactive worker. */
export function parseDocument(source, referenceOptions = {})
{
    const index = indexDocument(source, referenceOptions);
    return { ...index, outline: numberSections(index) };
}

/** Keep the original titles so the worker can switch formats without parsing the document again. */
export function indexDocument(source, referenceOptions = {})
{
    const generated = { active: null, ranges: [] };
    const started = performance.now();
    const md = new MarkdownIt({ html: false, linkify: true, maxNesting: 64 }).use(footnote).use(mathPlugin);
    // The emoji plugin still uses the helper removed in Markdown-it 15. Keep the adapter local to this parser.
    md.utils.assign = Object.assign;
    md.utils.has = (object, key) => Object.hasOwn(object, key);
    md.use(emoji);
    // Tight lists omit paragraph tags. Isolate authored spaces from the layout newline before a nested list.
    for (const name of ['paragraph_open', 'paragraph_close'])
    {
        md.renderer.rules[name] = (tokens, index, options, environment, renderer) =>
        {
            if (!tokens[index].hidden) { return renderer.renderToken(tokens, index, options); }
            return name === 'paragraph_open' ? '<span>' : '</span>';
        };
    }
    md.renderer.rules.softbreak = () => '<span class="monoleaf-softbreak">\n</span>';
    md.inline.ruler.before('html_inline', 'document_comment_inline', state =>
    {
        if (state.src.slice(state.pos, state.pos + 4) !== '<!--') { return false; }
        const end = state.src.indexOf('-->', state.pos + 4);
        if (end < 0 && !referenceOptions.preview) { return false; }
        state.pos = end < 0 ? state.src.length : end + 3;
        return true;
    });
    md.block.ruler.before('paragraph', 'document_comment', (state, startLine, endLine, silent) =>
    {
        const start = state.bMarks[startLine] + state.tShift[startLine];
        if (state.src.slice(start, start + 4) !== '<!--') { return false; }
        let line = startLine;
        while (line < endLine && !state.src.slice(state.bMarks[line], state.eMarks[line]).includes('-->')) { line++; }
        if (line >= endLine && !referenceOptions.preview) { return false; }
        if (silent) { return true; }
        const physicalStart = state.src.lastIndexOf('\n', start - 1) + 1;
        recordGeneratedMarker(state.src.slice(physicalStart, state.eMarks[startLine]), startLine, generated);
        state.line = line + 1;
        return true;
    }, { alt: ['paragraph'] });
    const fence = md.renderer.rules.fence.bind(md.renderer.rules);
    md.renderer.rules.fence = (tokens, index, ...rest) =>
    {
        const token = tokens[index];
        if (token.info.trim() === 'mermaid' && !referenceOptions.preview)
        {
            return `<div class="monoleaf-diagram" data-mermaid="${escape(encodeURIComponent(token.content))}"></div>`;
        }
        return fence(tokens, index, ...rest);
    };
    md.renderer.rules.image = (tokens, index) =>
    {
        const token = tokens[index];
        if (referenceOptions.preview) { return `<span class="monoleaf-preview-image">[Image: ${escape(token.content)}]</span>`; }
        const id = token.attrGet('id');
        return `<img${id ? ` id="${escape(id)}"` : ''} loading="lazy" data-src="${escape(token.attrGet('src') || '')}" alt="${escape(token.content)}">`;
    };
    const text = source.replace(/^\uFEFF/, '').replace(/\r\n?/g, '\n').replace(/\0/g, '\uFFFD')
        .replace(/^---\n[\s\S]*?\n---(?:\n|$)/, match => match.replace(/[^\n]/g, ''));
    const environment = {};
    // Keep block structure and global references, but release each block's expensive inline token graph after rendering.
    const tokens = [];
    const footnoteTail = md.core.ruler.getRules('').find(rule => rule.name === 'footnote_tail');
    md.core.ruler.disable('footnote_tail');
    md.block.parse(text, md, environment, tokens);
    const context = { outline: [], links: [], used: new Map(), headings: [], counts: {}, blocks: [], tables: new Map(),
        generatedRanges: generated.ranges, sourceBlocks: 0, generatedBlocks: 0 };
    context.references = { ...referenceOptions,
        file: fileResolver(referenceOptions.linkPaths, referenceOptions.documentPath),
        sections: headingTargets(tokens, context, referenceOptions, uniqueID) };
    for (let start = 0; start < tokens.length;)
    {
        let end = start + 1;
        if (tokens[start].nesting === 1)
        {
            let depth = 1;
            while (end < tokens.length && depth > 0) { depth += tokens[end++].nesting; }
        }
        if (tokens[start].type !== 'footnote_reference_open')
        {
            addBlock(tokens.slice(start, end), md, environment, context);
        }
        start = end;
    }
    if (footnoteTail && environment.footnotes?.list?.length)
    {
        const state = new md.core.State(text, md, environment);
        state.tokens = tokens;
        footnoteTail(state);
        const tail = state.tokens.findIndex(token => token.type === 'footnote_block_open');
        if (tail >= 0) { addBlock(state.tokens.slice(tail), md, environment, context); }
    }
    return { ...context, headings: undefined, used: undefined, counts: undefined,
        generatedRanges: undefined, sourceBlocks: undefined, generatedBlocks: undefined,
        references: undefined,
        duration: performance.now() - started, sourceBytes: new TextEncoder().encode(source).length,
        sourceLines: text.split('\n').length };
}

function uniqueID(title, context)
{
    const base = boundedLabel(title, 480).toLowerCase().trim().replace(/[^\p{L}\p{N}\s_-]/gu, '').replace(/\s+/g, '-') || 'section';
    const count = context.used.get(base) || 0;
    context.used.set(base, count + 1);
    return count ? `${base}-${count}` : base;
}

function addObject(kind, title, token, context, blockID)
{
    const count = (context.counts[kind] || 0) + 1;
    context.counts[kind] = count;
    const id = `monoleaf-${kind}-${count}`;
    token.attrSet('id', id);
    const parent = context.headings.at(-1);
    context.outline.push({ id, title: title || `${kind[0].toUpperCase() + kind.slice(1)} ${count}`,
        kind, parent: parent?.id || null, level: (parent?.level || 0) + 1, blockID });
    return id;
}

function indexInline(token, context, blockID)
{
    const children = token.children || [];
    for (let index = 0; index < children.length; index++)
    {
        const child = children[index];
        if (child.type === 'image')
        {
            const id = addObject('figure', child.content, child, context, blockID);
            context.links.push({ href: child.attrGet('src'), title: child.content || 'Image', kind: 'image', blockID, id });
        }
        if (child.type === 'link_open')
        {
            const title = linkTitle(children, index) || child.attrGet('href');
            context.links.push({ href: child.attrGet('href'), title, kind: 'link', blockID,
                newTab: child.attrGet('data-new-tab') === 'true' });
        }
    }
}

function linkTitle(children, start)
{
    let title = '';
    for (let index = start + 1; index < children.length && title.length < 1024; index++)
    {
        const child = children[index];
        if (child.type === 'link_close') { break; }
        if (['text', 'code_inline', 'emoji', 'image'].includes(child.type))
        {
            title += child.content.slice(0, 1024 - title.length);
        }
    }
    return boundedLabel(title);
}

function addBlock(tokens, md, environment, context)
{
    const line = tokens.find(token => token.map)?.map?.[0] || 0;
    const generated = generatedLine(line, context.generatedRanges);
    const blockID = generated ? `monoleaf-generated-${context.generatedBlocks++}` : `block-${context.sourceBlocks++}`;
    const groups = tableGroups(tokens);
    if (!groups || groups.unsupported)
    {
        renderBlock(tokens, md, environment, context, { blockID, generated, unsupported: groups?.unsupported });
        return;
    }
    const tableKey = `monoleaf-table-${(context.counts.table || 0) + 1}`;
    context.tables.set(tableKey, []);
    groups.groups.forEach((group, part) => renderBlock(group.tokens, md, environment, context,
        { blockID: part ? `${blockID}-part-${part}` : blockID, generated,
            table: { key: tableKey, part, rowStart: group.rowStart, totalRows: groups.rows, rows: group.rows,
                widths: groups.widths } }));
}

function parseInlines(tokens, md, environment, context, generated)
{
    for (const token of tokens)
    {
        if (token.type === 'inline')
        {
            const children = md.parseInline(token.content, environment)[0].children;
            token.children = generated ? children : implicitTokens(children, context.references);
        }
    }
}

function indexHeading(tokens, index, context, blockID)
{
    const token = tokens[index];
    const title = boundedLabel(tokens[index + 1]?.content || 'Heading');
    const id = token.attrGet('id') || uniqueID(title, context);
    const level = Number(token.tag.slice(1));
    while (context.headings.at(-1)?.level >= level) { context.headings.pop(); }
    const parent = context.headings.at(-1)?.id || null;
    const plainTitle = boundedLabel(inlineText(tokens[index + 1]));
    context.outline.push({ id, title, level, ...(plainTitle !== title ? { plainTitle } : {}), kind: 'heading', parent, blockID });
    context.headings.push({ id, level, title });
    token.attrSet('id', id);
    return id;
}

function indexTable(token, context, blockID, table)
{
    const id = table?.part ? `${table.key}-part-${table.part}` : addObject('table', '', token, context, blockID);
    token.attrSet('id', id);
    if (table)
    {
        token.attrSet('data-table-key', table.key);
        token.attrSet('data-table-start', String(table.part === 0));
        token.attrSet('data-table-end', String(table.rowStart + table.rows === table.totalRows));
        token.attrSet('style', 'table-layout:fixed;width:100%');
        token.attrSet('aria-label', `Table, rows ${table.rowStart + 1}–${table.rowStart + table.rows} of ${table.totalRows}`);
    }
    return id;
}

function indexTokens(tokens, context, blockID, table, generated)
{
    let id = blockID;
    for (let index = 0; index < tokens.length; index++)
    {
        const token = tokens[index];
        if (token.type === 'heading_open' && !generated)
        {
            id = indexHeading(tokens, index, context, blockID);
        }
        if (token.type === 'table_open') { id = indexTable(token, context, blockID, table); }
        if (token.type === 'math_block') { id = addObject('equation', '', token, context, blockID); }
        if (token.type === 'fence' && token.info.trim() === 'mermaid')
        {
            id = addObject('diagram', '', token, context, blockID);
        }
        if (token.type === 'inline' && !token.meta?.repeatedTableHeader) { indexInline(token, context, blockID); }
    }
    return id;
}

/** Only app-owned complete entries receive exported-box styling. Ordinary quotations keep their appearance. */
function decorateExportBox(tokens, generated)
{
    if (!generated || tokens[0]?.type !== 'blockquote_open') { return; }
    const title = tokens.find(token => token.type === 'inline')?.content || '';
    const kind = ['Notes', 'Monoleaf reading notes'].includes(title) ? 'notes' :
        /^(?:\*\*Monoleaf annotation|Annotation) \d+ \([a-z]+\)(?:\*\*)?$/.test(title) ? 'annotation' : null;
    if (kind) { tokens[0].attrJoin('class', `monoleaf-export-${kind}`); }
}

function renderBlock(tokens, md, environment, context, { blockID, generated, table, unsupported })
{
    if (!unsupported) { parseInlines(tokens, md, environment, context, generated); }
    const id = indexTokens(tokens, context, blockID, table, generated);
    decorateExportBox(tokens, generated);
    const { text, copyBreaks, artifactText } = blockSelectionText(tokens);
    let html = unsupported ? '<p>This table exceeds the supported limit of 1,024 columns.</p>' :
        md.renderer.render(tokens, md.options, environment);
    const line = tokens.find(token => token.map)?.map?.[0] || 0;
    let tableHeaderLength = 0;
    if (table)
    {
        html = html.replace(/(<table[^>]*>)/, '$1' + tableColumns(table.widths));
        const rows = tableCopyRows(tokens);
        context.tables.get(table.key).push(...rows.slice(table.part ? 1 : 0));
        tableHeaderLength = blockSelectionText(tokens.slice(0, tokens.findIndex(token => token.type === 'tbody_open'))).text.length;
    }
    for (const token of tokens) { if (token.type === 'inline') { token.children = null; } }
    context.blocks.push({ id, blockID, html, text, textLength: text.length, copyBreaks, artifactText, line,
        generated: generated || !!unsupported,
        ...(table ? { tableKey: table.key, tableContinuation: table.part > 0, tableHeaderLength,
            displayLine: table.part ? line + 2 + table.rowStart : line } : {}),
        section: boundedLabel(context.headings.map(heading => heading.title).join(' › ')),
        endLine: tokens.reduce((end, token) => Math.max(end, token.map?.[1] || 0), 0),
        estimate: Math.min(12000, Math.max(48, Math.ceil(text.length / 90) * 26 + (html.includes('<table') ? 100 : 0))) });
}

/** Preview text has a fixed output bound and omits front matter and code fences. */
export function excerpt(source)
{
    return source.slice(0, 16384).replace(/^---\r?\n[\s\S]*?\r?\n---(?:\r?\n|$)/, '')
        .replace(/```[\s\S]*?```|~~~[\s\S]*?~~~/g, '').replace(/!\[[^\]]*\]\([^)]*\)/g, '')
        .replace(/(^|\n)[#>* -]+/g, '$1').replace(/\s+/g, ' ').trim().slice(0, 600);
}

/** Search covers the full indexed document independently of mounted blocks. */
export function findBlocks(blocks, query)
{
    const needle = query.toLocaleLowerCase();
    if (!needle) { return []; }
    return blocks.flatMap((block, index) => block.text.toLocaleLowerCase().includes(needle) ? [index] : []);
}
