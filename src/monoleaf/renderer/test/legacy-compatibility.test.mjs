// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: 1c7d8884-663c-4ebc-a81f-5ed44ea2074a
// COMPONENT: Previous reader metadata compatibility
// PURPOSE: Recognize both export generations and retain saved generated-object destinations.
import test from 'node:test';
import assert from 'node:assert/strict';
import { parseDocument } from '../src/parser.mjs';
import { compatibleDestination } from '../src/reader-destinations.mjs';

test('both names mark generated text without shifting author block identities', () => {
    for (const name of ['monomark', 'monoleaf'])
    {
        const parsed = parseDocument(`# Author\n\nBefore.\n<!-- ${name}:inline:notes:start -->\n` +
            `Generated note.\n<!-- ${name}:inline:notes:end -->\n\nAfter.`);
        assert.equal(parsed.blocks.filter(block => block.generated).length, 1);
        assert.deepEqual(parsed.blocks.filter(block => !block.generated).map(block => block.blockID),
            ['block-0', 'block-1', 'block-2']);
    }
});

test('a previously saved object target resolves to its canonical outline destination', () => {
    const metadata = [{ id: 'block-1', blockID: 'block-1' }];
    const outline = [{ id: 'monoleaf-table-1', blockID: 'block-1' }];
    assert.equal(compatibleDestination('monomark-table-1', metadata, outline), 'monoleaf-table-1');
});

test('an author target that uses the old prefix keeps priority over a generated alias', () => {
    const metadata = [{ id: 'monomark-table-1', blockID: 'block-1' }];
    const outline = [{ id: 'monoleaf-table-1', blockID: 'block-2' }];
    assert.equal(compatibleDestination('monomark-table-1', metadata, outline), 'monomark-table-1');
    assert.equal(compatibleDestination('unknown', metadata, outline), 'unknown');
});
