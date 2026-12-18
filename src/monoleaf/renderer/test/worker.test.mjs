// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: 09c07559-eaa2-4620-a1af-3bb11294dc53
// COMPONENT: Offline worker contracts
// PURPOSE: Resolve export source locations without retaining or mounting the complete source DOM.
import test from 'node:test';
import assert from 'node:assert/strict';
const messages = [];
globalThis.self = { postMessage: message => messages.push(message) };
await import('../src/worker.mjs');

test('export requests return source-stamped blocks for the referenced anchors only', async () => {
    await self.onmessage({ data: { type: 'load', source: '# Title\n\nText.\n\n## Other\n\nMore.', sourceHash: 'a'.repeat(64) } });
    await self.onmessage({ data: { type: 'export-locations', exportID: 1, ids: ['title', 'block-1'] } });
    const result = messages.at(-1);
    assert.equal(result.type, 'export-locations');
    assert.equal(result.exportID, 1);
    assert.equal(result.blocks.length, 2);
    assert.match(result.sourceHash, /^[0-9a-f]{64}$/);
    assert.equal(result.sourceHash, 'a'.repeat(64));
    assert.equal(result.blocks[0].section, 'Title');
});

test('the worker still supports bounded viewport, full search, and print requests', async () => {
    await self.onmessage({ data: { type: 'range', start: 0, end: 1, request: 4 } });
    assert.equal(messages.at(-1).blocks.length, 1);
    await self.onmessage({ data: { type: 'find', query: 'More', request: 5 } });
    assert.deepEqual(messages.at(-1).matches, [3]);
    await self.onmessage({ data: { type: 'print', start: 0 } });
    assert.equal(messages.at(-1).type, 'print-page');
});

test('selection copy and anchors include blocks outside the mounted range', async () => {
    await self.onmessage({data:{type:'load',source:'First **paragraph**.\n\nMiddle paragraph.\n\nLast paragraph.'}});
    const range = {anchor:{index:0,offset:6},focus:{index:2,offset:4}};
    await self.onmessage({data:{type:'selection',selectionID:71,purpose:'copy',range}});
    assert.equal(messages.at(-1).type,'selection-result');
    assert.equal(messages.at(-1).text,'paragraph.\n\nMiddle paragraph.\n\nLast');
    await self.onmessage({data:{type:'selection',selectionID:72,purpose:'anchors',range}});
    assert.equal(messages.at(-1).anchors.length,3);
    assert.equal(messages.at(-1).selectionID,72);
});

test('table copy from a continuation returns the entire original grid',async()=>{
    const rows=Array.from({length:200},(_,index)=>`| ${index} | Value ${index} |`);
    await self.onmessage({data:{type:'load',source:'| Index | Value |\n|---|---|\n'+rows.join('\n')}});
    const index=messages.at(-1);
    assert.equal(index.tables,undefined);
    await self.onmessage({data:{type:'table-copy',tableKey:'monoleaf-table-1',format:'CSV',copyID:7}});
    assert.equal(messages.at(-1).type,'table-copy');
    assert.equal(messages.at(-1).text.split('\n').length,201);
    assert.ok(messages.at(-1).text.endsWith('199,Value 199'));
});


test('print responses preserve a generation token and reject an oversized DOM before transfer',async()=>{
    await self.onmessage({data:{type:'load',source:'Small paragraph.'}});
    await self.onmessage({data:{type:'print',start:0,printID:81}});
    assert.equal(messages.at(-1).printID,81);
    await self.onmessage({data:{type:'load',source:Array.from({length:5001},()=> 'Paragraph.').join('\n\n')}});
    await self.onmessage({data:{type:'print',start:0,printID:82}});
    assert.match(messages.at(-1).error,/5,000 blocks/);
    assert.equal(messages.at(-1).blocks,undefined);
});

test('full-index annotation recovery and export agree after block positions change',async()=>{
    await self.onmessage({data:{type:'load',source:'Inserted.\n\n## Reading section\n\nBefore chosen phrase after.'}});
    const annotations=[{id:'changed',anchors:[{blockID:'block-0',quote:'chosen phrase',prefix:'Before ',suffix:' after.',start:7}]}];
    await self.onmessage({data:{type:'resolve-annotations',annotationID:92,annotations}});
    assert.equal(messages.at(-1).annotations[0].anchors[0].resolvedBlockID,'block-2');
    await self.onmessage({data:{type:'export-locations',exportID:93,ids:['block-0'],annotations}});
    assert.equal(messages.at(-1).blocks[0].blockID,'block-2');
    assert.equal(messages.at(-1).blocks[0].section,'Reading section');
});

test('document replacement clears cached quote resolutions',async()=>{
    const annotations=[{id:'cached',anchors:[{blockID:'old',quote:'Unique quote.',prefix:'',suffix:''}]}];
    await self.onmessage({data:{type:'load',source:'Unique quote.'}});
    await self.onmessage({data:{type:'resolve-annotations',annotationID:94,annotations}});
    assert.equal(messages.at(-1).annotations[0].anchors[0].resolution,'unique');
    await self.onmessage({data:{type:'load',source:'Unique quote.\n\nUnique quote.'}});
    await self.onmessage({data:{type:'resolve-annotations',annotationID:95,annotations}});
    assert.equal(messages.at(-1).annotations[0].anchors[0].resolution,'ambiguous');
});


test('preview parsing returns correlated Markdown without replacing the current document index', async () =>
{
    await self.onmessage({ data: { type: 'load', source: '# Original\n\nReader text.', sourceHash: 'b'.repeat(64) } });
    await self.onmessage({ data: { type: 'preview', previewID: 55, href: 'next.md', source: '# Preview\n\n<!-- hidden -->\n**bold**' } });
    const reply = messages.at(-1);
    assert.equal(reply.type, 'preview-rendered'); assert.equal(reply.previewID, 55);
    assert.equal(reply.href, 'next.md'); assert.match(reply.html, /<strong>bold/);
    assert.doesNotMatch(reply.html, /hidden/);
    await self.onmessage({ data: { type: 'range', start: 0, end: 1, request: 56 } });
    assert.match(messages.at(-1).blocks[0].html, /Original/);
});


test('worker outline carries automatic section metadata independently of the enabled display setting', async () =>
{
    await self.onmessage({ data: { type: 'load', source: '# Book\n\n## Start\n\n### Details' } });
    const index = messages.at(-1);
    assert.deepEqual(index.outline.map(entry => entry.sectionNumber), ['', '1', '1.1']);
    assert.equal(index.outline[2].id, 'details');
    assert.equal(index.outline[2].parent, 'start');
});

test('live renumbering leaves original links, quotes and export blocks unchanged', async () =>
{
    const source = '# Book\n\n## 3.2.1 Security\n\nSee §3.2.1.\n\n## End';
    const send = async data => { await self.onmessage({ data }); return messages.at(-1); };
    const original = await send({ type: 'load', source, references: { implicitSectionLinks: true } });
    const id = original.outline[1].id;
    const range = { anchor: { index: 1, offset: 0 }, focus: { index: 1, offset: 14 } };
    const change = await send({ type: 'sections', sections: { hide: true, levels: [{ style: 'A' }] }, revision: 1 });
    assert.equal(change.outline[1].id, id);
    assert.equal(change.outline[1].title, 'Security');
    assert.equal(change.outline[1].sectionNumber, 'A');
    assert.equal((await send({ type: 'selection', purpose: 'copy', range })).text, 'Security');
    const selected = await send({ type: 'selection', purpose: 'anchors', range });
    assert.equal(selected.anchors[0].start, 6);
    assert.equal(selected.anchors[0].quote, 'Security');
    assert.equal(selected.anchors[0].prefix, '3.2.1 ');
    const exported = await send({ type: 'export-locations', exportID: 12, ids: [id] });
    assert.equal(exported.blocks[0].text, '3.2.1 Security');
    assert.equal(exported.blocks[0].section, 'Book › 3.2.1 Security');
    const restored = await send({ type: 'sections', sections: { hide: false }, revision: 2 });
    assert.equal(restored.outline[1].title, '3.2.1 Security');
    assert.equal((await send({ type: 'selection', purpose: 'copy', range })).text, '3.2.1 Security');
    const current = await send({ type: 'range', start: 2, end: 3 });
    assert.ok(current.blocks[0].html.includes('#' + id));
});
