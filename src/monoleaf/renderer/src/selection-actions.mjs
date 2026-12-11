// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: 1801c3fb-ef70-4e06-9cfd-3d9223179cb0
// COMPONENT: Quick annotation actions
// PURPOSE: Keep native word/paragraph selection and expose explicit highlight or comment actions.

export function createSelectionActions(window, { emit })
{
    const document = window.document;
    const bar = document.getElementById('monoleaf-selection-actions');
    let anchors = [];
    let pressed;
    const reset = () => { anchors = []; pressed = null; bar.hidden = true; };
    const annotate = (focusComment = false) =>
    {
        if (!anchors.length) { return; }
        emit('quickAnnotation', { anchors, focusComment });
        reset();
        window.getSelection()?.removeAllRanges();
    };
    bar.addEventListener('mousedown', event => event.preventDefault());
    bar.addEventListener('pointerdown', event =>
    {
        const button = event.target.closest('button');
        if (!button || !anchors.length) { return; }
        pressed = { button, anchors, comment: button.id === 'monoleaf-comment-selection' };
        event.preventDefault();
    });
    bar.addEventListener('pointerup', event =>
    {
        if (!pressed) { return; }
        const action = pressed;
        pressed = null;
        if (event.target.closest('button') !== action.button) { return; }
        event.preventDefault();
        anchors = action.anchors;
        annotate(action.comment);
    });
    bar.addEventListener('pointercancel', reset);
    document.getElementById('monoleaf-highlight-selection').onclick = () => annotate(false);
    document.getElementById('monoleaf-comment-selection').onclick = () => annotate(true);
    document.addEventListener('keydown', event =>
    {
        if (!event.metaKey || !event.shiftKey || event.ctrlKey || event.altKey ||
            event.target.closest?.('input, textarea, [contenteditable="true"]')) { return; }
        const key = event.key.toLowerCase();
        if (!anchors.length || !['h', 'k'].includes(key)) { return; }
        event.preventDefault(); annotate(key === 'k');
    });
    return {
        reset, annotate,
        update(value)
        {
            if (pressed) { return; }
            anchors = value || [];
            bar.hidden = !anchors.length;
        }
    };
}
