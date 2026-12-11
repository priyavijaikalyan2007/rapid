// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: eb088714-9f80-4006-b18c-d57099a81c9f
// COMPONENT: Table region and tracking acceptance
// PURPOSE: Bound renderer controls and retain whole-table boundary semantics across virtual groups.
import test from 'node:test';
import assert from 'node:assert/strict';
import { JSDOM } from 'jsdom';
import { readFileSync } from 'node:fs';
import { parseDocument } from '../src/parser.mjs';
import { applyTableAppearance, applyCharacterSpacing } from '../src/table-appearance.mjs';
import { applyPalette } from '../src/palette.mjs';

test('region and border controls reset cleanly and reject nonnumeric style values', () => {
    const dom = new JSDOM(''); const doc = dom.window.document;
    applyTableAppearance(doc, { borderWidth: 2.5, innerBorders: false, outerBorders: true,
        footerRow: true, firstColumn: true, lastColumn: true });
    assert.equal(doc.documentElement.style.getPropertyValue('--table-border-width'), '2.5px');
    assert.equal(doc.body.classList.contains('monoleaf-table-inner'), false);
    assert.equal(doc.body.classList.contains('monoleaf-table-footer'), true);
    applyTableAppearance(doc, { borderWidth: '1px;display:none' });
    assert.equal(doc.documentElement.style.getPropertyValue('--table-border-width'), '1px');
    assert.equal(doc.body.classList.contains('monoleaf-table-inner'), true);
    assert.equal(doc.body.classList.contains('monoleaf-table-footer'), false);
    applyCharacterSpacing(doc, Infinity);
    assert.equal(doc.documentElement.style.getPropertyValue('--reader-letter-spacing'), '0em');
    applyCharacterSpacing(doc, 0.08);
    assert.equal(doc.documentElement.style.getPropertyValue('--reader-letter-spacing'), '0.08em');
    applyCharacterSpacing(doc, 99);
    assert.equal(doc.documentElement.style.getPropertyValue('--reader-letter-spacing'), '0.25em');
    dom.window.close();
});

test('new region palette roles accept only validated colors', () => {
    const dom = new JSDOM('');
    applyPalette(dom.window.document, { light: { tableHeaderText: '#112233', tableFooterText: '#223344',
        firstColumnBackground: '#eeeeee', lastColumnText: '#334455', tableBorder: '#555555' } }, false);
    assert.equal(dom.window.document.documentElement.style.getPropertyValue('--palette-tableHeaderText'), '#112233');
    assert.equal(dom.window.document.documentElement.style.getPropertyValue('--palette-tableFooterText'), '#223344');
    assert.equal(dom.window.document.documentElement.style.getPropertyValue('--palette-tableBorder'), '#555555');
    dom.window.close();
});

test('only global first and last groups receive whole-table boundary markers', () => {
    const source = '| Index | Value |\n|---|---|\n' +
        Array.from({ length: 150 }, (_, index) => `| ${index} | Value ${index} |`).join('\n');
    const groups = parseDocument(source).blocks.filter(block => block.tableKey);
    const dom = new JSDOM('');
    for (const [index, group] of groups.entries())
    {
        const element = dom.window.document.createElement('div'); element.innerHTML = group.html;
        assert.equal(element.querySelector('table').getAttribute('data-table-start'), String(index === 0));
        assert.equal(element.querySelector('table').getAttribute('data-table-end'), String(index === groups.length - 1));
    }
    dom.window.close();
});


test('header colors can be disabled independently and old preferences keep them enabled', () => {
    const colors = { '--palette-tableHeaderText': '#123456', '--palette-tableHeaderBackground': '#ddeeff',
        '--palette-tableText': '#111111', '--palette-tableBackground': '#fafafa' };
    const css = readFileSync(new URL('../reader.css', import.meta.url), 'utf8')
        .replace(/var\((--[\w-]+),\s*([^()]+)\)/g, (_, role, fallback) => colors[role] || fallback);
    const dom = new JSDOM(`<style>${css}</style><table><thead><tr><th>Column</th></tr></thead>
        <tbody><tr><td>Value</td></tr></tbody></table>`);
    const doc = dom.window.document;
    const header = doc.querySelector('th');
    applyTableAppearance(doc, {});
    assert.equal(doc.body.classList.contains('monoleaf-table-header'), true);
    assert.equal(dom.window.getComputedStyle(header).backgroundColor, 'rgb(221, 238, 255)');
    applyTableAppearance(doc, { headerRow: false, footerRow: true });
    assert.equal(dom.window.getComputedStyle(header).backgroundColor, 'rgb(250, 250, 250)');
    assert.equal(dom.window.getComputedStyle(header).color, 'rgb(17, 17, 17)');
    assert.equal(header.tagName, 'TH');
    assert.equal(doc.body.classList.contains('monoleaf-table-footer'), true);
    applyTableAppearance(doc, { headerRow: true });
    assert.equal(dom.window.getComputedStyle(header).color, 'rgb(18, 52, 86)');
    dom.window.close();
});

test('enhanced contrast respects explicit thin, zero and thick borders and virtual table boundaries', () => {
    const sourceCSS = readFileSync(new URL('../reader.css', import.meta.url), 'utf8');
    for (const width of [0, 0.5, 3])
    {
        // jsdom does not resolve CSS custom properties. Resolve inputs before testing the actual cascade.
        const css = sourceCSS.replace(/var\((--[\w-]+),\s*([^()]+)\)/g,
            (_, property, fallback) => property === '--table-border-width' ? `${width}px` : fallback);
        const dom = new JSDOM(`<style>${css}</style><table><thead><tr><th>A</th><th>B</th></tr></thead>
            <tbody><tr><td>One</td><td>Two</td></tr><tr><td>Three</td><td>Four</td></tr></tbody></table>
            <table data-table-start="false" data-table-end="false"><tbody><tr><td>Continuation</td></tr></tbody></table>`);
        const doc = dom.window.document;
        applyTableAppearance(doc, { borderWidth: width });
        applyPalette(doc, {}, false, true);
        const style = element => dom.window.getComputedStyle(element);
        assert.equal(style(doc.querySelector('th')).borderRightWidth, `${width}px`);
        assert.equal(style(doc.querySelector('th')).borderBottomWidth, `${width}px`);
        assert.equal(style(doc.querySelector('td')).borderBottomWidth, `${width}px`);
        assert.equal(style(doc.querySelector('table')).borderTopWidth, `${width}px`);
        const continuation = style(doc.querySelector('table[data-table-start="false"]'));
        assert.equal(continuation.borderTopWidth, '0px');
        assert.equal(continuation.borderBottomWidth, '0px');
        dom.window.close();
    }
});
