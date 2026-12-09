// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: d7d4fbc0-3e0c-4ed9-bdbf-a4f470bcc178
// COMPONENT: Quick annotation action contracts
// PURPOSE: Preserve native selection gestures while exposing explicit highlight and comment actions.
import test from 'node:test';
import assert from 'node:assert/strict';
import { JSDOM } from 'jsdom';
import { createSelectionActions } from '../src/selection-actions.mjs';

function fixture()
{
    const window = new JSDOM('<p>Chosen words</p><aside id="monomark-selection-actions" hidden>' +
        '<button id="monomark-highlight-selection">Highlight</button>' +
        '<button id="monomark-comment-selection">Comment</button></aside>').window;
    const emitted = [];
    const actions = createSelectionActions(window, { emit: (type, value) => emitted.push({ type, ...value }) });
    return { window, actions, emitted, anchors: [{ blockID: 'one', quote: 'Chosen', start: 0 }] };
}

test('captured selections expose quick comments and reset prevents stale annotations', () => {
    const f = fixture();
    const bar = f.window.document.getElementById('monomark-selection-actions');
    f.actions.update(f.anchors);
    assert.equal(bar.hidden, false);
    f.window.document.getElementById('monomark-comment-selection').click();
    assert.deepEqual(f.emitted, [{ type: 'quickAnnotation', anchors: f.anchors, focusComment: true }]);
    assert.equal(bar.hidden, true);
    f.actions.update(f.anchors);
    f.actions.reset();
    f.actions.annotate(false);
    assert.equal(f.emitted.length, 1);
    f.window.close();
});

test('toolbar presses preserve native word selection until highlighting and Return remains untouched', () => {
    const f = fixture();
    const selection = f.window.getSelection();
    const range = f.window.document.createRange();
    range.selectNodeContents(f.window.document.querySelector('p'));
    selection.addRange(range);
    f.actions.update(f.anchors);
    const button = f.window.document.getElementById('monomark-highlight-selection');
    const down = new f.window.MouseEvent('mousedown', { bubbles: true, cancelable: true });
    button.dispatchEvent(down);
    assert.equal(down.defaultPrevented, true);
    assert.equal(selection.toString(), 'Chosen words');
    const enter = new f.window.KeyboardEvent('keydown', { key: 'Enter', bubbles: true, cancelable: true });
    f.window.document.dispatchEvent(enter);
    assert.equal(enter.defaultPrevented, false);
    button.click();
    assert.equal(f.emitted[0].focusComment, false);
    f.window.close();
});

test('Command-Shift-H highlights a selection but does not replace native text editing shortcuts', () => {
    const f = fixture();
    f.actions.update(f.anchors);
    f.window.document.dispatchEvent(new f.window.KeyboardEvent('keydown', { key: 'H', metaKey: true, shiftKey: true }));
    assert.equal(f.emitted.length, 1);
    const editor = f.window.document.createElement('textarea');
    f.window.document.body.append(editor);
    f.actions.update(f.anchors);
    editor.dispatchEvent(new f.window.KeyboardEvent('keydown', { key: 'H', metaKey: true, shiftKey: true, bubbles: true }));
    assert.equal(f.emitted.length, 1);
    f.window.close();
});

test('touch release uses the captured quotation even if native selection clears during the press', () => {
    const f = fixture();
    f.actions.update(f.anchors);
    const button = f.window.document.getElementById('monomark-comment-selection');
    button.dispatchEvent(new f.window.MouseEvent('pointerdown', { bubbles: true, cancelable: true }));
    f.actions.update([]);
    button.dispatchEvent(new f.window.MouseEvent('pointerup', { bubbles: true, cancelable: true }));
    assert.deepEqual(f.emitted, [{ type: 'quickAnnotation', anchors: f.anchors, focusComment: true }]);
    f.window.close();
});
