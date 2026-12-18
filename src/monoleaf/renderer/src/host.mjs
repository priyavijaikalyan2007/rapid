// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// Repository: rapid
// File GUID: eabec97c-c69a-4d66-810f-2c974f901316
// Created: 2026
// COMPONENT: Monoleaf renderer
// PURPOSE: Host virtualized Markdown, deferred rendering, local previews, and a narrow native bridge.
// RELATES: worker.mjs, ReaderWebView.swift
// FLOW: Validated command -> bounded view update -> native event.

import { LinkPreview } from './link-preview.mjs';
import { applyExportAppearance } from './export-appearance.mjs';
import { compatibleDestination } from './reader-destinations.mjs';
import { printNodeLimit } from './print-budget.mjs';
import { windowRange } from './viewport.mjs';
import { sanitizeDocument } from './sanitizer.mjs';
import { imageBounds, waitForCopyImages } from './artifacts.mjs';
import { renderAnnotations, scrollToAnnotation, resolveAnnotationLocations } from './annotations.mjs';
import { cssFontFamily } from './typography.mjs';
import { paperGeometry, layoutBlocks, pageAt, reconcileViewport, updateViewportSpacers } from './page-layout.mjs';
import { enhanceContent, refreshImages } from './rich-content.mjs';
import { applyPalette } from './palette.mjs';
import { applyTableAppearance, applyCharacterSpacing } from './table-appearance.mjs';
import { decorateSourceLine, decorateHeadings } from './source-lines.mjs';
import { createDocumentSelection } from './selection-controller.mjs';
import { createSelectionActions } from './selection-actions.mjs';

const viewport = document.getElementById('monoleaf-document');
const stage = document.getElementById('monoleaf-stage');
const status = document.getElementById('monoleaf-status');
const popover = document.getElementById('monoleaf-preview');
let worker;
let metadata = [];
let knownBlockIDs = new Set();
let sourceLines = 0;
let sectionDigits = 0;
let sectionEntries = new Map();
let sectionRevision = 0;
let indexed = false;
let indexMilliseconds = 0;
let indexSourceBytes = 0;
let offsets = [];
let heights = [];
let outline = [];
let request = 0;
let activeRange = '';
let pendingAnchor;
let anchorTimer;
// A native sheet/tab transition can settle after the first rendered animation frames.
const anchorSettleMilliseconds = 500;
let readingAnchor;
let zoom = 1;
let displayScale = 1;
let matches = [];
let matchIndex = -1;
let resourceRevision = 0;
let currentLink = '';
let previewID = 0;
let previewBaseURL = '';
let previewTitle = null;
const linkPreview = new LinkPreview(window, popover, size => emit('previewSize', size));
let previewAnchor;
let previewDismissTimer;
let previewByPointer = false;
let currentLinkNewTab = false;
let pointerFocus = false;
let scrollFrame = false;
let positionTimer;
let preferences = {};
let printing = false;
let printAnchor;
let printBlocks = [];
let printSequence = 0;
let printID = 0;
let epoch = '';
let loadSequence = 0;
let paper = paperGeometry();
let paged = false;
let plan = layoutBlocks([], paper, false);
let measureQueued = false;
let renderedEpoch = '';
let copyOverlay;
let pngCopySequence = 0;
let appearance = 'system';
let annotations = [];
let annotationID = 0;
let selectionTimer;
let pendingAnnotation;
let exportSequence = 0;
const pendingExports = new Map();
let mountSequence = 0;
let rebuildViewport = true;
let mountedRange = { start: 0, end: 0 };
let tableCopySequence = 0;
let tableCopyID = 0;
const documentSelection = createDocumentSelection(window, viewport,
    { blocks: () => metadata, send: message => worker?.postMessage(message), emit });
const selectionActions = createSelectionActions(window, { emit });

function cancelExports()
{
    for (const entry of pendingExports.values())
    {
        clearTimeout(entry.timer);
        entry.reject(new Error('The document changed during export. Try again.'));
    }
    pendingExports.clear();
}

function exportLocations(records)
{
    if (!worker || !indexed) { return Promise.reject(new Error('Refresh the document before exporting.')); }
    return new Promise((resolve, reject) =>
    {
        const exportID = ++exportSequence;
        const timer = setTimeout(() =>
        {
            pendingExports.delete(exportID);
            reject(new Error('The source locations could not be resolved in time. Refresh and try again.'));
        }, 10000);
        pendingExports.set(exportID, { resolve, reject, timer, records });
        worker.postMessage({ type: 'export-locations', exportID, annotations: records,
            ids: [...new Set(records.flatMap(annotation => annotation.anchors.map(anchor => anchor.blockID)))] });
    });
}

function finishExport(data)
{
    const pending = pendingExports.get(data.exportID);
    if (!pending) { return; }
    pendingExports.delete(data.exportID);
    clearTimeout(pending.timer);
    if (data.error) { pending.reject(new Error(data.error)); return; }
    const root = document.createElement('div');
    root.replaceChildren(...data.blocks.map((block, index) => makeBlock(block, index)));
    pending.resolve({ annotations: resolveAnnotationLocations(window, root, data.annotations || pending.records), sourceHash: data.sourceHash });
}

function requestAnnotationResolution()
{
    worker?.postMessage({ type: 'resolve-annotations', annotationID, annotations });
}

function decorateAnnotations()
{
    emit('annotationStatus', renderAnnotations(window, viewport, annotations, knownBlockIDs));
    if (pendingAnnotation && scrollToAnnotation(window, viewport, pendingAnnotation)) { pendingAnnotation = null; }
}

function emit(type, payload = {})
{
    if (type === 'selection') { selectionActions.update(payload.anchors); }
    window.webkit?.messageHandlers?.reader?.postMessage({ type, epoch, ...payload });
}

function rebuildOffsets()
{
    plan = layoutBlocks(heights, paper, paged);
    offsets = plan.offsets;
    return plan.totalHeight;
}

function requestRange(force = false)
{
    if (!metadata.length || printing) { return; }
    // An empty or partially mounted document clamps scrollY before the destination exists in the DOM.
    const destination = pendingAnchor ? destinationIndex(pendingAnchor.id) : -1;
    const top = destination >= 0 ? offsets[destination] : window.scrollY / displayScale;
    const range = windowRange(offsets, top, window.innerHeight / displayScale);
    const key = `${range.start}:${range.end}`;
    if (!force && key === activeRange) { return; }
    activeRange = key;
    worker.postMessage({ type: 'range', ...range, request: ++request });
}

function mount(message)
{
    if (message.request !== request || printing) { return; }
    const scrollAnchor = pendingAnchor ? null : visibleAnchor();
    documentSelection.beginMount();
    const mountedSequence = ++mountSequence;
    const added = reconcileViewport(document, viewport, message, plan, paper, makeBlock, !rebuildViewport);
    rebuildViewport = false;
    mountedRange = { start: message.start, end: message.start + message.blocks.length };
    updateStageBounds();
    renderedEpoch = epoch;
    const visible = [...viewport.querySelectorAll('.monoleaf-block')];
    const mountedEpoch = epoch;
    enhanceMounted(added, mountedEpoch, mountedSequence);
    rebuildOffsets();
    restoreAnchor(mountedEpoch, mountedSequence);
    alignAnchor(scrollAnchor);
    decorateAnnotations();
    documentSelection.afterChange();
    emit('visible', { mounted: visible.length });
    savePosition();
}

function enhanceMounted(visible, mountedEpoch, mountedSequence)
{
    // Measure after deferred content finishes, so incomplete math/diagrams cannot shrink a stable page.
    Promise.all(visible.map(enhance)).then(() =>
    {
        if (mountedEpoch === epoch && mountedSequence === mountSequence)
        { decorateAnnotations(); documentSelection.afterMount(); }
    });
}

function restoreAnchor(mountedEpoch, mountedSequence)
{
    const saved = pendingAnchor;
    if (!saved) { return; }
    alignAnchor(saved);
    // WebKit can deliver its native scroll update after the DOM range changes.
    requestAnimationFrame(() =>
    {
        if (mountedEpoch !== epoch || mountedSequence !== mountSequence || pendingAnchor !== saved) { return; }
        alignAnchor(saved);
        requestAnimationFrame(() =>
        {
            if (mountedEpoch !== epoch || mountedSequence !== mountSequence || pendingAnchor !== saved) { return; }
            alignAnchor(saved); releaseAnchorAfterTransition(saved);
        });
    });
}

function releaseAnchorAfterTransition(saved)
{
    clearTimeout(anchorTimer);
    anchorTimer = setTimeout(() =>
    {
        if (pendingAnchor !== saved) { return; }
        readingAnchor = saved; pendingAnchor = null; savePosition();
    }, anchorSettleMilliseconds);
}

function cancelPendingAnchor()
{
    clearTimeout(anchorTimer);
    pendingAnchor = null;
}

function alignAnchor(saved)
{
    const target = saved && document.getElementById(saved.id);
    if (!target) { return; }
    const delta = target.getBoundingClientRect().top + saved.offset;
    if (Math.abs(delta) > 0.5) { window.scrollTo(0, window.scrollY + delta); }
}

function makeBlock(block, index)
{
    const element = document.createElement('section');
    element.className = 'monoleaf-block';
    element.id = block.blockID || block.id;
    element.dataset.anchor = block.id;
    element.dataset.block = String(index);
    if (block.generated) { element.dataset.generated = 'true'; }
    if (Number.isInteger(block.line))
    {
        element.dataset.sourceLine = String(block.line + 1);
        element.dataset.sourceEndLine = String(block.endLine || block.line + 1);
        element.dataset.section = block.section || '';
    }
    if (block.html.length > 1024 * 1024)
    {
        element.dataset.generated = 'true';
        element.textContent = 'This block exceeds the 1 MiB rendered-object limit. Split the source block to view it.';
    }
    else { element.innerHTML = sanitizeDocument(window, block.html); }
    if (preferences.showLineNumbers)
    { decorateSourceLine(document, element, { ...block, line: block.displayLine ?? block.line }, sourceLines); }
    if ((preferences.showSectionNumbers || preferences.sections?.hide) && block.html.includes('<h'))
    {
        decorateHeadings(document, element, sectionEntries, preferences.showSectionNumbers, preferences.sections?.inline);
    }
    return element;
}

const enhance = element => enhanceContent(element, { measure, emit, copyPNG, copyTable, epoch, revision: resourceRevision });

function copyTable(tableKey, format)
{
    tableCopyID = ++tableCopySequence;
    worker?.postMessage({ type: 'table-copy', tableKey, format, copyID: tableCopyID });
}

async function copyPNG(element)
{
    const copyEpoch = epoch;
    const copyID = ++pngCopySequence;
    copyOverlay?.remove();
    const clone = element.cloneNode(true);
    clone.querySelectorAll('.monoleaf-artifact-actions').forEach(node => node.remove());
    copyOverlay = document.createElement('div');
    copyOverlay.className = 'monoleaf-copy-overlay';
    const width = Math.max(1, element.scrollWidth, element.getBoundingClientRect().width);
    clone.style.width = `${width}px`;
    clone.style.maxWidth = 'none';
    clone.style.overflow = 'visible';
    copyOverlay.append(clone);
    document.body.append(copyOverlay);
    const imagesReady = await waitForCopyImages(clone);
    await Promise.race([document.fonts.ready, new Promise(resolve => setTimeout(resolve, 500))]);
    if (copyEpoch !== epoch || !clone.isConnected) { return; }
    if (!imagesReady)
    {
        copyOverlay.remove();
        emit('status', { message: 'The image is not ready to copy. Wait for it to load, then try again.' });
        return;
    }
    const natural = clone.getBoundingClientRect();
    const bounds = imageBounds(natural.width, natural.height, window.innerWidth - 16, window.innerHeight - 16);
    clone.style.transformOrigin = '0 0';
    clone.style.transform = `scale(${bounds.scale})`;
    // Occluded WebKit windows may suspend animation frames. Native snapshotting supplies the final paint synchronization.
    setTimeout(() =>
    {
        if (copyEpoch !== epoch || !clone.isConnected) { return; }
        const rect = clone.getBoundingClientRect();
        emit('copyPNG', { copyID, x: rect.left, y: rect.top, width: bounds.width, height: bounds.height });
    }, 50);
}

function measure(element)
{
    if (!element.isConnected || printing) { return; }
    const index = Number(element.dataset.block);
    const height = Math.max(32, element.getBoundingClientRect().height / displayScale);
    if (Math.abs(heights[index] - height) < 1) { return; }
    heights[index] = height;
    if (measureQueued) { return; }
    measureQueued = true;
    queueMicrotask(() =>
    {
        measureQueued = false;
        const anchor = visibleAnchor();
        rebuildOffsets();
        updateViewportSpacers(viewport, mountedRange.start, mountedRange.end, plan);
        updateStageBounds();
        alignAnchor(anchor);
        if (paged) { requestRange(true); }
    });
}

function readingPosition()
{
    const anchor = pendingAnchor || visibleAnchor() || readingAnchor;
    return { epoch, anchor: anchor?.id || '', offset: anchor?.offset || 0, zoom,
        progress: window.scrollY / Math.max(1, document.documentElement.scrollHeight - window.innerHeight) };
}

function jump(id, offset = 0, record = true)
{
    id = compatibleDestination(id, metadata, outline);
    const resolved = destinationIndex(id);
    if (resolved < 0) { emit('status', { message: 'This document has no matching destination.' }); return; }
    if (record)
    {
        const from = readingPosition();
        emit('navigationJump', { from, target: { anchor: id, offset, zoom } });
    }
    clearTimeout(positionTimer);
    pendingAnchor = { id, offset };
    window.scrollTo(0, offsets[resolved] * displayScale);
    requestRange(true);
}

function destinationIndex(id)
{
    const index = metadata.findIndex(block => block.id === id || block.blockID === id);
    const object = outline.find(item => item.id === id);
    return index >= 0 ? index : metadata.findIndex(block => block.blockID === object?.blockID);
}

function navigateAnnotation(id)
{
    pendingAnnotation = id;
    if (scrollToAnnotation(window, viewport, id)) { pendingAnnotation = null; return; }
    const annotation = annotations.find(item => item.id === id);
    const anchor = annotation?.anchors[0];
    if (!anchor || anchor.resolution === 'pending') { return; }
    if (anchor.resolvedBlockID === null)
    {
        pendingAnnotation = null;
        emit('status', { message: anchor.resolution === 'ambiguous' ? 'This quotation has more than one matching location. The highlight remains in the sidebar.' :
            'The quotation no longer matches the document. The highlight remains in the sidebar.' });
        return;
    }
    if (anchor.resolvedBlockID) { jump(anchor.resolvedBlockID); return; }
    if (metadata.some(block => block.id === anchor.blockID || block.blockID === anchor.blockID)) { jump(anchor.blockID); }
    else
    {
        emit('status', { message: 'The saved location changed. Searching for the quotation.' });
        worker?.postMessage({ type: 'find', query: anchor.quote, request: ++request });
    }
}

function savePosition()
{
    if (renderedEpoch === epoch && !pendingAnchor) { readingAnchor = visibleAnchor() || readingAnchor; }
    clearTimeout(positionTimer);
    positionTimer = setTimeout(() =>
    {
        if (renderedEpoch !== epoch || pendingAnchor) { return; }
        const element = [...viewport.querySelectorAll('.monoleaf-block')].find(item => item.getBoundingClientRect().bottom > 0);
        if (!element) { emit('pages', { current: 1, total: plan.totalPages }); return; }
        emit('pages', { current: pageAt(plan, window.scrollY / displayScale), total: plan.totalPages });
        emit('position', { anchor: element.id, offset: -element.getBoundingClientRect().top,
            progress: window.scrollY / Math.max(1, document.documentElement.scrollHeight - window.innerHeight), zoom });
    }, 250);
}

async function load(command)
{
    documentSelection.reset(); selectionActions.reset();
    tableCopyID = 0;
    cancelExports();
    const sequence = ++loadSequence;
    hideLink(); currentLink = ''; printAnchor = null; printing = false; printID = 0; printBlocks = [];
    copyOverlay?.remove();
    epoch = command.epoch;
    cancelPendingAnchor();
    pendingAnchor = null; readingAnchor = null;
    rebuildViewport = true;
    viewport.replaceChildren();
    updateStageBounds();
    emit('selection', { anchors: [] });
    zoom = Math.min(3, Math.max(0.5, Number(command.zoom) || 1));
    applyViewingScale();
    renderedEpoch = '';
    annotations = [];
    pendingAnnotation = null;
    clearTimeout(positionTimer);
    worker?.terminate();
    metadata = []; knownBlockIDs = new Set(); sourceLines = 0;
    indexed = false; indexMilliseconds = 0; indexSourceBytes = 0;
    activeRange = '';
    status.textContent = 'Indexing document…';
    const code = await (await fetch('worker.js')).text();
    if (sequence !== loadSequence) { return; }
    const workerURL = URL.createObjectURL(new Blob([code], { type: 'text/javascript' }));
    worker = new Worker(workerURL);
    URL.revokeObjectURL(workerURL);
    worker.onmessage = ({ data }) => { if (sequence === loadSequence) { onWorker(data, command); } };
    const response = await fetch(`monoleaf://document/source?epoch=${encodeURIComponent(epoch)}`);
    const source = await response.text();
    if (sequence !== loadSequence) { return; }
    worker.postMessage({ type: 'load', source, sourceHash: response.headers?.get('X-Monoleaf-Source-Hash') || undefined,
        references: command.references || {}, sections: preferences.sections, sectionRevision });
}

function setOutline(entries)
{
    outline = entries;
    sectionEntries = new Map();
    sectionDigits = 0;
    for (const entry of entries)
    {
        if (entry.kind !== 'heading') { continue; }
        sectionEntries.set(entry.id, entry);
        sectionDigits = Math.max(sectionDigits, (entry.displayLabel ?? entry.sectionNumber)?.length || 0);
    }
    configureGutter();
}

function onWorker(data, initial)
{
    if (data.type === 'preview-rendered' && !popover.hidden && data.previewID === previewID && data.href === currentLink)
    { void linkPreview.render(data.html, previewBaseURL); }
    if (data.type === 'table-copy' && data.copyID === tableCopyID)
    {
        tableCopyID = 0;
        if (data.error) { emit('status', { message: data.error }); }
        else { emit('copyText', { text: data.text }); }
    }
    if (data.type === 'annotations-resolved' && data.annotationID === annotationID)
    {
        documentSelection.beforeChange();
        const comments = new Map(annotations.map(note => [note.id, note.comment]));
        annotations = data.annotations.map(note => ({ ...note, comment: comments.get(note.id) ?? note.comment }));
        decorateAnnotations(); documentSelection.afterChange();
        if (pendingAnnotation) { navigateAnnotation(pendingAnnotation); }
    }
    if (data.type === 'selection-result') { documentSelection.receive(data); }
    if (data.type === 'export-locations') { finishExport(data); }
    if (data.type === 'sections' && data.revision === sectionRevision)
    {
        setOutline(data.outline);
        emit('sections', { outline });
        configureLayout();
    }
    if (data.type === 'index')
    {
        metadata = data.blocks;
        indexed = true;
        indexMilliseconds = data.duration || 0;
        indexSourceBytes = data.sourceBytes || 0;
        if (annotations.length) { requestAnnotationResolution(); }
        knownBlockIDs = new Set(metadata.filter(block => !block.generated).flatMap(block => [block.id, block.blockID]));
        sourceLines = data.sourceLines || 0;
        setOutline(data.outline);
        if (data.sectionRevision !== undefined && data.sectionRevision !== sectionRevision)
        { refreshSections(); }
        heights = metadata.map(block => block.estimate);
        rebuildOffsets();
        emit('index', { outline, links: data.links, duration: data.duration, sourceBytes: data.sourceBytes, blocks: metadata.length });
        status.textContent = '';
        if (!metadata.length) { viewport.replaceChildren(); renderedEpoch = epoch; emit('visible', { mounted: 0 }); savePosition(); }
        if (initial.anchor) { jump(initial.anchor, initial.offset || 0, false); }
        else
        {
            window.scrollTo(0, (initial.progress || 0) * rebuildOffsets());
            requestRange(true);
        }
    }
    if (data.type === 'range') { mount(data); }
    if (data.type === 'found')
    {
        matches = data.matches;
        matchIndex = -1;
        nextMatch(1);
        emit('status', { message: `${matches.length} matching blocks` });
    }
    if (data.type === 'failure') { status.textContent = data.message; emit('status', { message: data.message }); }
    if (data.type === 'print-page') { preparePrint(data); }
}

function nextMatch(direction)
{
    if (!matches.length) { return; }
    matchIndex = (matchIndex + direction + matches.length) % matches.length;
    jump(metadata[matches[matchIndex]].id);
}

function refreshSections()
{
    worker?.postMessage({ type: 'sections', revision: sectionRevision, sections: preferences.sections });
}

function applyPreferences(value)
{
    const sectionKey = options => JSON.stringify(options, [
        'hide', 'detection', 'patterns', 'levels', 'style', 'prefix', 'suffix', 'separator', 'parents',
        'appendix', 'appendixPrefix', 'inline', 'sectionSign', 'automatic'
    ]);
    const changed = sectionKey(preferences.sections) !== sectionKey(value?.sections);
    preferences = value || {};
    if (changed)
    {
        sectionRevision++;
        if (indexed) { refreshSections(); }
    }
    linkPreview.configure(preferences.linkPreview);
    const style = document.documentElement.style;
    style.setProperty('--reader-font', cssFontFamily(preferences.fontFamily));
    for (const kind of ['heading', 'code', 'table', 'caption'])
    {
        style.setProperty(`--${kind}-font`, cssFontFamily(preferences[`${kind}FontFamily`] || (kind === 'code' ? 'ui-monospace' : preferences.fontFamily)));
    }
    for (const [key, property, fallback] of [['bodySize', '--body-size', 15], ['codeSize', '--code-size', 14],
        ['tableSize', '--table-size', 14], ['captionSize', '--caption-size', 13], ['pageWidth', '--page-width', 960]])
    {
        style.setProperty(property, `${Number(preferences[key]) || fallback}px`);
    }
    (preferences.headingSizes || [30, 25, 21, 18, 16, 15]).forEach((size, index) => style.setProperty(`--h${index + 1}`, `${Number(size)}px`));
    style.setProperty('--line-height', String(preferences.lineHeight || 1.65));
    applyTableAppearance(document, preferences.tableAppearance);
    applyExportAppearance(document, preferences.exportBorderWidth);
    applyCharacterSpacing(document, preferences.characterSpacing);
    document.body.classList.toggle('monoleaf-column-banding', !!preferences.columnBanding);
    document.body.classList.toggle('monoleaf-preserve-breaks', !!preferences.preserveLineBreaks);
    document.body.classList.toggle('monoleaf-line-numbers', !!preferences.showLineNumbers);
    document.body.classList.toggle('monoleaf-section-numbers', !!preferences.showSectionNumbers && !preferences.sections?.inline);
    configureGutter();
    applyReaderPalette();
    configureLayout();
}

/** The index caches maximum label width. Preference changes need no full-document scan. */
function configureGutter()
{
    const lines = preferences.showLineNumbers ? Math.max(2, String(sourceLines).length) : 0;
    const sections = preferences.showSectionNumbers && !preferences.sections?.inline ? sectionDigits + 2 : 0;
    document.documentElement.style.setProperty('--gutter-digits', String(Math.min(48, Math.max(2, lines, sections))));
}

function configureLayout()
{
    rebuildViewport = true;
    if (renderedEpoch === epoch && !pendingAnchor) { pendingAnchor = readingAnchor || visibleAnchor(); }
    paper = paperGeometry({ width: preferences.paperWidth, height: preferences.paperHeight, margin: preferences.paperMargin }, window.innerWidth - 64);
    paged = preferences.layoutMode === 'pages';
    document.body.classList.toggle('monoleaf-paged', paged);
    applyViewingScale();
    let printStyle = document.getElementById('monoleaf-paper-style');
    if (!printStyle) { printStyle = document.createElement('style'); printStyle.id = 'monoleaf-paper-style'; document.head.append(printStyle); }
    printStyle.textContent = `@page { size: ${paper.physicalWidth * 0.75}pt ${paper.physicalHeight * 0.75}pt; margin: ${paper.physicalMargin * 0.75}pt; }`;
    rebuildOffsets(); activeRange = ''; requestRange(true);
}

/** Canonical paper controls wrapping. Fit and reader zoom affect only its screen presentation. */
function applyViewingScale()
{
    displayScale = zoom * (paged ? paper.scale : 1);
    document.body.style.zoom = String(paged ? 1 : zoom);
    linkPreview.fit();
    viewport.style.width = paged ? `${paper.width}px` : '';
    viewport.style.transform = paged ? `scale(${displayScale})` : '';
    updateStageBounds();
}

/** The transformed paper is out of normal flow. Reserve only its displayed bounds for scrolling. */
function updateStageBounds()
{
    stage.style.width = paged ? `${paper.width * displayScale}px` : '';
    stage.style.height = paged ? `${viewport.getBoundingClientRect().height}px` : '';
}

/** Keep measured blocks stable when a bounded range or viewport geometry changes. */
function visibleAnchor()
{
    const visible = [...viewport.querySelectorAll('.monoleaf-block')].find(item =>
    {
        const rect = item.getBoundingClientRect();
        return rect.bottom > 0 && rect.top < window.innerHeight;
    });
    return visible ? { id: visible.id, offset: -visible.getBoundingClientRect().top } : null;
}

/** Native colors include a separately checked variant for the operating system's contrast preference. */
function applyReaderPalette()
{
    const dark = document.documentElement.style.colorScheme === 'dark';
    const increased = typeof matchMedia === 'function' && matchMedia('(prefers-contrast: more)').matches;
    applyPalette(document, preferences.palettes, dark, increased);
}

function applyAppearance(mode)
{
    appearance = ['light', 'dark'].includes(mode) ? mode : 'system';
    const dark = appearance === 'dark' || (appearance === 'system' && matchMedia('(prefers-color-scheme: dark)').matches);
    document.documentElement.style.colorScheme = dark ? 'dark' : 'light';
    applyReaderPalette();
    document.getElementById('monoleaf-syntax')?.setAttribute('href', dark ? 'highlight-dark.css' : 'highlight-light.css');
    for (const diagram of viewport.querySelectorAll('[data-mermaid]'))
    {
        diagram.replaceChildren();
        enhance(diagram.parentElement);
    }
}

function hideLink()
{
    clearTimeout(previewDismissTimer);
    popover.hidden = true;
    previewID++;
    linkPreview.drag = null;
    if (previewAnchor && previewTitle !== null) { previewAnchor.setAttribute('title', previewTitle); }
    previewTitle = null;
    currentLink = '';
    previewAnchor = null;
}

function scheduleLinkDismissal()
{
    clearTimeout(previewDismissTimer);
    previewDismissTimer = setTimeout(hideLink, 180);
}

function showLink(anchor, pointer = false)
{
    clearTimeout(previewDismissTimer);
    const link = anchor.getAttribute('href');
    if (!popover.hidden && currentLink === link && previewAnchor === anchor) { return; }
    if (previewAnchor && previewTitle !== null) { previewAnchor.setAttribute('title', previewTitle); }
    previewTitle = anchor.getAttribute('title');
    anchor.removeAttribute('title');
    previewAnchor = anchor;
    previewByPointer = pointer;
    currentLink = link;
    currentLinkNewTab = anchor.dataset.newTab === 'true';
    popover.hidden = false;
    linkPreview.show(anchor);
    document.getElementById('monoleaf-preview-address').textContent = link;
    document.getElementById('monoleaf-preview-text').textContent = 'Loading local preview…';
    emit('preview', { href: link, previewID: ++previewID });
}

function finishPrint()
{
    printing = false; printID = 0; printBlocks = [];
    pendingAnchor = printAnchor; printAnchor = null; activeRange = '';
    requestRange(true);
}

function preparePrint(data)
{
    if (!printing || data.printID !== printID) { return; }
    if (data.error) { finishPrint(); emit('status', { message: data.error }); return; }
    printBlocks.push(...data.blocks);
    const next = data.start + data.blocks.length;
    if (next < metadata.length && data.blocks.length)
    {
        worker.postMessage({ type: 'print', printID, start: next });
        return;
    }
    mountPrint(printID).catch(() =>
    {
        if (printID !== data.printID) { return; }
        finishPrint(); emit('status', { message: 'The print view could not be prepared. Refresh and try again.' });
    });
}

async function mountPrint(generation)
{
    ++mountSequence;
    documentSelection.beforeChange();
    viewport.replaceChildren();
    let nodes = 0;
    for (let index = 0; index < printBlocks.length; index++)
    {
        if (!printing || generation !== printID) { return; }
        const element = makeBlock(printBlocks[index], index);
        viewport.append(element);
        await enhance(element);
        if (!printing || generation !== printID) { return; }
        nodes += 1 + element.querySelectorAll('*').length;
        if (nodes > printNodeLimit)
        {
            finishPrint();
            emit('status', { message: 'Printing is limited to 100,000 rendered elements after diagrams and equations expand. Print a smaller document.' });
            return;
        }
    }
    decorateAnnotations();
    emit('printReady');
}

function clearDocument(command)
{
    documentSelection.reset(); selectionActions.reset();
    tableCopyID = 0;
    cancelExports();
    loadSequence++; request++;
    worker?.terminate(); worker = null;
    epoch = command.epoch; renderedEpoch = epoch;
    metadata = []; knownBlockIDs = new Set(); sourceLines = 0; heights = []; setOutline([]); annotations = []; matches = [];
    indexed = false; indexMilliseconds = 0; indexSourceBytes = 0;
    cancelPendingAnchor(); readingAnchor = null; pendingAnnotation = null; activeRange = '';
    printing = false; printID = 0; printBlocks = []; printAnchor = null;
    clearTimeout(positionTimer); clearTimeout(selectionTimer);
    copyOverlay?.remove(); hideLink();
    viewport.replaceChildren(); status.textContent = '';
    updateStageBounds();
    rebuildOffsets(); emit('visible', { mounted: 0 });
}

window.Monoleaf = {
    exportLocations, readingPosition,
    command(command)
    {
        if (command.type === 'clear') { clearDocument(command); }
        if (command.type === 'load') { load(command).catch(() => emit('status', { message: 'The document could not be loaded.' })); }
        if (command.type === 'preferences') { applyPreferences(command.value); }
        if (command.type === 'appearance') { applyAppearance(command.mode); }
        if (command.type === 'annotations')
        {
            documentSelection.beforeChange();
            annotations = (command.value || []).map(note => ({ ...note, anchors: note.anchors.map(anchor =>
                ({ ...anchor, resolvedBlockID: null, resolution: 'pending' })) }));
            annotationID++;
            if (indexed) { requestAnnotationResolution(); }
            decorateAnnotations(); documentSelection.afterChange();
        }
        if (command.type === 'copyComplete' && (!command.epoch || command.epoch === epoch) &&
            (command.copyID === undefined || command.copyID === pngCopySequence))
        { copyOverlay?.remove(); copyOverlay = null; }
        if (command.type === 'jump') { jump(command.id, command.offset || 0, command.record !== false); }
        if (command.type === 'restorePosition')
        {
            const value = command.value || {};
            const scale = Number(value.zoom);
            if (Number.isFinite(scale))
            {
                zoom = Math.max(0.5, Math.min(3, scale));
                configureLayout();
            }
            if (destinationIndex(compatibleDestination(value.anchor, metadata, outline)) >= 0)
            { jump(value.anchor, Number.isFinite(value.offset) ? value.offset : 0, false); }
            else
            {
                cancelPendingAnchor();
                const progress = Math.max(0, Math.min(1, Number(value.progress) || 0));
                window.scrollTo(0, progress * Math.max(0, document.documentElement.scrollHeight - window.innerHeight));
                requestRange(true); savePosition();
            }
        }
        if (command.type === 'annotation') { navigateAnnotation(command.id); }
        if (command.type === 'annotationComment')
        {
            const note = annotations.find(value => value.id === command.id);
            if (note)
            {
                note.comment = String(command.comment || '');
                for (const mark of viewport.querySelectorAll('mark[data-annotation]'))
                { if (mark.dataset.annotation === note.id) { mark.title = note.comment || 'Highlight'; } }
            }
        }
        if (command.type === 'resources')
        {
            resourceRevision++;
            for (const element of viewport.querySelectorAll('[data-block]'))
            { refreshImages(element, { measure, epoch, revision: resourceRevision }); }
        }
        if (command.type === 'highlightSelection') { selectionActions.annotate(command.focusComment === true); }
        if (command.type === 'find') { worker?.postMessage({ type: 'find', query: command.query, request: ++request }); }
        if (command.type === 'next') { nextMatch(command.direction || 1); }
        if (command.type === 'zoom')
        {
            const next = command.scale === undefined ? (command.value === 0 ? 1 : zoom + command.value) : command.scale;
            if (!Number.isFinite(next)) { return; }
            zoom = Math.min(3, Math.max(0.5, next));
            configureLayout();
        }
        if (command.type === 'previewPreferences') { linkPreview.configure(command.value); }
        if (command.type === 'preview' && !popover.hidden && command.href === currentLink && command.previewID === previewID)
        {
            previewBaseURL = command.baseURL;
            if (typeof command.markdown === 'string')
            { worker?.postMessage({ type: 'preview', previewID, href: currentLink, source: command.markdown }); }
            else { linkPreview.content.textContent = command.text; }
        }
        if (command.type === 'print')
        {
            if (!worker || !indexed || printing) { return; }
            if (metadata.length > 5000) { emit('status', { message: 'Printing is limited to 5,000 blocks in this build.' }); return; }
            const reading = [...viewport.querySelectorAll('.monoleaf-block')].find(item => item.getBoundingClientRect().bottom > 0);
            printAnchor = reading ? { id: reading.id, offset: -reading.getBoundingClientRect().top } : null;
            printing = true;
            printID = ++printSequence;
            printBlocks = [];
            worker.postMessage({ type: 'print', printID, start: 0 });
        }
        if (command.type === 'afterPrint') { finishPrint(); }
    },
    metrics() { return { indexed, indexMilliseconds, sourceBytes: indexSourceBytes, layout: paged ? 'pages' : 'pageless', pages: plan.totalPages, blocks: metadata.length, mounted: viewport.querySelectorAll('.monoleaf-block').length, outline: outline.length }; }
};

window.addEventListener('scroll', () =>
{
    if (!scrollFrame)
    {
        scrollFrame = true;
        requestAnimationFrame(() =>
        {
            scrollFrame = false;
            if (pendingAnchor) { alignAnchor(pendingAnchor); releaseAnchorAfterTransition(pendingAnchor); }
            requestRange(); savePosition();
        });
    }
}, { passive: true });
for (const name of ['touchstart', 'wheel', 'pointerdown'])
{
    window.addEventListener(name, cancelPendingAnchor, { passive: true });
}
window.addEventListener('keydown', event =>
{
    if (['ArrowUp', 'ArrowDown', 'PageUp', 'PageDown', 'Home', 'End', ' '].includes(event.key))
    { cancelPendingAnchor(); }
});
window.addEventListener('resize', configureLayout);
document.addEventListener('click', event =>
{
    const annotation = event.target.closest('mark[data-annotation]');
    if (annotation)
    {
        event.preventDefault();
        emit('annotationSelected', { id: annotation.dataset.annotation });
        navigateAnnotation(annotation.dataset.annotation);
        return;
    }
    const anchor = event.target.closest('a');
    if (!anchor) { if (!popover.contains(event.target)) { hideLink(); } return; }
    event.preventDefault();
    hideLink();
    emit('navigate', { href: anchor.getAttribute('href'), newTab: event.metaKey || anchor.dataset.newTab === 'true', position: readingPosition() });
});
document.addEventListener('selectionchange', () =>
{
    clearTimeout(selectionTimer);
    selectionTimer = setTimeout(() => documentSelection.selectionChanged(), 120);
});
document.addEventListener('pointerover', event =>
{
    if (event.pointerType === 'touch') { return; }
    if (popover.contains(event.target)) { clearTimeout(previewDismissTimer); return; }
    const anchor = event.target.closest('a');
    if (anchor) { showLink(anchor, true); }
});
document.addEventListener('focusin', event =>
{
    const anchor = event.target.closest('a');
    if (anchor && !pointerFocus && !popover.contains(anchor))
    { showLink(anchor); }
});
document.addEventListener('pointerout', event =>
{
    if (!previewByPointer || popover.hidden) { return; }
    if (!previewAnchor?.contains(event.target) && !popover.contains(event.target)) { return; }
    const next = event.relatedTarget;
    if (next && (previewAnchor?.contains(next) || popover.contains(next))) { return; }
    if (!popover.contains(document.activeElement) && !linkPreview.drag) { scheduleLinkDismissal(); }
});
document.addEventListener('focusout', event =>
{
    const next = event.relatedTarget;
    if (!previewByPointer && (!next || (!popover.contains(next) && !previewAnchor?.contains(next)))) { hideLink(); }
});
window.addEventListener('blur', hideLink);
window.addEventListener('scroll', hideLink, { passive: true });
document.addEventListener('pointerdown', () => { pointerFocus = true; }, { capture: true, passive: true });
document.addEventListener('keydown', () => { pointerFocus = false; }, { capture: true });
document.addEventListener('keydown', event =>
{
    const mark = event.target?.closest?.('mark[data-annotation]');
    if (mark && ['Enter', ' '].includes(event.key))
    {
        event.preventDefault();
        mark.click();
    }
    if (event.key === 'Escape' && !popover.hidden) { hideLink(); event.stopPropagation(); event.preventDefault(); }
});
for (const [id, type] of [['monoleaf-open', 'navigate'], ['monoleaf-open-tab', 'navigate'], ['monoleaf-copy', 'copy']])
{
    document.getElementById(id).onclick = () =>
    {
        emit(type, { href: currentLink, newTab: id === 'monoleaf-open-tab' || (type === 'navigate' && currentLinkNewTab), position: readingPosition() });
        hideLink();
    };
}
emit('ready');
if (typeof matchMedia === 'function')
{
    matchMedia('(prefers-color-scheme: dark)').addEventListener('change', () =>
    {
        if (appearance === 'system') { applyAppearance('system'); }
    });
    matchMedia('(prefers-contrast: more)').addEventListener('change', applyReaderPalette);
    applyAppearance('system');
}
