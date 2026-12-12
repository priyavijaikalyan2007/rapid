// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: 0d4b2e78-3321-4200-a7e0-1cf63334dec1
// COMPONENT: Link preview regression coverage
// PURPOSE: Verify bounded rendering, geometry and saved user choices.
import test from 'node:test';
import assert from 'node:assert/strict';
import { renderPreview } from '../src/preview-renderer.mjs';
import { JSDOM } from 'jsdom';
import { LinkPreview, previewFrame } from '../src/link-preview.mjs';

test('previews render headings, lists, tables, inline code and safe links, without comment metadata', () =>
{
    const html = renderPreview('---\r\nsecret: value\r\n---\r\n<!-- Copyright hidden -->\n# Title\n\n**bold** `code`\n\n- item\n\n| A | B |\n|---|---|\n| 1 | 2 |\n\n[Next](sub/next.md)');
    assert.match(html, /<h1/); assert.match(html, /<strong>bold<\/strong>/);
    assert.match(html, /<code>code<\/code>/); assert.match(html, /<ul>/); assert.match(html, /<table/);
    assert.match(html, /href="sub\/next.md"/); assert.doesNotMatch(html, /Copyright|hidden|secret/);
});

test('bounded previews hide truncated comments and metadata but preserve literal comments in code', () =>
{
    assert.doesNotMatch(renderPreview('Visible <!-- PRIVATE unfinished'), /PRIVATE|unfinished/);
    assert.equal(renderPreview('---\nsecret: unfinished'), '');
    assert.match(renderPreview('```html\n<!-- literal -->\n```'), /literal/);
    assert.doesNotMatch(renderPreview('<!--' + 'private'.repeat(4000)), /private/);
    assert.ok(renderPreview('paragraph\n\n'.repeat(5000)).length < 262144);
});

test('preview resources stay inert and formulas remain available for safe enhancement', () =>
{
    const html = renderPreview('![Photo](https://example.com/a.png)\n\n```mermaid\ngraph TD; A-->B\n```\n\n$x^2$');
    assert.doesNotMatch(html, /<img|data-src|data-mermaid/);
    assert.match(html, /Photo/); assert.match(html, /graph TD/); assert.match(html, /data-math/);
});

test('fitting a preview never changes its requested size and fits even a very small viewport', () =>
{
    const desired = { width: 640, height: 480 };
    const anchor = { left: 700, top: 600, bottom: 620 };
    const frame = previewFrame(desired, anchor, 800, 700);
    assert.ok(frame.left >= 8 && frame.top >= 8);
    assert.ok(frame.left + frame.width <= 792 && frame.top + frame.height <= 692);
    const tiny = previewFrame(desired, anchor, 200, 150);
    assert.equal(tiny.width, 184); assert.equal(tiny.height, 134);
    assert.deepEqual(desired, { width: 640, height: 480 });
    assert.equal(previewFrame(desired, anchor, 1400, 1000).width, 640);
});


test('pointer resizing saves only user requests and screen fitting preserves the preferred size', () =>
{
    const dom = new JSDOM('<aside id="preview"><div id="monoleaf-preview-text"></div><button id="monoleaf-preview-resize"></button></aside>');
    const { window } = dom;
    const box = window.document.getElementById('preview');
    const handle = box.querySelector('button');
    const saved = [];
    handle.setPointerCapture = () => {};
    box.getBoundingClientRect = () => ({ width: 480, height: 360 });
    const controller = new LinkPreview(window, box, size => saved.push({ ...size }));
    const anchor = { getBoundingClientRect: () => ({ left: 50, top: 40, bottom: 60 }) };
    controller.configure({ width: 600, height: 420, lastWidth: 480, lastHeight: 360 });
    controller.show(anchor);
    controller.beginResize({ button: 0, clientX: 480, clientY: 360, pointerId: 1, preventDefault() {} });
    controller.moveResize({ clientX: 580, clientY: 440 });
    assert.equal(saved.length, 0);
    controller.endResize({ clientX: 580, clientY: 440 });
    assert.deepEqual(saved, [{ width: 580, height: 440 }]);
    Object.defineProperty(window, 'innerWidth', { value: 320, configurable: true });
    Object.defineProperty(window, 'innerHeight', { value: 300, configurable: true });
    window.dispatchEvent(new window.Event('resize'));
    assert.equal(box.style.width, '304px');
    assert.equal(box.style.height, '284px');
    assert.deepEqual(controller.size, { width: 580, height: 440 });
    assert.equal(saved.length, 1);
    Object.defineProperty(window, 'innerWidth', { value: 1200 });
    Object.defineProperty(window, 'innerHeight', { value: 900 });
    window.dispatchEvent(new window.Event('resize'));
    assert.equal(box.style.width, '580px');
    controller.configure({ width: 600, height: 420, rememberLastSize: false, lastWidth: 800, lastHeight: 600 });
    assert.deepEqual(controller.size, { width: 600, height: 420 });
    dom.window.close();
});
