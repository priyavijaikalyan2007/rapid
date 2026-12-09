// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: 610c05ad-e2ce-4b28-8028-47d1129dcf44
// COMPONENT: Remote image rendering contracts
// PURPOSE: Verify native routing, document identity and retries without direct renderer networking.
import test from 'node:test';
import assert from 'node:assert/strict';
import { JSDOM } from 'jsdom';
import { refreshImages } from '../src/rich-content.mjs';

test('remote images stay lazy and use the native document-scoped proxy', () =>
{
    const { window } = new JSDOM('<article><img loading="lazy" data-src="https://example.invalid/chart.png" alt="Chart"></article>');
    const element = window.document.querySelector('article');
    let measurements = 0;
    refreshImages(element, { measure: () => measurements++, epoch: 'document-one', revision: 1 });
    const image = element.querySelector('img');
    const url = new URL(image.src);
    assert.equal(url.protocol, 'monomark:');
    assert.equal(url.searchParams.get('path'), 'https://example.invalid/chart.png');
    assert.equal(url.searchParams.get('epoch'), 'document-one');
    assert.equal(image.getAttribute('loading'), 'lazy');
    image.dispatchEvent(new window.Event('load'));
    assert.equal(measurements, 1);
});

test('policy retries change the resource address and restore the original alternative text', () =>
{
    const { window } = new JSDOM('<article><img data-src="../chart.png" alt="Chart"></article>');
    const element = window.document.querySelector('article');
    const image = element.querySelector('img');
    refreshImages(element, { measure() {}, revision: 1 });
    const old = image.src;
    image.dispatchEvent(new window.Event('error'));
    assert.equal(image.alt, 'Chart (image unavailable)');
    refreshImages(element, { measure() {}, revision: 2 });
    assert.notEqual(image.src, old);
    assert.equal(image.alt, 'Chart');
});


test('HTML image sources also use the native resource proxy', () =>
{
    const { window } = new JSDOM('<article><img src="chart.png" alt="Chart" width="160"></article>');
    const element = window.document.querySelector('article');
    refreshImages(element, { measure() {} });
    assert.equal(new URL(element.querySelector('img').src).protocol, 'monomark:');
    assert.equal(element.querySelector('img').getAttribute('width'), '160');
});
