// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: 1f763d7c-dfa5-4848-b5eb-c958043ff142
// COMPONENT: Reading layout regression tests
// PURPOSE: Check local numbering against source identity, stored quotes and export locations.
import test from 'node:test';
import assert from 'node:assert/strict';
import { JSDOM } from 'jsdom';
import { parseDocument } from '../src/parser.mjs';
import { sectionOutline } from '../src/section-display.mjs';
import { decorateHeadings } from '../src/source-lines.mjs';
import { readableNodes } from '../src/document-selection.mjs';
import { captureSelection, renderAnnotations, resolveAnnotationLocations } from '../src/annotations.mjs';

const hide = { hide: true, detection: 'standard' };
const titles = (lines, options = hide) => sectionOutline(parseDocument(lines.join('\n\n')).outline, options)
    .map(entry => entry.title);

test('hide explicit labels while preserving the title, ambiguous prose and years', () =>
{
    const lines = ['# 2026 Report', '## 1. Setup', '### 1.2.3 Details', '## A.1 Scope', '## IV. Results',
        '## Section 3.2 — Security', '## § 4.1 Privacy', '## Chapter 05: Deployment', '## (a) Plan',
        '## Appendix B — References', '## 2026 Annual Report', '## 10 Ways', '## A Brief History', '## 3.14 and Pi'];
    assert.deepEqual(titles(lines), ['2026 Report', 'Setup', 'Details', 'Scope', 'Results', 'Security',
        'Privacy', 'Deployment', 'Plan', 'References', '2026 Annual Report', '10 Ways', 'A Brief History', '3.14 and Pi']);
});

test('sequence checks respect parents and custom templates are literal', () =>
{
    assert.deepEqual(titles(['## 1 Intro', '## 1.1 Terms', '## 1.2 More', '## 1.2.1 End']),
        ['Intro', 'Terms', 'More', 'End']);
    assert.deepEqual(titles(['## 1 Introduction', '### 1.1 Scope', '## 2 End', '### 2.1 More']),
        ['Introduction', 'Scope', 'End', 'More']);
    assert.deepEqual(titles(['## 1. First', '## 2. Second', '## IV. Topic'], { ...hide, detection: 'conservative' }),
        ['First', 'Second', 'IV. Topic']);
    assert.deepEqual(titles(['## [Part 2.4] Details', '## Topic 1. Setup'], {
        ...hide, detection: 'custom', patterns: '[Part {n}]'
    }), ['Details', 'Topic 1. Setup']);
    assert.deepEqual(titles(['## 1.', '## Appendix', '## Appendix A', '## A Brief History']),
        ['1.', 'Appendix', 'Appendix A', 'A Brief History']);
});

test('custom formats reset by hierarchy, preserve identities and separate appendices', () =>
{
    const source = '# Book\n\n## 3. Intro\n\n#### Scope\n\n##### End\n\n## More\n\n## Appendix A: Logs\n\n### Entry\n\n## Appendix B: Tests';
    const parsed = parseDocument(source);
    const before = structuredClone(parsed.outline);
    const levels = [{ style: 'A', suffix: '.' }, { style: 'I', parents: false, suffix: '.' },
        { style: '1', parents: false, prefix: '(', suffix: ')' }];
    const result = sectionOutline(parsed.outline, { ...hide, levels, appendix: 'A' });
    assert.deepEqual(result.map(item => item.sectionNumber), ['', 'A.', 'I.', '(1)', 'B.', 'Appendix A', 'A.1', 'Appendix B']);
    assert.deepEqual(result.map(item => item.id), before.map(item => item.id));
    assert.deepEqual(parsed.outline, before);
    assert.deepEqual(sectionOutline(parsed.outline, { levels: [{}] }).slice(1, 5).map(item => item.sectionNumber),
        ['', '3.1', '3.1.1', '4']);
});

test('hidden text keeps the original offsets, even in formatted headings, and generated labels stay out of quotes', () =>
{
    const source = '# Book\n\n## **3.2.1** Security Architecture';
    const parsed = parseDocument(source);
    const block = parsed.blocks[1];
    const entry = sectionOutline(parsed.outline, hide)[1];
    const window = new JSDOM('<main><section class="monoleaf-block">' + block.html + '</section></main>').window;
    const doc = window.document;
    const root = doc.querySelector('main');
    const section = doc.querySelector('section');
    section.dataset.anchor = block.id;
    section.dataset.sourceLine = '3';
    section.dataset.sourceEndLine = '3';
    section.dataset.section = block.section;
    const heading = doc.querySelector('h2');
    const saved = { id: 'original', anchors: [{ blockID: block.id, quote: '3.2.1', prefix: '', suffix: ' Security' }] };
    decorateHeadings(doc, section, new Map([[entry.id, entry]]), true, true);
    assert.equal(entry.title, 'Security Architecture');
    assert.equal(readableNodes(window, section).map(n => n.data).join(''), block.text);
    assert.equal(heading.querySelector('.monoleaf-inline-number').textContent.trim(), '1');
    const range = doc.createRange();
    range.selectNodeContents(heading.lastChild);
    window.getSelection().addRange(range);
    const [anchor] = captureSelection(window, root);
    assert.equal(anchor.start, 6);
    assert.equal(anchor.quote, 'Security Architecture');
    assert.deepEqual(renderAnnotations(window, root, [saved]).attached, ['original']);
    assert.ok(heading.querySelector('[hidden] mark'));
    assert.equal(resolveAnnotationLocations(window, root, [saved])[0].anchors[0].location.section, block.section);
    section.innerHTML = block.html;
    renderAnnotations(window, root, [saved]);
    assert.equal(section.querySelector('mark').textContent, '3.2.1');
    window.close();
});

test('a matching sequence needs the same notation and scope, including alphabetic C and D', () =>
{
    assert.deepEqual(titles(['## A Brief History', '## 2 Tasks', '## 2026 Annual Report']),
        ['A Brief History', '2 Tasks', '2026 Annual Report']);
    const options = { ...hide, detection: 'conservative' };
    assert.deepEqual(titles(['## A. One', '## B. Two', '## C. Three', '## D. Four'], options),
        ['One', 'Two', 'Three', 'Four']);
    assert.deepEqual(titles(['## I. One', '## II. Two', '## III. Three', '## IV. Four'], options),
        ['One', 'Two', 'Three', 'Four']);
    assert.deepEqual(titles(['## First', '### 1 Local', '## Second', '### 2 Local']), ['First', '1 Local', 'Second', '2 Local']);
});

test('appendix groups and explicit markers use a separate sequence and retain the main counter', () =>
{
    const raw = parseDocument('# Book\n\n## Intro\n\n## Appendices\n\n### Logs\n\n#### Notes\n\n### Tests\n\n## End');
    const result = sectionOutline(raw.outline, { ...hide, appendix: 'A', automatic: true });
    assert.deepEqual(result.map(entry => entry.sectionNumber), ['', '1', '', 'Appendix A', 'A.1', 'Appendix B', '2']);
    const list = parseDocument('## Appendix: Terms\n\n## Annex — Tables\n\n## References').outline;
    const displayed = sectionOutline(list, { appendix: 'I', appendixPrefix: 'Annex ', automatic: true });
    assert.deepEqual(displayed.map(entry => entry.sectionNumber), ['Annex I', 'Annex II', '1']);
    assert.deepEqual(displayed.map(entry => entry.title), ['Terms', 'Tables', 'References']);
    const disabled = sectionOutline(list, { appendix: 'off', automatic: true });
    assert.deepEqual(disabled.map(entry => entry.sectionNumber), ['1', '2', '3']);
    assert.equal(disabled[0].title, 'Appendix: Terms');
});

test('alpha rollover, Roman bounds and literal separators do not depend on a mounted viewport', () =>
{
    const headings = Array.from({ length: 27 }, (_, i) => '## Topic ' + i);
    const parsed = parseDocument([...headings, '### Subsection', '#### Detail'].join('\n\n'));
    const levels = [{ style: 'A' }, { style: 'i', separator: ' / ' }, { style: 'a', parents: false, suffix: ')' }];
    const result = sectionOutline(parsed.outline, { levels });
    assert.deepEqual(result.slice(-4).map(entry => entry.sectionNumber), ['Z', 'AA', 'AA / i', 'a)']);
    const roman = sectionOutline(parsed.outline, { levels: [{ style: 'I' }] });
    assert.deepEqual(roman.slice(8, 11).map(entry => entry.sectionNumber), ['IX', 'X', 'XI']);
});

test('titles and generated headings stay out of detection and counters in every mode', () =>
{
    const raw = parseDocument('# 1. Title\n\n## 1. Intro\n\n<!-- monoleaf:inline:notes:start -->\n\n' +
        '## 2. Notes\n\n<!-- monoleaf:inline:notes:end -->\n\n## 2. Last');
    const result = sectionOutline(raw.outline, { ...hide, levels: [{ style: 'A' }] });
    assert.deepEqual(result.map(entry => [entry.title, entry.sectionNumber]), [['1. Title', ''], ['Intro', 'A'], ['Last', 'B']]);
});
