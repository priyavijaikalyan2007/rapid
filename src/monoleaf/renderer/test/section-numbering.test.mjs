// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// Repository: rapid
// File GUID: 76e6bb58-34c0-480f-8b0d-0f77f323330d
// Created: 2026
// COMPONENT: Display-only heading numbers
// PURPOSE: Keep stable gutter numbering independent of source text, IDs and viewport mounting.
import test from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { JSDOM } from 'jsdom';
import { parseDocument } from '../src/parser.mjs';
import { readableNodes } from '../src/document-selection.mjs';
import * as gutter from '../src/source-lines.mjs';

const headings = source => parseDocument(source).blocks.filter(block => /<h[1-6]/.test(block.html));

test('a sole document title stays unnumbered and missing heading levels are compressed', () => {
    const blocks = headings('# Document\n\n## Intro\n\n### Detail\n\n##### Deep\n\n## Next');
    assert.deepEqual(blocks.map(block => block.sectionNumber), ['', '1', '1.1', '1.1.1', '2']);
    assert.deepEqual(blocks.map(block => block.id), ['document', 'intro', 'detail', 'deep', 'next']);
    assert.equal(blocks[1].text, 'Intro');
    assert.match(blocks[1].html, /<h2 id="intro">Intro<\/h2>/);
});

test('authored prefixes are not duplicated and continue the author sequence', () => {
    const blocks = headings('# Document\n\n## 3. Setup\n\n### Details\n\n## After\n\n### 4.7 Advanced\n\n### Next');
    assert.deepEqual(blocks.map(block => block.sectionNumber), ['', '', '3.1', '4', '', '4.8']);
});

test('multiple H1 chapters and documents without H1 start their own sequence', () => {
    assert.deepEqual(headings('# First\n\n## Child\n\n# Second').map(block => block.sectionNumber), ['1', '1.1', '2']);
    assert.deepEqual(headings('### First\n\n##### Child\n\n### Second').map(block => block.sectionNumber), ['1', '1.1', '2']);
});

test('generated headings and literal code do not advance the source sequence', () => {
    const blocks = headings('# Document\n\n## First\n\n<!-- monoleaf:inline:notes:start -->\n\n' +
        '## Monoleaf reading notes\n\n> ### Notes\n> \n> Note.\n\n<!-- monoleaf:inline:notes:end -->\n\n' +
        '```md\n## Literal\n```\n\n## Second');
    assert.deepEqual(blocks.filter(block => !block.generated).map(block => block.sectionNumber), ['', '1', '2']);
});

test('section and source labels share a non-selectable gutter and preserve copy text', () => {
    const window = new JSDOM('<section><h2>Intro</h2></section>').window;
    const root = window.document.querySelector('section');
    const block = {line:9, endLine:10, sectionNumber:'1.2'};
    gutter.decorateSourceLine(window.document, root, block, 80);
    gutter.decorateSectionNumber(window.document, root, block);
    assert.equal(root.querySelectorAll('.monoleaf-line-number').length, 1);
    assert.match(root.querySelector('.monoleaf-line-number').textContent, /10/);
    assert.equal(root.querySelector('.monoleaf-section-number').textContent, '§ 1.2');
    assert.equal(readableNodes(window, root).map(node => node.textContent).join(''), 'Intro');
    window.close();
});

test('the screen layout isolates selection paint between blocks and pages', () =>
{
    const css = readFileSync(new URL('../reader.css', import.meta.url), 'utf8');
    const { window } = new JSDOM(`<style>${css}</style><main id="monoleaf-document">
        <div class="monoleaf-spacer"></div><div class="monoleaf-page">
        <div class="monoleaf-page-label">Page 1</div><section class="monoleaf-block"><p>Text</p></section>
        </div></main>`);
    const style = selector => window.getComputedStyle(window.document.querySelector(selector));
    for (const container of ['#monoleaf-document', '.monoleaf-page'])
    {
        assert.equal(style(container).display, 'flex');
        assert.equal(style(container).flexDirection, 'column');
    }
    for (const item of ['.monoleaf-block', '.monoleaf-spacer', '.monoleaf-page'])
    {
        assert.equal(style(item).flexShrink, '0');
    }
    assert.equal(style('.monoleaf-page-label').userSelect, 'none');
    window.close();
});

test('only section labels start at the leading edge of the shared line gutter', () =>
{
    const css = readFileSync(new URL('../reader.css', import.meta.url), 'utf8');
    const { window } = new JSDOM(`<style>${css}</style><section><h2>Intro</h2></section>`);
    const root = window.document.querySelector('section');
    const block = { line: 0, sectionNumber: '1.1' };
    gutter.decorateSourceLine(window.document, root, block, 100);
    gutter.decorateSectionNumber(window.document, root, block);
    const style = selector => window.getComputedStyle(root.querySelector(selector));
    assert.equal(style('.monoleaf-line-number').alignItems, 'flex-end');
    assert.equal(style('.monoleaf-section-number').alignSelf, 'flex-start');
    window.close();
});

test('a distant heading gets its document number without mounting earlier headings', () => {
    const blocks = headings('# Document\n\n' + Array.from({length:5000}, (_, index) => `## Heading ${index + 1}`).join('\n\n'));
    assert.equal(blocks.at(-1).sectionNumber, '5000');
    const window = new JSDOM('<section></section>').window;
    gutter.decorateSectionNumber(window.document, window.document.querySelector('section'), blocks.at(-1));
    assert.equal(window.document.querySelector('.monoleaf-section-number').textContent, '§ 5000');
    window.close();
});


test('a shallower unseen level continues the root count and large authored numbers stay finite', () => {
    assert.deepEqual(headings('### First\n\n## Second\n\n### Child').map(block => block.sectionNumber), ['1', '2', '2.1']);
    const blocks = headings('# Document\n\n## 999999999999999999999999999. Authored\n\n## After');
    assert.equal(blocks[1].sectionNumber, '');
    assert.equal(blocks[2].sectionNumber, '2');
});


test('Contents receives the document gutter numbers without modifying labels, IDs or object rows', () =>
{
    const parsed = parseDocument('# Document\n\n## Intro\n\n### Detail\n\n| A | B |\n|---|---|\n| 1 | 2 |\n\n## 3. Authored\n\n### More\n\n## Next');
    const entries = parsed.outline.filter(entry => entry.kind === 'heading');
    assert.deepEqual(entries.map(entry => entry.sectionNumber), ['', '1', '1.1', '', '3.1', '4']);
    for (const entry of entries)
    {
        assert.equal(entry.sectionNumber, parsed.blocks.find(block => block.id === entry.id).sectionNumber);
    }
    assert.equal(entries[1].title, 'Intro'); assert.equal(entries[1].id, 'intro');
    assert.equal(entries[2].parent, 'intro');
    assert.equal(parsed.outline.find(entry => entry.kind === 'table').sectionNumber, undefined);
});
