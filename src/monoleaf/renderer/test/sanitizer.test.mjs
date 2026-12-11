// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: 495e4243-d810-4fcb-97c8-a165af9afba0
// COMPONENT: Renderer trust boundary tests
// PURPOSE: Reject active markup and unsafe resource addresses before DOM insertion.
import test from 'node:test';
import assert from 'node:assert/strict';
import { JSDOM } from 'jsdom';
import createDOMPurify from 'dompurify';
import { sanitizeDocument, localImageURL } from '../src/sanitizer.mjs';

// GHSA-hrxw-jjj6-2g2j: the bundled library must keep its template protection after HTML reparsing.
test('the sanitizer dependency keeps nested forms from rebuilding template expressions', () =>
{
    const window = new JSDOM('').window;
    try
    {
        const source = "<form><div>{</form><form>{constructor.constructor('alert(1)')()}</form>}";
        const safe = createDOMPurify(window).sanitize(source, { SAFE_FOR_TEMPLATES: true });
        const parsed = window.document.createElement('div');
        parsed.innerHTML = safe;
        assert.doesNotMatch(parsed.textContent, /\{\{|\}\}/);
    }
    finally { window.close(); }
});

test('sanitization removes active elements and handlers', () => {
    const window = new JSDOM('').window;
    const safe = sanitizeDocument(window, '<img src="x" onerror="alert(1)"><iframe src="https://bad"></iframe><script>x()</script>');
    assert.doesNotMatch(safe, /onerror|iframe|script/);
});
test('local image requests retain path and scope validation at native boundary', () => {
    assert.equal(localImageURL('../images/plot.png'), 'monoleaf://document/image?path=..%2Fimages%2Fplot.png');
});
test('HTTPS images use the native proxy while active protocols remain blocked', () => {
    assert.equal(localImageURL('https://example.com/chart.png'), 'monoleaf://document/image?path=https%3A%2F%2Fexample.com%2Fchart.png');
    assert.equal(localImageURL('javascript:alert(1)'), null);
    assert.equal(localImageURL('data:image/svg+xml,x'), null);
});

test('diagram styling survives sanitization without global style injection', async () => {
    const { sanitizeDiagram } = await import('../src/sanitizer.mjs');
    const window = new JSDOM('').window;
    const safe = sanitizeDiagram(window, '<svg id="diagram"><style>#diagram rect {fill:#234567} #diagram text {fill:#ffffff}</style><rect/><text>Visible</text><script>alert(1)</script></svg>');
    assert.match(safe, /fill:.*(?:#234567|rgb\(35, 69, 103\))/);
    assert.match(safe, /fill:.*(?:#ffffff|rgb\(255, 255, 255\))/);
    assert.doesNotMatch(safe, /<style|<script/);
});


test('diagram labels keep literal style markup and never treat CDATA as a stylesheet', async () => {
    const { sanitizeDiagram } = await import('../src/sanitizer.mjs');
    const window = new JSDOM('').window;
    const source = '<svg><text><![CDATA[<style>text {fill:red}</style>]]></text></svg>';
    const holder = window.document.createElement('div');
    holder.innerHTML = sanitizeDiagram(window, source);
    const text = holder.querySelector('text');
    assert.equal(text.textContent, '<style>text {fill:red}</style>');
    assert.equal(text.style.fill, '');
    assert.equal(holder.querySelector('style'), null);
    window.close();
});


test('diagram styles retain local paint references and reject active or remote content', async () => {
    const { sanitizeDiagram } = await import('../src/sanitizer.mjs');
    const window = new JSDOM('').window;
    const source = '<svg onload="alert(1)"><style>rect {fill:url(#paint);stroke:url(https://attacker.invalid/x)}</style>' +
        '<defs><linearGradient id="paint"/></defs><rect/><script>alert(1)</script>' +
        '<foreignObject><iframe src="https://attacker.invalid/x"/></foreignObject></svg>';
    const safe = sanitizeDiagram(window, source);
    const holder = window.document.createElement('div'); holder.innerHTML = safe;
    assert.equal(holder.querySelector('script,style,foreignObject,iframe,[onload]'), null);
    assert.match(holder.querySelector('rect').style.fill, /#paint/);
    assert.equal(holder.querySelector('rect').style.stroke, '');
    assert.doesNotMatch(safe, /attacker\.invalid/);
    window.close();
});
