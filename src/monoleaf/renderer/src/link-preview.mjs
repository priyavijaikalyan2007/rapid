// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: 2154c032-6043-4149-955d-28ed4183d23d
// COMPONENT: Local Markdown previews
// PURPOSE: Render bounded local content and preserve preferred preview dimensions.
import { sanitizeDocument } from './sanitizer.mjs';
import { enhancePreview } from './rich-content.mjs';

/** Fitting changes only the displayed frame, never the user's requested dimensions. */
export function previewFrame(size, anchor, viewportWidth, viewportHeight)
{
    const width = Math.min(size.width, Math.max(1, viewportWidth - 16));
    const height = Math.min(size.height, Math.max(1, viewportHeight - 16));
    const left = Math.max(8, Math.min(anchor.left, viewportWidth - width - 8));
    const below = anchor.bottom + 6;
    const top = Math.max(8, Math.min(below + height <= viewportHeight - 8 ? below : anchor.top - height - 6,
        viewportHeight - height - 8));
    return { left, top, width, height };
}

export class LinkPreview
{
    preferences = {};
    size = { width: 480, height: 360 };
    drag = null;

    constructor(window, element, resized)
    {
        Object.assign(this, { window, element, resized });
        this.content = element.querySelector('#monoleaf-preview-text');
        this.handle = element.querySelector('#monoleaf-preview-resize');
        this.handle.addEventListener('pointerdown', event => this.beginResize(event));
        this.handle.addEventListener('pointermove', event => this.moveResize(event));
        this.handle.addEventListener('pointerup', event => this.endResize(event));
        this.handle.addEventListener('pointercancel', () => { this.drag = null; });
        this.handle.addEventListener('keydown', event => this.keyResize(event));
        window.addEventListener('resize', () => this.fit());
    }

    configure(value = {})
    {
        this.preferences = value;
        const remembered = value.rememberLastSize !== false;
        const dimension = (last, fallback, minimum, maximum, standard) =>
            Math.min(maximum, Math.max(minimum, Number(remembered && last || fallback) || standard));
        this.size = { width: dimension(value.lastWidth, value.width, 240, 1200, 480),
            height: dimension(value.lastHeight, value.height, 180, 1000, 360) };
        this.fit();
    }

    show(anchor)
    {
        this.anchor = anchor;
        this.origin = null;
        this.content.scrollTop = 0;
        this.content.scrollLeft = 0;
        this.fit();
    }

    fit()
    {
        if (this.element.hidden || !this.anchor) { return; }
        const bodyZoom = Number(this.window.document.body.style.zoom) || 1;
        this.element.style.zoom = String(1 / bodyZoom);
        const frame = previewFrame(this.size, this.anchor.getBoundingClientRect(), this.window.innerWidth, this.window.innerHeight);
        if (this.origin)
        {
            frame.left = Math.max(8, Math.min(this.origin.left, this.window.innerWidth - frame.width - 8));
            frame.top = Math.max(8, Math.min(this.origin.top, this.window.innerHeight - frame.height - 8));
        }
        for (const key of ['left', 'top', 'width', 'height']) { this.element.style[key] = `${frame[key]}px`; }
        this.handle.setAttribute('aria-label', `Resize link preview, ${Math.round(frame.width)} by ${Math.round(frame.height)} points`);
    }

    async render(html, baseURL)
    {
        // Every worker reply crosses the same sanitizer boundary as document content.
        this.content.innerHTML = sanitizeDocument(this.window, html);
        for (const element of this.content.querySelectorAll('[id]')) { element.removeAttribute('id'); }
        for (const anchor of this.content.querySelectorAll('a[href]'))
        {
            try { anchor.href = new URL(anchor.getAttribute('href'), baseURL).href; }
            catch { anchor.removeAttribute('href'); }
            anchor.dataset.newTab = 'true';
        }
        await enhancePreview(this.content);
        if (!this.content.textContent.trim()) { this.content.textContent = 'No visible text in this preamble.'; }
    }

    beginResize(event)
    {
        if (event.button !== 0) { return; }
        event.preventDefault();
        const rect = this.element.getBoundingClientRect();
        this.drag = { x: event.clientX, y: event.clientY, width: rect.width, height: rect.height };
        this.handle.setPointerCapture(event.pointerId);
    }

    moveResize(event)
    {
        if (!this.drag) { return; }
        this.resize(this.drag.width + event.clientX - this.drag.x, this.drag.height + event.clientY - this.drag.y);
    }

    endResize(event)
    {
        if (!this.drag) { return; }
        this.moveResize(event);
        this.drag = null;
        this.resized(this.size);
    }

    resize(width, height)
    {
        this.origin ??= { left: Number.parseFloat(this.element.style.left) || 8,
            top: Number.parseFloat(this.element.style.top) || 8 };
        this.size = { width: Math.max(240, Math.min(1200, width)), height: Math.max(180, Math.min(1000, height)) };
        this.fit();
    }

    keyResize(event)
    {
        const directions = { ArrowLeft: [-20, 0], ArrowRight: [20, 0], ArrowUp: [0, -20], ArrowDown: [0, 20] };
        const delta = directions[event.key];
        if (!delta) { return; }
        event.preventDefault(); event.stopPropagation();
        this.resize(this.size.width + delta[0], this.size.height + delta[1]);
        this.resized(this.size);
    }
}
