// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: d3d40201-048b-4459-b09d-b6ace63ab118
// COMPONENT: Reading annotation DOM contracts
// PURPOSE: Verify quoted selections and conservative attachment across virtualized blocks.
import test from 'node:test';
import assert from 'node:assert/strict';
import { JSDOM } from 'jsdom';
import {
    captureSelection, renderAnnotations, resolveAnnotationLocations, scrollToAnnotation
} from '../src/annotations.mjs';
import { resolveAnnotations } from '../src/anchor-resolution.mjs';
import { indexDocument } from '../src/parser.mjs';

test('a saved list comment with a dropped space highlights and exports without changing the quotation', async () =>
{
    const { blocks } = indexDocument('- First **second** *third*');
    const window = fixture('<section class="monoleaf-block" id="block-0" data-source-line="1" ' +
        `data-source-end-line="1">${blocks[0].html}</section>`);
    const root = window.document.querySelector('main');
    const anchor = { quote: 'third', blockID: 'block-0', start: 12, prefix: 'First second', suffix: '',
        location: { line: 1, endLine: 1, section: '' } };
    const resolved = await resolveAnnotations(blocks, [{ id: 'old', anchors: [structuredClone(anchor)] }]);
    renderAnnotations(window, root, resolved);
    const exported = resolveAnnotationLocations(window, root, resolved)[0].anchors[0];
    assert.deepEqual([root.querySelector('em mark')?.textContent, exported.location, exported.prefix],
        ['third', anchor.location, anchor.prefix]);
    window.close();
});

test('three comments in one paragraph keep their own marks as earlier highlights split the text', async () =>
{
    const { blocks } = indexDocument('One two three.');
    const window = fixture(`<section class="monoleaf-block" id="block-0">${blocks[0].html}</section>`);
    const root = window.document.querySelector('main');
    const notes = [];
    for (const word of ['One', 'two', 'three'])
    {
        const node = root.querySelector('p').lastChild;
        const start = node.data.indexOf(word);
        window.getSelection().setBaseAndExtent(node, start, node, start + word.length);
        notes.push({ id: word, comment: word, anchors: captureSelection(window, root) });
        renderAnnotations(window, root, await resolveAnnotations(blocks, notes));
    }
    const marks = [...root.querySelectorAll('mark')].map(mark => [mark.title, mark.textContent]);
    assert.deepEqual(marks, [['One', 'One'], ['two', 'two'], ['three', 'three']]);
    window.close();
});

test('legacy list recovery needs one exact quote in the original list with matching context', async () =>
{
    const source = '- First\n  - Child\n  - **second**';
    const anchor = { quote: 'second', blockID: 'block-0', start: 11, prefix: 'First\nChild', suffix: '',
        location: { line: 1, endLine: 3, section: '' } };
    const results = [];
    for (const text of [source, source + '\n\nsecond', source.replace('First', 'Other'), '# Intro\n\n' + source])
    {
        const { blocks } = indexDocument(text);
        const [note] = await resolveAnnotations(blocks, [{ id: 'old', anchors: [anchor] }]);
        results.push(note.anchors[0].resolvedBlockID);
    }
    assert.deepEqual(results, ['block-0', null, null, null]);
});

for (const item of ['First **second** *third*', 'First\n  - **second**\n  - *third*'])
{
    test(`successive comments keep their marks in a list containing ${JSON.stringify(item)}`, async () =>
    {
        const { blocks } = indexDocument('Opening.\n\n- ' + item);
        const window = fixture(blocks.map(block =>
            `<section class="monoleaf-block" id="${block.blockID}">${block.html}</section>`).join(''));
        const root = window.document.querySelector('main');
        const notes = [];
        for (const selector of ['p', 'strong', 'em'])
        {
            window.getSelection().selectAllChildren(root.querySelector(selector));
            notes.push({ id: selector, comment: selector, anchors: captureSelection(window, root) });
            renderAnnotations(window, root, await resolveAnnotations(blocks, notes));
        }
        const marks = [...root.querySelectorAll('mark')].map(mark => [mark.title, mark.textContent]);
        assert.deepEqual(marks, [['p', 'Opening.'], ['strong', 'second'], ['em', 'third']]);
        window.close();
    });
}

test('checking a new comment does not report a missing quotation', () =>
{
    const window = fixture();
    const anchor = { quote: 'sentence', resolvedBlockID: null, resolution: 'pending' };
    const result = renderAnnotations(window, window.document, [{ id: 'new', anchors: [anchor] }]);
    assert.deepEqual(result.unresolved, []);
    window.close();
});

test('the inspector keeps all three comments attached when only the first passage is mounted', async () =>
{
    const { blocks } = indexDocument('First passage.\n\nSecond passage.\n\nThird passage.');
    const window = fixture('');
    const root = window.document.querySelector('main');
    const notes = [];
    const known = new Set(blocks.map(block => block.blockID));
    for (const block of blocks)
    {
        root.innerHTML = `<section class="monoleaf-block" id="${block.blockID}">${block.html}</section>`;
        window.getSelection().selectAllChildren(root.querySelector('p'));
        notes.push({ id: block.id, comment: 'Review', anchors: captureSelection(window, root) });
        renderAnnotations(window, root, await resolveAnnotations(blocks, notes), known);
    }
    root.innerHTML = `<section class="monoleaf-block" id="block-0">${blocks[0].html}</section>`;
    const restored = await resolveAnnotations(blocks, structuredClone(notes));
    const result = renderAnnotations(window, root, restored, known);
    assert.deepEqual(result.attached, notes.map(note => note.id));
    window.close();
});

test('annotation navigation centers the marked passage in the viewport', () => {
    const window = fixture('<mark data-annotation="center">A passage</mark>');
    window.innerHeight = 800;
    Object.defineProperty(window, 'scrollY', { value: 200 });
    window.document.querySelector('mark').getBoundingClientRect = () => ({ top: 1000, height: 40 });
    let destination;
    window.scrollTo = (_, y) => { destination = y; };
    assert.equal(scrollToAnnotation(window, window.document.querySelector('main'), 'center'), true);
    assert.equal(destination, 820);
    window.close();
});

test('export locations resolve legacy heading quotations without mounting a visible document', async () => {
    const window = fixture('<section class="monoleaf-block" id="block-0" data-anchor="heading" ' +
        'data-source-line="8" data-source-end-line="8" data-section="3. Queries"><h2>Heading</h2></section>');
    const notes = [{ id: 'legacy', anchors: [{ blockID: 'heading', quote: 'Heading\n', prefix: '', suffix: '' }] }];
    const result = resolveAnnotationLocations(window, window.document.querySelector('main'), notes);
    assert.deepEqual(result[0].anchors[0].location, { line: 8, endLine: 8, section: '3. Queries' });
    assert.equal(window.document.querySelector('mark'), null);
});

function fixture(html = '<section class="monoleaf-block" id="b"><p>Before a <em>chosen sentence</em> after.</p></section>')
{
    return new JSDOM(`<main>${html}</main>`).window;
}

test('heading selections omit formatting whitespace from the following table', () => {
    const window = fixture('<section class="monoleaf-block" id="heading"><h2>Three forms</h2>\n</section>' +
        '<section class="monoleaf-block" id="table"><table>\n<thead>\n<tr><th>Form</th></tr>\n</thead></table></section>');
    const range = window.document.createRange();
    range.setStart(window.document.querySelector('h2').firstChild, 0);
    range.setEnd(window.document.querySelector('thead'), 1);
    window.getSelection().addRange(range);
    const anchors = captureSelection(window, window.document.querySelector('main'));
    assert.deepEqual(anchors.map(anchor => anchor.quote), ['Three forms']);
});

test('legacy whitespace anchors never create marks inside table structure', () => {
    const window = fixture('<section class="monoleaf-block" id="h"><h2>Heading</h2>\n</section>' +
        '<section class="monoleaf-block" id="t"><table>\n<thead>\n<tr><th>Form</th></tr>\n</thead></table></section>');
    const root = window.document.querySelector('main');
    const result = renderAnnotations(window, root, [{ id: 'legacy', anchors: [
        { blockID: 'h', quote: 'Heading\n', prefix: '', suffix: '' },
        { blockID: 't', quote: '\n\n', prefix: '', suffix: 'Form' }
    ] }]);
    assert.deepEqual(result.attached, ['legacy']);
    assert.equal(root.querySelector('h2 mark')?.textContent, 'Heading');
    assert.equal(root.querySelector('table > mark, thead > mark'), null);
});

test('a known block identity disambiguates matching text in an exported excerpt', () => {
    const window = fixture('<section class="monoleaf-block" id="original"><h2>Heading</h2></section>' +
        '<section class="monoleaf-block" id="export"><blockquote>Heading</blockquote></section>');
    const root = window.document.querySelector('main');
    renderAnnotations(window, root, [{ id: 'one', anchors: [
        { blockID: 'original', quote: 'Heading', prefix: '', suffix: '' }
    ] }]);
    assert.equal(root.querySelector('#original mark')?.textContent, 'Heading');
    assert.equal(root.querySelector('#export mark'), null);
});

test('an exported excerpt cannot steal an annotation from a known offscreen block', () => {
    const window = fixture('<section class="monoleaf-block" id="export"><blockquote>Heading</blockquote></section>');
    const result = renderAnnotations(window, window.document.querySelector('main'), [{ id: 'one', anchors: [
        { blockID: 'original', quote: 'Heading', prefix: '', suffix: '' }
    ] }], new Set(['original', 'export']));
    assert.deepEqual(result.unresolved, ['one']);
    assert.equal(window.document.querySelector('mark'), null);
});

test('selection captures inline fragments and quote context without changing source', () => {
    const window = fixture();
    const node = window.document.querySelector('em').firstChild;
    const range = window.document.createRange();
    range.selectNodeContents(node);
    window.getSelection().addRange(range);
    const anchors = captureSelection(window, window.document.querySelector('main'));
    assert.deepEqual(anchors, [{ blockID: 'b', quote: 'chosen sentence', prefix: 'Before a ', suffix: ' after.', start: 9 }]);
});

test('highlights survive remounting and removal without damaging inline markup', () => {
    const window = fixture();
    const root = window.document.querySelector('main');
    const mark = { id: 'one', color: 'green', anchors: [{ blockID: 'b', quote: 'chosen sentence', prefix: 'Before a ', suffix: ' after.', start: 9 }] };
    renderAnnotations(window, root, [mark]);
    renderAnnotations(window, root, [mark]);
    assert.equal(root.querySelectorAll('mark').length, 1);
    assert.equal(root.querySelector('mark').textContent, 'chosen sentence');
    assert.equal(root.querySelector('mark').dataset.annotation, 'one');
    renderAnnotations(window, root, []);
    assert.equal(root.querySelector('em').textContent, 'chosen sentence');
    assert.equal(root.querySelector('mark'), null);
});

test('ambiguous or deleted quotations remain unattached', () => {
    const window = fixture('<section class="monoleaf-block" id="b"><p>Same quote. Same quote.</p></section>');
    const root = window.document.querySelector('main');
    const mark = { id: 'one', color: 'pink', anchors: [{ blockID: 'old', quote: 'Same quote', prefix: '', suffix: '', start: 0 }] };
    const result = renderAnnotations(window, root, [mark]);
    assert.deepEqual(result.unresolved, ['one']);
    assert.equal(root.querySelector('mark'), null);
});

test('multi-block selection excludes artifact controls', () => {
    const window = fixture('<section class="monoleaf-block" id="a"><p>First</p><div class="monoleaf-artifact-actions">Copy</div></section><section class="monoleaf-block" id="b"><p>Second</p></section>');
    const root = window.document.querySelector('main');
    const range = window.document.createRange();
    range.setStart(root.querySelector('p').firstChild, 0);
    range.setEnd(root.querySelectorAll('p')[1].firstChild, 6);
    window.getSelection().addRange(range);
    assert.deepEqual(captureSelection(window, root).map(anchor => anchor.quote), ['First', 'Second']);
});

test('changed block identifiers use unique quote context and deleted text stays unresolved', () => {
    const window = fixture();
    const root = window.document.querySelector('main');
    const mark = { id: 'one', color: 'blue', anchors: [{ blockID: 'old', quote: 'chosen sentence', prefix: 'Before a ', suffix: ' after.', start: 0 }] };
    assert.deepEqual(renderAnnotations(window, root, [mark]).attached, ['one']);
    root.querySelector('em').textContent = 'a different sentence';
    assert.deepEqual(renderAnnotations(window, root, [mark]).unresolved, ['one']);
});

test('a stale preferred offset never resolves two identical quote contexts', () => {
    const window = fixture('<section class="monoleaf-block" id="b">SameSame</section>');
    const mark = { id: 'one', color: 'pink', anchors: [{ blockID: 'b', quote: 'Same', prefix: '', suffix: '', start: 0 }] };
    assert.deepEqual(renderAnnotations(window, window.document.querySelector('main'), [mark]).unresolved, ['one']);
});

test('annotation navigation scrolls to the marked line within a block', async () => {
    const { scrollToAnnotation } = await import('../src/annotations.mjs');
    const window = fixture();
    let position;
    window.scrollTo = (x, y) => { position = y; };
    window.HTMLElement.prototype.getBoundingClientRect = () => ({ top: 600, height: 20 });
    const root = window.document.querySelector('main');
    const mark = { id: 'one', color: 'blue', anchors: [{ blockID: 'b', quote: 'chosen sentence', prefix: 'Before a ', suffix: ' after.', start: 9 }] };
    renderAnnotations(window, root, [mark]);
    assert.equal(scrollToAnnotation(window, root, 'one'), true);
    assert.ok(position > 0 && position < 600);
    assert.equal(scrollToAnnotation(window, root, 'missing'), false);
});


test('global ambiguity cannot fall back to a unique visible duplicate',()=>{
    const window=fixture('<section class="monoleaf-block" id="b">Before chosen phrase after.</section>');
    const note={id:'ambiguous',anchors:[{blockID:'old',resolvedBlockID:null,quote:'chosen phrase',prefix:'Before ',suffix:' after.'}]};
    assert.deepEqual(renderAnnotations(window,window.document.querySelector('main'),[note]).unresolved,['ambiguous']);
    assert.equal(window.document.querySelector('mark'),null);
});

test('globally resolved multi-block annotations decorate their visible subset',()=>{
    const window=fixture('<section class="monoleaf-block" id="visible">Visible quote.</section>');
    const note={id:'spanning',anchors:[
        {blockID:'old-a',resolvedBlockID:'visible',quote:'Visible quote.',prefix:'',suffix:''},
        {blockID:'old-b',resolvedBlockID:'unloaded',quote:'Unloaded quote.',prefix:'',suffix:''}]};
    assert.deepEqual(renderAnnotations(window,window.document.querySelector('main'),[note],new Set(['visible','unloaded'])).attached,['spanning']);
});
