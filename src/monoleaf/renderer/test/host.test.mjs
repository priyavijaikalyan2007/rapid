// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: 101d741c-c4e7-4a3e-a4f5-583181f006d9
// COMPONENT: Renderer bridge lifecycle tests
// PURPOSE: Verify document-generation changes and stale-position protection independently of layout.
import test, { after } from 'node:test';
import assert from 'node:assert/strict';
import { readFile } from 'node:fs/promises';
import { JSDOM } from 'jsdom';

const dom = new JSDOM(await readFile(new URL('../index.html', import.meta.url), 'utf8'), { url: 'https://reader.invalid/' });
const messages = [];
const workers = [];
globalThis.window = dom.window;
globalThis.document = dom.window.document;
globalThis.SVGElement = dom.window.SVGElement;
globalThis.CSSStyleSheet = dom.window.CSSStyleSheet;
globalThis.getComputedStyle = dom.window.getComputedStyle.bind(dom.window);
let systemDark = false;
const appearanceListeners = [];
let systemIncreasedContrast = false;
const contrastListeners = [];
globalThis.matchMedia = query => ({
    matches: query.includes('prefers-contrast') ? systemIncreasedContrast : systemDark,
    addEventListener(_, callback) { (query.includes('prefers-contrast') ? contrastListeners : appearanceListeners).push(callback); }
});
globalThis.requestAnimationFrame = callback => callback();
dom.window.scrollTo = () => {};
dom.window.SVGElement.prototype.getBBox = () => ({ x: 0, y: 0, width: 120, height: 30 });
dom.window.SVGElement.prototype.getComputedTextLength = () => 80;
dom.window.HTMLElement.prototype.getBoundingClientRect = () => ({ top: 0, left: 0, width: 400, bottom: 80, height: 80 });
Object.defineProperty(document, 'fonts', { value: { ready: Promise.resolve() } });
dom.window.webkit = { messageHandlers: { reader: { postMessage: value => messages.push(value) } } };
globalThis.fetch = async () => ({ text: async () => '' });
globalThis.Worker = class {
    constructor() { workers.push(this); }
    sent = [];
    postMessage(message) { this.sent.push(message); }
    terminate() {}
};
await import('../src/host.mjs');
after(() =>
{
    // Cancel pending selection and position callbacks before jsdom releases the document.
    window.Monoleaf.command({ type: 'clear', epoch: 'test-cleanup' });
    dom.window.close();
});

test('paged viewing scales the complete canonical paper instead of shrinking its text column', async () => {
    const originalWidth = window.innerWidth;
    window.innerWidth = 375;
    try
    {
        window.Monoleaf.command({ type: 'preferences', value: { layoutMode: 'pages', paperWidth: 816,
            paperHeight: 1056, paperMargin: 48 } });
        window.Monoleaf.command({ type: 'load', epoch: 'fixed-paper-scale' });
        await new Promise(resolve => setTimeout(resolve, 20));
        const worker = workers.at(-1);
        const blocks = [{ id: 'paper-block', blockID: 'paper-block', estimate: 80, html: '<p>Canonical text.</p>' }];
        worker.onmessage({ data: { type: 'index', outline: [], links: [], blocks } });
        worker.onmessage({ data: { type: 'range', request: worker.sent.at(-1).request, start: 0, blocks } });
        assert.equal(document.querySelector('.monoleaf-page').style.width, '816px');
        assert.equal(document.getElementById('monoleaf-document').style.width, '816px');
        assert.equal(document.getElementById('monoleaf-document').style.transform, `scale(${311 / 816})`);
        assert.equal(document.getElementById('monoleaf-stage').style.width, '311px');
        window.Monoleaf.command({ type: 'zoom', value: 0.25 });
        assert.equal(document.getElementById('monoleaf-document').style.width, '816px');
        assert.equal(document.getElementById('monoleaf-document').style.transform, `scale(${311 / 816 * 1.25})`);
    }
    finally
    {
        window.innerWidth = originalWidth;
        window.Monoleaf.command({ type: 'preferences', value: {} });
    }
});

test('absolute zoom presets are idempotent and reject invalid values while preserving bounds', async () => {
    window.Monoleaf.command({ type: 'preferences', value: {} });
    window.Monoleaf.command({ type: 'load', epoch: 'absolute-zoom' });
    await new Promise(resolve => setTimeout(resolve, 20));
    try
    {
        window.Monoleaf.command({ type: 'zoom', scale: 2 });
        window.Monoleaf.command({ type: 'zoom', scale: 2 });
        assert.equal(document.body.style.zoom, '2');
        window.Monoleaf.command({ type: 'zoom', scale: Infinity });
        assert.equal(document.body.style.zoom, '2');
        window.Monoleaf.command({ type: 'zoom', scale: 100 });
        assert.equal(document.body.style.zoom, '3');
        window.Monoleaf.command({ type: 'zoom', scale: 0.01 });
        assert.equal(document.body.style.zoom, '0.5');
    }
    finally { window.Monoleaf.command({ type: 'zoom', value: 0 }); }
});

test('a new load removes old selectable content before its worker is ready',async()=>{
    document.getElementById('monoleaf-document').innerHTML='<section class="monoleaf-block"><p>Old source</p></section>';
    window.Monoleaf.command({type:'load',epoch:'no-stale-selection'});
    assert.doesNotMatch(document.getElementById('monoleaf-document').textContent,/Old source/);
    await new Promise(resolve=>setTimeout(resolve,20));
});

test('an initial fragment requests its destination before the page can scroll', async () => {
    window.Monoleaf.command({ type: 'load', epoch: 'initial-fragment', anchor: 'far-90' });
    await new Promise(resolve => setTimeout(resolve, 20));
    const worker = workers.at(-1);
    const blocks = Array.from({ length: 100 }, (_, index) =>
        ({ id: `far-${index}`, blockID: `far-${index}`, estimate: 80 }));
    worker.onmessage({ data: { type: 'index', outline: [], links: [], blocks } });
    const range = worker.sent.findLast(message => message.type === 'range');
    assert.ok(range.start <= 90 && range.end > 90, 'The bounded range must include the linked destination.');
    assert.equal(messages.filter(value => value.type === 'navigationJump' && value.epoch === 'initial-fragment').length, 0);
});

test('a retained reading block needs no scroll correction at its current offset', async () => {
    window.Monoleaf.command({ type: 'load', epoch: 'stable-reading-position' });
    await new Promise(resolve => setTimeout(resolve, 20));
    const worker = workers.at(-1);
    const blocks = [{ id: 'reading-block', blockID: 'reading-block', estimate: 80, html: '<p>Reading.</p>' }];
    worker.onmessage({ data: { type: 'index', outline: [], links: [], blocks } });
    const request = worker.sent.findLast(message => message.type === 'range').request;
    worker.onmessage({ data: { type: 'range', request, start: 0, blocks } });
    document.querySelector('.monoleaf-block').getBoundingClientRect = () => ({ top: -10, bottom: 70, height: 80 });
    const originalScroll = window.scrollTo;
    const calls = [];
    window.scrollTo = (x, y) => calls.push([x, y]);
    try
    {
        worker.onmessage({ data: { type: 'range', request, start: 0, blocks } });
        assert.equal(calls.length, 0);
    }
    finally { window.scrollTo = originalScroll; }
});

test('overlapping scroll ranges retain rendered blocks instead of rebuilding rich content', async () => {
    window.Monoleaf.command({ type: 'load', epoch: 'stable-scroll-dom' });
    await new Promise(resolve => setTimeout(resolve, 20));
    const worker = workers.at(-1);
    const blocks = Array.from({ length: 30 }, (_, index) => ({ id: `keep-${index}`, blockID: `keep-${index}`,
        estimate: 80, html: `<p>Paragraph ${index}.</p>` }));
    worker.onmessage({ data: { type: 'index', outline: [], links: [], blocks } });
    const request = worker.sent.findLast(message => message.type === 'range').request;
    worker.onmessage({ data: { type: 'range', request, start: 0, blocks: blocks.slice(0, 15) } });
    const retained = document.getElementById('keep-5');
    worker.onmessage({ data: { type: 'range', request, start: 1, blocks: blocks.slice(1, 16) } });
    assert.equal(document.getElementById('keep-5'), retained);
});

test('ordinary scroll mounts do not replay an old offset on later animation frames', async () => {
    window.Monoleaf.command({ type: 'load', epoch: 'no-scroll-replay' });
    await new Promise(resolve => setTimeout(resolve, 20));
    const worker = workers.at(-1);
    const blocks = [{ id: 'scroll-block', blockID: 'scroll-block', estimate: 80, html: '<p>Reading.</p>' }];
    worker.onmessage({ data: { type: 'index', outline: [], links: [], blocks } });
    const request = worker.sent.findLast(message => message.type === 'range').request;
    worker.onmessage({ data: { type: 'range', request, start: 0, blocks } });
    const originalFrame = globalThis.requestAnimationFrame;
    const originalScroll = window.scrollTo;
    const frames = [];
    const calls = [];
    globalThis.requestAnimationFrame = callback => frames.push(callback);
    window.scrollTo = (x, y) => calls.push([x, y]);
    try
    {
        worker.onmessage({ data: { type: 'range', request, start: 0, blocks } });
        calls.length = 0;
        while (frames.length) { frames.shift()(); }
        assert.equal(calls.length, 0, 'Later frames must not fight native scrolling.');
    }
    finally
    {
        globalThis.requestAnimationFrame = originalFrame;
        window.scrollTo = originalScroll;
    }
});

test('paged scroll ranges retain the rendered content of overlapping blocks', async () => {
    window.Monoleaf.command({ type: 'preferences', value: { layoutMode: 'pages' } });
    window.Monoleaf.command({ type: 'load', epoch: 'stable-page-content' });
    await new Promise(resolve => setTimeout(resolve, 20));
    const worker = workers.at(-1);
    const blocks = Array.from({ length: 30 }, (_, index) => ({ id: `page-${index}`, blockID: `page-${index}`,
        estimate: 80, html: `<p>Paragraph ${index}.</p>` }));
    worker.onmessage({ data: { type: 'index', outline: [], links: [], blocks } });
    const current = () => worker.sent.findLast(message => message.type === 'range').request;
    worker.onmessage({ data: { type: 'range', request: current(), start: 0, blocks: blocks.slice(0, 15) } });
    const retained = document.getElementById('page-5');
    worker.onmessage({ data: { type: 'range', request: current(), start: 1, blocks: blocks.slice(1, 16) } });
    try { assert.equal(document.getElementById('page-5'), retained); }
    finally { window.Monoleaf.command({ type: 'preferences', value: {} }); }
});

test('an explicit destination survives a delayed native scroll reset during tab presentation', async () => {
    window.Monoleaf.command({ type: 'load', epoch: 'native-scroll-reset' });
    await new Promise(resolve => setTimeout(resolve, 20));
    const worker = workers.at(-1);
    const blocks = [{ id: 'restore-target', blockID: 'restore-target', estimate: 80, html: '<p>Target.</p>' }];
    worker.onmessage({ data: { type: 'index', outline: [], links: [], blocks } });
    const current = () => worker.sent.findLast(message => message.type === 'range').request;
    worker.onmessage({ data: { type: 'range', request: current(), start: 0, blocks } });
    const target = document.getElementById('restore-target');
    const originalScroll = window.scrollTo;
    target.getBoundingClientRect = () => ({ top: 100 - window.scrollY, bottom: 180 - window.scrollY, height: 80 });
    window.scrollTo = (x, y) => { window.scrollY = y; };
    try
    {
        window.Monoleaf.command({ type: 'jump', id: 'restore-target' });
        worker.onmessage({ data: { type: 'range', request: current(), start: 0, blocks } });
        window.scrollY = 0;
        window.dispatchEvent(new window.Event('scroll'));
        assert.equal(window.scrollY, 100);
        window.dispatchEvent(new window.Event('touchstart'));
        window.scrollY = 20;
        window.dispatchEvent(new window.Event('scroll'));
        assert.equal(window.scrollY, 20, 'A reader gesture must take control immediately.');
    }
    finally { window.scrollY = 0; window.scrollTo = originalScroll; }
});

test('resizing restores the last reading offset before the browser resets its scroll position', async () => {
    window.Monoleaf.command({ type: 'load', epoch: 'resize-reading-position' });
    await new Promise(resolve => setTimeout(resolve, 20));
    const worker = workers.at(-1);
    const blocks = [{ id: 'resize-block', blockID: 'resize-block', estimate: 80, html: '<p>Reading.</p>' }];
    worker.onmessage({ data: { type: 'index', outline: [], links: [], blocks } });
    const currentRequest = () => worker.sent.findLast(message => message.type === 'range').request;
    worker.onmessage({ data: { type: 'range', request: currentRequest(), start: 0, blocks } });
    const element = document.querySelector('.monoleaf-block');
    element.getBoundingClientRect = () => ({ top: -10, bottom: 70, height: 80 });
    window.dispatchEvent(new window.Event('scroll'));
    element.getBoundingClientRect = () => ({ top: 300, bottom: 380, height: 80 });
    const originalScroll = window.scrollTo;
    const calls = [];
    window.scrollTo = (x, y) => calls.push([x, y]);
    try
    {
        window.dispatchEvent(new window.Event('resize'));
        worker.onmessage({ data: { type: 'range', request: currentRequest(), start: 0, blocks } });
        assert.deepEqual(calls.at(-1), [0, 10]);
    }
    finally { window.scrollTo = originalScroll; }
});

test('virtualized mounts preserve selection endpoints and Copy uses the full indexed range', async () => {
    window.Monoleaf.command({type:'load',epoch:'long-selection'});
    await new Promise(resolve=>setTimeout(resolve,20));
    const worker=workers.at(-1);
    const blocks=Array.from({length:50},(_,i)=>({id:`s-${i}`,blockID:`s-${i}`,estimate:80,textLength:15,
        html:`<p>Paragraph ${i}.</p>`}));
    worker.onmessage({data:{type:'index',outline:[],links:[],blocks}});
    const rangeRequest=()=>worker.sent.findLast(item=>item.type==='range').request;
    worker.onmessage({data:{type:'range',request:rangeRequest(),start:0,blocks:blocks.slice(0,3)}});
    const paragraphs=document.querySelectorAll('.monoleaf-block p');
    window.getSelection().setBaseAndExtent(paragraphs[0].firstChild,2,paragraphs[2].firstChild,5);
    document.dispatchEvent(new window.MouseEvent('mouseup',{bubbles:true}));
    worker.onmessage({data:{type:'range',request:rangeRequest(),start:1,blocks:blocks.slice(1,4)}});
    const event=new window.Event('copy',{bubbles:true,cancelable:true});
    document.getElementById('monoleaf-document').dispatchEvent(event);
    assert.equal(event.defaultPrevented,true);
    const request=worker.sent.at(-1);
    assert.equal(request.type,'selection');
    assert.deepEqual(request.range.anchor,{index:0,offset:2});
    worker.onmessage({data:{type:'selection-result',purpose:'copy',selectionID:request.selectionID,text:'Full selection'}});
    assert.equal(messages.at(-1).type,'copyText');
    assert.equal(messages.at(-1).text,'Full selection');
    assert.equal(document.querySelectorAll('.monoleaf-block').length,3);
    await new Promise(resolve=>setTimeout(resolve,300));
});

test('Select All covers the full index and document replacement cancels pending clipboard data', async () => {
    window.Monoleaf.command({type:'load',epoch:'all-selection'});
    await new Promise(resolve=>setTimeout(resolve,20));
    const worker=workers.at(-1);
    const blocks=Array.from({length:1000},(_,i)=>({id:`all-${i}`,blockID:`all-${i}`,estimate:80,textLength:20}));
    worker.onmessage({data:{type:'index',outline:[],links:[],blocks}});
    worker.onmessage({data:{type:'range',request:worker.sent.at(-1).request,start:0,
        blocks:[{...blocks[0],html:'<p>Visible paragraph.</p>'}]}});
    const root=document.getElementById('monoleaf-document');
    root.dispatchEvent(new window.KeyboardEvent('keydown',{key:'a',metaKey:true,bubbles:true,cancelable:true}));
    root.dispatchEvent(new window.Event('copy',{bubbles:true,cancelable:true}));
    const request=worker.sent.at(-1);
    assert.deepEqual(request.range.focus,{index:999,offset:20});
    window.Monoleaf.command({type:'load',epoch:'replacement-selection'});
    const count=messages.length;
    worker.onmessage({data:{type:'selection-result',purpose:'copy',selectionID:request.selectionID,text:'Stale content'}});
    assert.equal(messages.length,count);
    await new Promise(resolve=>setTimeout(resolve,20));
});

test('reference indexes are sent only with a new document parse', async () => {
    window.Monoleaf.command({ type: 'load', epoch: 'reference-options', references: {
        implicitFileLinks: true, implicitSectionLinks: true, documentPath: 'Reader.md', linkPaths: ['Other.md']
    } });
    await new Promise(resolve => setTimeout(resolve, 20));
    assert.equal(workers.at(-1).sent.at(-1).references.implicitFileLinks, true);
    assert.deepEqual(workers.at(-1).sent.at(-1).references.linkPaths, ['Other.md']);
});

test('implicit document links request a new native tab on ordinary click', async () => {
    window.Monoleaf.command({ type: 'load', epoch: 'implicit-click' });
    await new Promise(resolve => setTimeout(resolve, 20));
    const worker = workers.at(-1);
    worker.onmessage({ data: { type: 'index', outline: [], links: [], blocks: [{ id: 'b', blockID: 'b', estimate: 80 }] } });
    worker.onmessage({ data: { type: 'range', request: worker.sent.at(-1).request, start: 0,
        blocks: [{ id: 'b', html: '<p><a href="Other.md" data-new-tab="true">Other.md</a></p>' }] } });
    document.querySelector('a').dispatchEvent(new window.MouseEvent('click', { bubbles: true, cancelable: true }));
    assert.equal(messages.at(-1).newTab, true);
    await new Promise(resolve => setTimeout(resolve, 300));
});

test('export resolution returns source locations without changing the viewport', async () => {
    window.Monoleaf.command({ type: 'load', epoch: 'export-resolution' });
    await new Promise(resolve => setTimeout(resolve, 20));
    const worker = workers.at(-1);
    worker.onmessage({ data: { type: 'index', outline: [], links: [], blocks: [{ id: 'visible', blockID: 'block-0', estimate: 80 }] } });
    worker.onmessage({ data: { type: 'range', request: worker.sent.at(-1).request, start: 0,
        blocks: [{ id: 'visible', html: '<p>Visible document</p>' }] } });
    const before = document.getElementById('monoleaf-document').innerHTML;
    const records = [{ id: 'saved', anchors: [{ blockID: 'heading', quote: 'Heading', prefix: '', suffix: '' }] }];
    const pending = window.Monoleaf.exportLocations(records);
    const request = worker.sent.at(-1);
    assert.equal(request.type, 'export-locations');
    worker.onmessage({ data: { type: 'export-locations', exportID: request.exportID, sourceHash: 'a'.repeat(64), blocks: [
        { id: 'heading', blockID: 'block-4', line: 8, endLine: 9, section: 'Document › Heading', html: '<h2 id="heading">Heading</h2>' }
    ] } });
    const result = await pending;
    assert.deepEqual(result.annotations[0].anchors[0].location, { line: 9, endLine: 9, section: 'Document › Heading' });
    assert.equal(document.getElementById('monoleaf-document').innerHTML, before);
    assert.equal(result.sourceHash, 'a'.repeat(64));
    await new Promise(resolve => setTimeout(resolve, 300));
});

test('document replacement cancels a pending export instead of returning stale locations', async () => {
    const pending = window.Monoleaf.exportLocations([]);
    const rejected = assert.rejects(pending, /document changed/);
    window.Monoleaf.command({ type: 'load', epoch: 'cancel-export' });
    await rejected;
    await new Promise(resolve => setTimeout(resolve, 20));
});

test('an empty indexed document can still export its reading notes', async () => {
    window.Monoleaf.command({ type: 'load', epoch: 'empty-export' });
    await new Promise(resolve => setTimeout(resolve, 20));
    const worker = workers.at(-1);
    worker.onmessage({ data: { type: 'index', outline: [], links: [], blocks: [] } });
    const pending = window.Monoleaf.exportLocations([]);
    const request = worker.sent.at(-1);
    worker.onmessage({ data: { type: 'export-locations', exportID: request.exportID,
        sourceHash: 'b'.repeat(64), blocks: [] } });
    assert.deepEqual(await pending, { annotations: [], sourceHash: 'b'.repeat(64) });
});

test('code remains monospace when the body font is proportional', () => {
    window.Monoleaf.command({ type: 'preferences', value: { fontFamily: 'Atkinson Hyperlegible' } });
    assert.equal(document.documentElement.style.getPropertyValue('--code-font'), 'ui-monospace');
});

test('source line settings apply to mounted blocks and stay outside selected quotations', async () => {
    window.Monoleaf.command({ type: 'load', epoch: 'source-lines' });
    await new Promise(resolve => setTimeout(resolve, 20));
    window.Monoleaf.command({ type: 'preferences', value: { showLineNumbers: true, preserveLineBreaks: true } });
    const worker = workers.at(-1);
    const block = { id: 'b', blockID: 'block-0', line: 1, endLine: 3, estimate: 80,
        html: '<p>Status: Draft<span class="monoleaf-softbreak">\n</span>Date: Today</p>' };
    worker.onmessage({ data: { type: 'index', outline: [], links: [], sourceLines: 200, blocks: [block] } });
    worker.onmessage({ data: { type: 'range', request: worker.sent.at(-1).request, start: 0, blocks: [block] } });
    assert.equal(document.querySelector('.monoleaf-line-number')?.textContent, '002');
    assert.equal(document.body.classList.contains('monoleaf-preserve-breaks'), true);
    const range = document.createRange();
    range.selectNodeContents(document.querySelector('.monoleaf-block'));
    window.getSelection().removeAllRanges();
    window.getSelection().addRange(range);
    document.dispatchEvent(new window.MouseEvent('mouseup', { bubbles: true }));
    assert.equal(messages.at(-1).anchors[0].quote, 'Status: Draft\nDate: Today');
    await new Promise(resolve => setTimeout(resolve, 300));
});

test('heading destinations have one DOM ID and retain their saved annotation alias', async () => {
    window.Monoleaf.command({ type: 'load', epoch: 'unique-heading' });
    await new Promise(resolve => setTimeout(resolve, 20));
    const worker = workers.at(-1);
    const block = { id: 'three-forms', blockID: 'block-2', estimate: 80,
        html: '<h2 id="three-forms">3. Three forms</h2>\n' };
    worker.onmessage({ data: { type: 'index', outline: [], links: [], blocks: [block] } });
    worker.onmessage({ data: { type: 'range', request: worker.sent.at(-1).request, start: 0, blocks: [block] } });
    assert.equal(document.querySelectorAll('#three-forms').length, 1);
    assert.equal(document.querySelector('.monoleaf-block').dataset.anchor, 'three-forms');
    await new Promise(resolve => setTimeout(resolve, 300));
});

test('document replacement suppresses stale reading positions', async () => {
    window.Monoleaf.command({ type: 'load', epoch: 'first' });
    await new Promise(resolve => setTimeout(resolve, 20));
    workers[0].onmessage({ data: { type: 'index', outline: [], links: [], blocks: [{ id: 'old', blockID: 'old', estimate: 80 }] } });
    workers[0].onmessage({ data: { type: 'range', request: workers[0].sent.at(-1).request, start: 0, blocks: [{ id: 'old', html: '<p>old</p>' }] } });
    window.Monoleaf.command({ type: 'load', epoch: 'next' });
    window.dispatchEvent(new window.Event('scroll'));
    await new Promise(resolve => setTimeout(resolve, 320));
    assert.equal(messages.filter(message => message.type === 'position' && message.epoch === 'next').length, 0);
});

test('native commands preserve document context and expose link actions', async () => {
    window.Monoleaf.command({ type: 'load', epoch: 'current' });
    await new Promise(resolve => setTimeout(resolve, 20));
    const worker = workers.at(-1);
    worker.onmessage({ data: { type: 'index', outline: [{ id: 'heading', blockID: 'a' }], links: [], blocks: [{ id: 'a', blockID: 'a', estimate: 80 }] } });
    worker.onmessage({ data: { type: 'range', request: worker.sent.at(-1).request, start: 0, blocks: [{ id: 'a', html: '<p><a href="next.md">Next</a></p>' }] } });
    const anchor = document.querySelector('a');
    anchor.dispatchEvent(new window.MouseEvent('pointerover', { bubbles: true }));
    assert.equal(messages.at(-1).type, 'preview');
    window.Monoleaf.command({ type: 'preview', href: 'next.md', previewID: messages.findLast(item => item.type === 'preview').previewID, text: 'Opening prose' });
    assert.equal(document.getElementById('monoleaf-preview-text').textContent, 'Opening prose');
    document.getElementById('monoleaf-open-tab').click();
    assert.equal(messages.at(-1).newTab, true);
    window.Monoleaf.command({ type: 'preferences', value: { bodySize: 18, codeFontFamily: 'Menlo', columnBanding: true } });
    assert.equal(document.documentElement.style.getPropertyValue('--code-font'), '"Menlo"');
    assert.equal(document.body.classList.contains('monoleaf-column-banding'), true);
    window.Monoleaf.command({ type: 'find', query: 'Next' });
    assert.equal(worker.sent.at(-1).type, 'find');
    worker.onmessage({ data: { type: 'found', matches: [0] } });
    window.Monoleaf.command({ type: 'next', direction: -1 });
    window.Monoleaf.command({ type: 'jump', id: 'heading' });
    window.Monoleaf.command({ type: 'jump', id: 'missing' });
    assert.match(messages.at(-1).message, /no matching destination/);
    window.Monoleaf.command({ type: 'zoom', value: 0 });
    assert.equal(document.body.style.zoom, '1');
    window.Monoleaf.command({ type: 'print' });
    worker.onmessage({ data: { type: 'print-page', printID: worker.sent.at(-1).printID, start: 0, blocks: [{ html: '<p>Printable</p>' }] } });
    await new Promise(resolve => setTimeout(resolve, 10));
    assert.equal(messages.at(-1).type, 'printReady');
    window.Monoleaf.command({ type: 'afterPrint' });
    worker.onmessage({ data: { type: 'failure', message: 'bad document' } });
    assert.equal(document.getElementById('monoleaf-status').textContent, 'bad document');
    await new Promise(resolve => setTimeout(resolve, 300));
});

test('touch links navigate on the first tap without opening the hover preview', async () => {
    window.Monoleaf.command({ type: 'load', epoch: 'touch-reference-link' });
    await new Promise(resolve => setTimeout(resolve, 20));
    const worker = workers.at(-1);
    const block = { id: 'touch-link', blockID: 'touch-link', estimate: 80,
        html: '<p><a href="Guide.md">Guide</a></p>' };
    worker.onmessage({ data: { type: 'index', outline: [], links: [], blocks: [block] } });
    worker.onmessage({ data: { type: 'range', request: worker.sent.at(-1).request, start: 0, blocks: [block] } });
    const anchor = document.querySelector('a');
    const start = messages.length;
    for (const type of ['pointerover', 'pointerdown', 'focusin'])
    {
        const event = new window.Event(type, { bubbles: true });
        Object.defineProperty(event, 'pointerType', { value: 'touch' });
        anchor.dispatchEvent(event);
    }
    anchor.click();
    assert.equal(messages.slice(start).filter(message => message.type === 'preview').length, 0);
    assert.equal(messages.at(-1).type, 'navigate');
    const keyboardErrors = [];
    const recordKeyboardError = event => { keyboardErrors.push(event.error); event.preventDefault(); };
    window.addEventListener('error', recordKeyboardError);
    document.dispatchEvent(new window.KeyboardEvent('keydown', { key: 'Tab', bubbles: true }));
    window.removeEventListener('error', recordKeyboardError);
    assert.equal(keyboardErrors.length, 0, 'Document-level keyboard input must not require an Element target.');
    anchor.dispatchEvent(new window.Event('focusin', { bubbles: true }));
    assert.equal(messages.at(-1).type, 'preview', 'Keyboard focus retains preview access.');
});

test('rich artifacts retain visible diagram labels and copy rendered images', async () => {
    window.Monoleaf.command({ type: 'load', epoch: 'rich' });
    await new Promise(resolve => setTimeout(resolve, 20));
    const diagram = encodeURIComponent('graph LR\nA[Read] --> B[Understand]');
    workers.at(-1).onmessage({ data: { type: 'index', outline: [], links: [], blocks: [{ id: 'a', blockID: 'a', estimate: 80 }] } });
    workers.at(-1).onmessage({ data: { type: 'range', request: workers.at(-1).sent.at(-1).request, start: 0, blocks: [{ id: 'a', html:
        `<div data-mermaid="${diagram}"></div><span data-math="x%5E2"></span><pre><code class="language-swift">let x = 1</code></pre><img data-src="photo.png"><img data-src="https://remote.invalid/x.png">` }] } });
    for (let attempt = 0; attempt < 100 && !document.querySelector('[data-mermaid] svg'); attempt++)
    {
        await new Promise(resolve => setTimeout(resolve, 20));
    }
    assert.match(document.querySelector('[data-mermaid]').textContent, /Understand/);
    assert.ok(document.querySelector('.katex'));
    assert.ok(document.querySelector('.hljs-keyword'));
    assert.match(document.querySelector('img').src, /monoleaf:\/\/document\/image/);
    window.Monoleaf.command({ type: 'appearance', mode: 'dark' });
    await new Promise(resolve => setTimeout(resolve, 100));
    assert.equal(document.documentElement.style.colorScheme, 'dark');
    document.querySelector('[title*="PNG"]').click();
    await new Promise(resolve => setTimeout(resolve, 100));
    assert.equal(messages.at(-1).type, 'copyPNG');
    window.Monoleaf.command({ type: 'copyComplete', epoch: 'previous-document' });
    assert.ok(document.querySelector('.monoleaf-copy-overlay'), 'A stale completion must not clear the current copy');
    window.Monoleaf.command({ type: 'copyComplete', epoch: 'rich' });
    assert.equal(document.querySelector('.monoleaf-copy-overlay'), null);
    await new Promise(resolve => setTimeout(resolve, 300));
});

test('native annotations decorate remounted prose and selection reaches the inspector', async () => {
    window.Monoleaf.command({ type: 'load', epoch: 'notes' });
    await new Promise(resolve => setTimeout(resolve, 20));
    const worker = workers.at(-1);
    worker.onmessage({ data: { type: 'index', outline: [], links: [], blocks: [{ id: 'a', blockID: 'a', estimate: 80 }] } });
    worker.onmessage({ data: { type: 'range', request: worker.sent.at(-1).request, start: 0,
        blocks: [{ id: 'a', html: '<p>Remember this sentence.</p>' }] } });
    const range = document.createRange();
    range.selectNodeContents(document.querySelector('.monoleaf-block p'));
    window.getSelection().removeAllRanges();
    window.getSelection().addRange(range);
    document.dispatchEvent(new window.MouseEvent('mouseup', { bubbles: true }));
    const selection = messages.at(-1);
    assert.equal(selection.type, 'selection');
    assert.equal(selection.anchors[0].quote, 'Remember this sentence.');
    window.Monoleaf.command({ type: 'annotations', value: [{ id: 'note-one', color: 'yellow', anchors: selection.anchors }] });
    resolveCurrentAnnotations(worker);
    const mark = document.querySelector('mark');
    assert.equal(mark.textContent, 'Remember this sentence.');
    assert.deepEqual(messages.at(-1).attached, ['note-one']);
    mark.click();
    assert.equal(messages.at(-1).type, 'annotationSelected');
    assert.equal(messages.at(-1).id, 'note-one');
    await new Promise(resolve => setTimeout(resolve, 300));
});

test('an offscreen annotation finishes at the quote rather than the block start', async () => {
    const original = window.HTMLElement.prototype.getBoundingClientRect;
    const scrolls = [];
    const originalScroll = window.scrollTo;
    window.scrollTo = (x, y) => scrolls.push(y);
    window.HTMLElement.prototype.getBoundingClientRect = function() {
        return { top: this.tagName === 'MARK' ? 900 : 100, left: 0, width: 400, bottom: 980, height: 80 };
    };
    try
    {
        window.Monoleaf.command({ type: 'load', epoch: 'quote-jump' });
        await new Promise(resolve => setTimeout(resolve, 20));
        const worker = workers.at(-1);
        worker.onmessage({ data: { type: 'index', outline: [], links: [], blocks: [
            { id: 'a', blockID: 'a', estimate: 80 }, { id: 'b', blockID: 'b', estimate: 160 }] } });
        window.Monoleaf.command({ type: 'annotations', value: [{ id: 'offscreen', color: 'yellow', anchors: [
            { blockID: 'b', quote: 'Target', prefix: 'Intro. ', suffix: ' text.', start: 7 }] }] });
        resolveCurrentAnnotations(worker);
        window.Monoleaf.command({ type: 'annotation', id: 'offscreen' });
        worker.onmessage({ data: { type: 'range', request: worker.sent.at(-1).request, start: 1,
            blocks: [{ id: 'b', html: '<p>Intro. Target text.</p>' }] } });
        await new Promise(resolve => setTimeout(resolve, 20));
        assert.equal(scrolls.at(-1), 940 - window.innerHeight / 2);
    }
    finally
    {
        window.HTMLElement.prototype.getBoundingClientRect = original;
        window.scrollTo = originalScroll;
    }
});

test('hover preview closes after leaving the link but permits travel into its controls', async () => {
    const anchor = document.createElement('a');
    anchor.href = 'hover-target.md';
    document.getElementById('monoleaf-document').append(anchor);
    const preview = document.getElementById('monoleaf-preview');
    anchor.dispatchEvent(new window.MouseEvent('pointerover', { bubbles: true }));
    anchor.dispatchEvent(new window.MouseEvent('pointerout', { bubbles: true, relatedTarget: document.body }));
    await new Promise(resolve => setTimeout(resolve, 280));
    assert.equal(preview.hidden, true);
    anchor.dispatchEvent(new window.MouseEvent('pointerover', { bubbles: true }));
    anchor.dispatchEvent(new window.MouseEvent('pointerout', { bubbles: true, relatedTarget: preview }));
    preview.dispatchEvent(new window.MouseEvent('pointerover', { bubbles: true }));
    await new Promise(resolve => setTimeout(resolve, 280));
    assert.equal(preview.hidden, false);
    preview.dispatchEvent(new window.MouseEvent('pointerout', { bubbles: true, relatedTarget: document.body }));
    await new Promise(resolve => setTimeout(resolve, 280));
    assert.equal(preview.hidden, true);
    anchor.remove();
});

test('editing a comment updates its tooltip without replacing marks or resolving the whole document', async () => {
    window.Monoleaf.command({ type: 'load', epoch: 'comment-metadata' });
    await new Promise(resolve => setTimeout(resolve, 20));
    const worker = workers.at(-1);
    worker.onmessage({ data: { type: 'index', outline: [], links: [], blocks: [{ id: 'text', estimate: 80 }] } });
    worker.onmessage({ data: { type: 'range', request: worker.sent.at(-1).request, start: 0,
        blocks: [{ id: 'text', html: '<p>A chosen passage.</p>' }] } });
    window.Monoleaf.command({ type: 'annotations', value: [{ id: 'comment', color: 'yellow', comment: 'Before',
        anchors: [{ blockID: 'text', quote: 'chosen', prefix: 'A ', suffix: ' passage.', start: 2 }] }] });
    resolveCurrentAnnotations(worker);
    const mark = document.querySelector('mark[data-annotation="comment"]');
    const count = worker.sent.length;
    window.Monoleaf.command({ type: 'annotationComment', id: 'comment', comment: 'After\na new paragraph' });
    assert.equal(mark.title, 'After\na new paragraph');
    assert.equal(document.querySelector('mark[data-annotation="comment"]'), mark);
    assert.equal(worker.sent.length, count);
});

test('Pages and Pageless modes keep a bounded document and expose estimated progress', async () => {
    window.Monoleaf.command({ type: 'load', epoch: 'page-view' });
    await new Promise(resolve => setTimeout(resolve, 20));
    const worker = workers.at(-1);
    worker.onmessage({ data: { type: 'index', outline: [], links: [], blocks: [{id:'paper-a',blockID:'paper-a',estimate:80}] } });
    window.Monoleaf.command({ type:'preferences', value:{layoutMode:'pages',paperWidth:816,paperHeight:1056,paperMargin:48} });
    worker.onmessage({ data: { type: 'range', request: worker.sent.at(-1).request, start:0,
        blocks:[{id:'paper-a',html:'<p>Paper content.</p>'}] } });
    await new Promise(resolve => setTimeout(resolve, 20));
    assert.ok(document.querySelector('.monoleaf-page'));
    assert.equal(window.Monoleaf.metrics().layout, 'pages');
    assert.ok(messages.some(message => message.type === 'pages' && message.total >= 1));
    window.Monoleaf.command({ type:'preferences', value:{layoutMode:'pageless'} });
    worker.onmessage({ data: { type: 'range', request: worker.sent.at(-1).request, start:0,
        blocks:[{id:'paper-a',html:'<p>Paper content.</p>'}] } });
    assert.equal(document.querySelector('.monoleaf-page'), null);
    assert.match(document.body.textContent, /Paper content/);
    await new Promise(resolve => setTimeout(resolve, 300));
});

test('deferred math does not oscillate between unfinished and measured page heights', async () => {
    window.Monoleaf.command({type:'load',epoch:'stable-paper'});
    await new Promise(resolve => setTimeout(resolve,20));
    const worker = workers.at(-1);
    const original = window.HTMLElement.prototype.getBoundingClientRect;
    let ranges = 0;
    window.HTMLElement.prototype.getBoundingClientRect = function() {
        return {top:0,left:0,width:400,bottom:200,height:this.querySelector('.katex') ? 200 : 80};
    };
    worker.postMessage = message => {
        worker.sent.push(message);
        if (message.type !== 'range') { return; }
        ranges++;
        if (ranges > 6) { return; }
        queueMicrotask(() => worker.onmessage({data:{type:'range',request:message.request,start:0,
            blocks:[{id:'stable',html:'<p><span data-math="x" data-display="false"></span></p>'}]}}));
    };
    try {
        window.Monoleaf.command({type:'preferences',value:{layoutMode:'pages'}});
        worker.onmessage({data:{type:'index',outline:[],links:[],blocks:[{id:'stable',blockID:'stable',estimate:200}]}});
        await new Promise(resolve => setTimeout(resolve,150));
        assert.ok(ranges <= 2, `Requested ${ranges} mounts for a stable block`);
    } finally { window.HTMLElement.prototype.getBoundingClientRect = original; }
    await new Promise(resolve => setTimeout(resolve,300));
});

test('document replacement dismisses the previous local link preview', async () => {
    document.getElementById('monoleaf-preview').hidden = false;
    window.Monoleaf.command({type:'load',epoch:'preview-reset'});
    assert.equal(document.getElementById('monoleaf-preview').hidden,true);
    await new Promise(resolve => setTimeout(resolve,20));
});

test('print cancellation restores the previous block position', async () => {
    window.Monoleaf.command({type:'load',epoch:'print-position'});
    await new Promise(resolve => setTimeout(resolve,20));
    const worker = workers.at(-1);
    worker.onmessage({data:{type:'index',outline:[],links:[],blocks:[{id:'reading',blockID:'reading',estimate:200}]}});
    const mount = () => worker.onmessage({data:{type:'range',request:worker.sent.at(-1).request,start:0,
        blocks:[{id:'reading',html:'<p>Reading location.</p>'}]}});
    mount();
    const original = window.HTMLElement.prototype.getBoundingClientRect;
    const originalScroll = window.scrollTo;
    const scrolls = [];
    window.HTMLElement.prototype.getBoundingClientRect = () => ({top:-120,left:0,width:400,height:200,bottom:80});
    window.scrollTo = (_,top) => scrolls.push(top);
    try {
        window.Monoleaf.command({type:'print'});
        worker.onmessage({data:{type:'print-page',printID:worker.sent.at(-1).printID,start:0,blocks:[{html:'<p>Print view.</p>'}]}});
        await new Promise(resolve => setTimeout(resolve,20));
        window.HTMLElement.prototype.getBoundingClientRect = () => ({top:50,left:0,width:400,height:200,bottom:250});
        window.Monoleaf.command({type:'afterPrint'});
        mount();
        assert.equal(scrolls.at(-1),170);
    } finally { window.HTMLElement.prototype.getBoundingClientRect = original; window.scrollTo = originalScroll; }
    await new Promise(resolve => setTimeout(resolve,300));
});


test('native palettes follow explicit appearance and system changes', () => {
    window.Monoleaf.command({type:'preferences',value:{palettes:{light:{heading1:'#123456'},dark:{heading1:'#abcdef'}}}});
    window.Monoleaf.command({type:'appearance',mode:'light'});
    assert.equal(document.documentElement.style.getPropertyValue('--palette-heading1'),'#123456');
    assert.equal(document.getElementById('monoleaf-syntax').getAttribute('href'),'highlight-light.css');
    window.Monoleaf.command({type:'appearance',mode:'dark'});
    assert.equal(document.documentElement.style.getPropertyValue('--palette-heading1'),'#abcdef');
    assert.equal(document.getElementById('monoleaf-syntax').getAttribute('href'),'highlight-dark.css');
    systemDark = false;
    window.Monoleaf.command({type:'appearance',mode:'system'});
    systemDark = true;
    for (const listener of appearanceListeners) { listener(); }
    assert.equal(document.documentElement.style.colorScheme,'dark');
    assert.equal(document.documentElement.style.getPropertyValue('--palette-heading1'),'#abcdef');
    systemDark = false;
    for (const listener of appearanceListeners) { listener(); }
    assert.equal(document.documentElement.style.colorScheme,'light');
});

test('an empty workspace clears stale document content and navigation', async () => {
    window.Monoleaf.command({type:'load',epoch:'before-workspace'});
    await new Promise(resolve => setTimeout(resolve,20));
    const worker = workers.at(-1);
    let terminated = false;
    worker.terminate = () => { terminated = true; };
    worker.onmessage({data:{type:'index',outline:[],links:[],blocks:[{id:'old',blockID:'old',estimate:80}]}});
    worker.onmessage({data:{type:'range',request:worker.sent.at(-1).request,start:0,blocks:[{id:'old',html:'<p>Old folder text</p>'}]}});
    window.Monoleaf.command({type:'clear',epoch:'empty-workspace'});
    assert.equal(document.querySelectorAll('.monoleaf-block').length,0);
    assert.equal(window.Monoleaf.metrics().blocks,0);
    assert.equal(terminated,true);
    worker.onmessage({data:{type:'index',outline:[],links:[],blocks:[{id:'late',blockID:'late',estimate:80}]}});
    assert.equal(window.Monoleaf.metrics().blocks,0);
    await new Promise(resolve => setTimeout(resolve,300));
});


test('a cancelled print reply cannot replace the reading document',async()=>{
    window.Monoleaf.command({type:'load',epoch:'cancelled-print'});
    await new Promise(resolve=>setTimeout(resolve,20));
    const worker=workers.at(-1);
    const block={id:'reading',blockID:'reading',estimate:80,html:'<p>Reading document.</p>'};
    worker.onmessage({data:{type:'index',outline:[],links:[],blocks:[block]}});
    worker.onmessage({data:{type:'range',request:worker.sent.at(-1).request,start:0,blocks:[block]}});
    window.Monoleaf.command({type:'print'});
    const printID=worker.sent.at(-1).printID;
    window.Monoleaf.command({type:'afterPrint'});
    const readyBefore=messages.filter(x=>x.type==='printReady').length;
    worker.onmessage({data:{type:'print-page',printID,start:0,blocks:[{html:'<p>Stale print.</p>'}]}});
    await new Promise(resolve=>setTimeout(resolve,20));
    assert.equal(document.getElementById('monoleaf-document').textContent.includes('Stale print.'),false);
    assert.equal(messages.filter(x=>x.type==='printReady').length,readyBefore);
});

test('table buttons request the complete grid and ignore replies after document replacement',async()=>{
    window.Monoleaf.command({type:'load',epoch:'table-actions'});
    await new Promise(resolve=>setTimeout(resolve,20));
    const worker=workers.at(-1);
    const block={id:'table',blockID:'block-0',estimate:80,
        html:'<table data-table-key="full-grid"><thead><tr><th>A</th></tr></thead><tbody><tr><td>Visible</td></tr></tbody></table>'};
    worker.onmessage({data:{type:'index',outline:[],links:[],blocks:[block]}});
    worker.onmessage({data:{type:'range',request:worker.sent.at(-1).request,start:0,blocks:[block]}});
    await new Promise(resolve=>setTimeout(resolve,20));
    document.querySelector('[title="Copy entire table as CSV"]').click();
    const action=worker.sent.at(-1);
    assert.equal(action.tableKey,'full-grid');
    worker.onmessage({data:{type:'table-copy',copyID:action.copyID,text:'A\nVisible\nUnloaded'}});
    assert.equal(messages.at(-1).text,'A\nVisible\nUnloaded');
    document.querySelector('[title="Copy entire table as CSV"]').click();
    const stale=worker.sent.at(-1);
    window.Monoleaf.command({type:'clear',epoch:'new-table-document'});
    const count=messages.filter(x=>x.type==='copyText').length;
    worker.onmessage({data:{type:'table-copy',copyID:stale.copyID,text:'Stale'}});
    assert.equal(messages.filter(x=>x.type==='copyText').length,count);
});

test('an old PNG completion cannot dismiss a newer artifact copy',async()=>{
    window.Monoleaf.command({type:'load',epoch:'png-ordering'});
    await new Promise(resolve=>setTimeout(resolve,20));
    const worker=workers.at(-1);
    const block={id:'equation',blockID:'block-0',estimate:80,html:'<p><span data-math="x"></span></p>'};
    worker.onmessage({data:{type:'index',outline:[],links:[],blocks:[block]}});
    worker.onmessage({data:{type:'range',request:worker.sent.at(-1).request,start:0,blocks:[block]}});
    await new Promise(resolve=>setTimeout(resolve,30));
    const button=document.querySelector('button[title*=PNG]');
    button.click();
    await new Promise(resolve=>setTimeout(resolve,100));
    const previous=messages.filter(x=>x.type==='copyPNG').at(-1);
    assert.ok(Number.isSafeInteger(previous.copyID));
    button.click();
    window.Monoleaf.command({type:'copyComplete',epoch:'png-ordering',copyID:previous.copyID});
    assert.ok(document.querySelector('.monoleaf-copy-overlay'));
    await new Promise(resolve=>setTimeout(resolve,100));
    const latest=messages.filter(x=>x.type==='copyPNG').at(-1);
    assert.ok(latest.copyID>previous.copyID);
    window.Monoleaf.command({type:'copyComplete',epoch:'png-ordering',copyID:latest.copyID});
    assert.equal(document.querySelector('.monoleaf-copy-overlay'),null);
});


function resolveCurrentAnnotations(worker)
{
    const request=worker.sent.filter(x=>x.type==='resolve-annotations').at(-1);
    worker.onmessage({data:{type:'annotations-resolved',annotationID:request.annotationID,
        annotations:request.annotations.map(note=>({...note,anchors:note.anchors.map(anchor=>({...anchor,resolvedBlockID:anchor.blockID,resolution:'unique'}))}))}});
}

test('annotation revisions reject old recovery results before decorating the current document',async()=>{
    window.Monoleaf.command({type:'load',epoch:'annotation-revisions'});
    await new Promise(resolve=>setTimeout(resolve,20));
    const worker=workers.at(-1);
    const block={id:'b',blockID:'b',estimate:80,html:'<p>Before chosen phrase after.</p>'};
    worker.onmessage({data:{type:'index',outline:[],links:[],blocks:[block]}});
    worker.onmessage({data:{type:'range',request:worker.sent.at(-1).request,start:0,blocks:[block]}});
    const annotations=[{id:'stale',anchors:[{blockID:'b',quote:'chosen phrase',prefix:'Before ',suffix:' after.'}]}];
    window.Monoleaf.command({type:'annotations',value:annotations});
    const previous=worker.sent.at(-1);
    assert.equal(previous.type,'resolve-annotations');
    assert.equal(document.querySelector('mark'),null);
    window.Monoleaf.command({type:'annotations',value:[]});
    worker.onmessage({data:{type:'annotations-resolved',annotationID:previous.annotationID,
        annotations:annotations.map(note=>({...note,anchors:note.anchors.map(anchor=>({...anchor,resolvedBlockID:'b'}))}))}});
    assert.equal(document.querySelector('mark'),null);
});

test('measurement metadata identifies the current document and clears on replacement',async()=>{
    window.Monoleaf.command({type:'load',epoch:'profile-metrics'});
    await new Promise(resolve=>setTimeout(resolve,20));
    const worker=workers.at(-1);
    worker.onmessage({data:{type:'index',duration:123.5,sourceBytes:1048576,outline:[],links:[],blocks:[]}});
    assert.equal(window.Monoleaf.metrics().indexMilliseconds,123.5);
    assert.equal(window.Monoleaf.metrics().sourceBytes,1048576);
    assert.equal(window.Monoleaf.metrics().indexed,true);
    window.Monoleaf.command({type:'load',epoch:'next-profile'});
    assert.equal(window.Monoleaf.metrics().sourceBytes,0);
    assert.equal(window.Monoleaf.metrics().indexed,false);
    await new Promise(resolve=>setTimeout(resolve,20));
});


test('live system contrast changes apply enhanced colors and preserve the document epoch', () => {
    window.Monoleaf.command({type:'appearance',mode:'light'});
    window.Monoleaf.command({type:'preferences',value:{palettes:{light:{heading1:'#123456'},lightIncreasedContrast:{heading1:'#000000'}}}});
    const worker = workers.at(-1);
    systemIncreasedContrast = true;
    for (const listener of contrastListeners) { listener(); }
    assert.equal(document.documentElement.style.getPropertyValue('--palette-heading1'),'#000000');
    assert.equal(document.body.classList.contains('monoleaf-enhanced-contrast'), true);
    assert.equal(workers.at(-1), worker);
    systemIncreasedContrast = false;
    for (const listener of contrastListeners) { listener(); }
    assert.equal(document.documentElement.style.getPropertyValue('--palette-heading1'),'#123456');
});

test('explicit jumps capture the departure position and restoration adds no navigation stop', async () => {
    window.Monoleaf.command({ type: 'load', epoch: 'unified-navigation' });
    await new Promise(resolve => setTimeout(resolve, 20));
    const worker = workers.at(-1);
    const blocks = [
        { id: 'origin', blockID: 'origin', estimate: 80, html: '<p>Origin.</p>' },
        { id: 'destination', blockID: 'destination', estimate: 80, html: '<h2 id="target">Destination</h2>' }
    ];
    worker.onmessage({ data: { type: 'index', outline: [{ id: 'target', blockID: 'destination' }], links: [], blocks } });
    worker.onmessage({ data: { type: 'range', request: worker.sent.findLast(value => value.type === 'range').request, start: 0, blocks } });
    document.getElementById('origin').getBoundingClientRect = () => ({ top: -37, bottom: 43, height: 80 });
    const before = messages.length;
    window.Monoleaf.command({ type: 'jump', id: 'target' });
    const visit = messages.slice(before).find(value => value.type === 'navigationJump');
    assert.equal(visit?.from.anchor, 'origin');
    assert.equal(visit?.from.offset, 37);
    assert.equal(visit?.target.anchor, 'target');
    const count = messages.filter(value => value.type === 'navigationJump').length;
    window.Monoleaf.command({ type: 'restorePosition', value: { anchor: 'origin', offset: 37, zoom: 1, progress: 0 } });
    assert.equal(window.Monoleaf.readingPosition().anchor, 'origin');
    assert.equal(messages.filter(value => value.type === 'navigationJump').length, count);
});

test('document link clicks include an immediate departure snapshot', async () => {
    window.Monoleaf.command({ type: 'load', epoch: 'link-departure' });
    await new Promise(resolve => setTimeout(resolve, 20));
    const worker = workers.at(-1);
    const blocks = [{ id: 'link-origin', blockID: 'link-origin', estimate: 80,
        html: '<p><a href="next.md#chapter">Next</a></p>' }];
    worker.onmessage({ data: { type: 'index', outline: [], links: [], blocks } });
    worker.onmessage({ data: { type: 'range', request: worker.sent.findLast(value => value.type === 'range').request, start: 0, blocks } });
    document.getElementById('link-origin').getBoundingClientRect = () => ({ top: -29, bottom: 51, height: 80 });
    document.querySelector('#link-origin a').dispatchEvent(new window.MouseEvent('click', { bubbles: true, cancelable: true }));
    const visit = messages.findLast(value => value.type === 'navigate');
    assert.equal(visit?.position?.anchor, 'link-origin');
    assert.equal(visit?.position?.offset, 29);
});


test('rendered previews reject stale replies, sanitize HTML, resolve nested links and retain document metrics', async () =>
{
    window.Monoleaf.command({ type: 'load', epoch: 'preview-render' });
    await new Promise(resolve => setTimeout(resolve, 20));
    const worker = workers.at(-1);
    worker.onmessage({ data: { type: 'index', outline: [], links: [], blocks: [{ id: 'preview-origin', estimate: 80 }] } });
    worker.onmessage({ data: { type: 'range', request: worker.sent.at(-1).request, start: 0,
        blocks: [{ id: 'preview-origin', html: '<p><a title="Open next" href="next.md">Next</a><a href="other.md">Other</a></p>' }] } });
    const links = [...document.querySelectorAll('#monoleaf-document a')];
    const hover = anchor => anchor.dispatchEvent(new window.MouseEvent('pointerover', { bubbles: true }));
    hover(links[0]);
    const first = messages.at(-1).previewID;
    assert.equal(links[0].hasAttribute('title'), false);
    hover(links[1]); hover(links[0]);
    const current = messages.at(-1).previewID;
    assert.ok(current > first);
    window.Monoleaf.command({ type: 'preview', href: 'next.md', previewID: first, markdown: '# Stale' });
    assert.notEqual(worker.sent.at(-1).type, 'preview');
    window.Monoleaf.command({ type: 'preview', href: 'next.md', previewID: current, markdown: '# Heading',
        baseURL: 'file:///workspace/sub/next.md' });
    assert.equal(worker.sent.at(-1).type, 'preview');
    const before = window.Monoleaf.metrics();
    worker.onmessage({ data: { type: 'preview-rendered', href: 'next.md', previewID: current,
        html: '<h1 id="preview-origin">Heading</h1><p><strong>Bold</strong></p><a href="nested.md">Nested</a><script>evil()</script>' } });
    await new Promise(resolve => setTimeout(resolve, 10));
    const content = document.getElementById('monoleaf-preview-text');
    assert.equal(content.querySelector('strong').textContent, 'Bold');
    assert.equal(content.querySelector('script'), null);
    assert.equal(content.querySelector('[id]'), null);
    assert.equal(content.querySelector('a').getAttribute('href'), 'file:///workspace/sub/nested.md');
    assert.equal(content.querySelector('a').dataset.newTab, 'true');
    assert.deepEqual(window.Monoleaf.metrics(), before);
    content.focus();
    content.dispatchEvent(new window.KeyboardEvent('keydown', { bubbles: true, cancelable: true, metaKey: true, key: 'a' }));
    assert.equal(window.getSelection().toString(), content.textContent);
    const nativeCopy = new window.Event('copy', { bubbles: true, cancelable: true });
    content.dispatchEvent(nativeCopy);
    assert.equal(nativeCopy.defaultPrevented, false);
    window.getSelection().removeAllRanges();
    const handle = document.getElementById('monoleaf-preview-resize');
    handle.focus();
    const count = messages.filter(item => item.type === 'previewSize').length;
    handle.dispatchEvent(new window.KeyboardEvent('keydown', { key: 'ArrowRight', bubbles: true, cancelable: true }));
    assert.equal(messages.filter(item => item.type === 'previewSize').length, count + 1);
    assert.equal(messages.at(-1).width, 500);
    window.dispatchEvent(new window.Event('resize'));
    assert.equal(messages.filter(item => item.type === 'previewSize').length, count + 1);
    content.dispatchEvent(new window.Event('scroll', { bubbles: false }));
    assert.equal(document.getElementById('monoleaf-preview').hidden, false);
    document.dispatchEvent(new window.KeyboardEvent('keydown', { key: 'Escape', bubbles: true }));
    assert.equal(links[0].title, 'Open next');
    worker.onmessage({ data: { type: 'preview-rendered', href: 'next.md', previewID: current, html: '<h1>Late</h1>' } });
    assert.equal(content.querySelector('h1').textContent, 'Heading');
});

test('changing numbering refreshes the reader and Contents without reloading or accepting stale labels', async () =>
{
    window.Monoleaf.command({ type: 'preferences', value: {} });
    window.Monoleaf.command({ type: 'load', epoch: 'new-labels' });
    await new Promise(resolve => setTimeout(resolve, 20));
    const worker = workers.at(-1);
    const entry = { id: '3-name', kind: 'heading', blockID: 'block-0', title: '3. Name' };
    const blocks = [{ ...entry, html: '<h2 id="3-name">3. Name</h2>', estimate: 80 }];
    worker.onmessage({ data: { type: 'index', outline: [entry], links: [], blocks } });
    const mount = () => worker.onmessage({ data: { type: 'range', start: 0, request: worker.sent.at(-1).request, blocks } });
    mount();
    const options = { sections: { hide: true, inline: true }, showSectionNumbers: true };
    window.Monoleaf.command({ type: 'preferences', value: options });
    const { revision } = worker.sent.findLast(request => request.type === 'sections');
    const outline = [{ ...entry, title: 'Name', prefix: '3. ', sectionNumber: 'B' }];
    worker.onmessage({ data: { type: 'sections', revision, outline } });
    worker.onmessage({ data: { type: 'sections', revision: revision - 1, outline: [entry] } });
    mount();
    assert.equal(messages.findLast(message => message.type === 'sections').outline[0].title, 'Name');
    assert.equal(document.querySelector('.monoleaf-inline-number').textContent, 'B ');
    assert.equal(document.querySelector('h2 [hidden]').textContent, '3. ');
    assert.equal(document.getElementById('3-name').lastChild.data, 'Name');
    assert.equal(worker.sent.filter(message => message.type === 'load').length, 1);
    window.Monoleaf.command({ type: 'preferences', value: {} });
});
