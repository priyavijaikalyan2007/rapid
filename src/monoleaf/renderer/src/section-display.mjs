// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: 41792545-213a-4186-bca1-4f9223cf0bbd
// COMPONENT: Display-only numbering
// PURPOSE: Produce one view for the reader and Contents while retaining the original index for navigation.
import { sectionNumber as authoredNumber } from './implicit-links.mjs';
import { numeral, prefixes } from './section-prefix.mjs';

function label(values, levels)
{
    const rule = levels[values.length - 1] || {};
    const parts = values.map((value, index) => numeral(value, levels[index]?.style));
    const code = rule.parents === false ? parts.at(-1) : parts.join(rule.separator ?? '.');
    return (rule.prefix || '') + code + (rule.suffix || '');
}

function appendixLabel(values, options)
{
    const first = numeral(values[0], options.appendix);
    if (values.length === 1) { return (options.appendixPrefix ?? 'Appendix ') + first; }
    return [first, ...values.slice(1)].join('.');
}

// Appendix counters do not advance the surrounding chapter sequence.
function advance(trail, entry, authored, special, state)
{
    let previous;
    while (trail.at(-1)?.level >= entry.level) { previous = trail.pop(); }
    const parent = trail.at(-1);
    const appendix = special === 'root' || parent?.appendix;
    const prior = previous?.sectionCounter || 0;
    const counter = special ? prior : prior + 1;
    let values = [...(parent?.values || []), counter];
    if (special === 'root') { values = [++state.appendices]; }
    if (authored?.every(Number.isSafeInteger))
    {
        values = parent && !special && authored.length === 1 ? [...parent.values, ...authored] : authored;
        if (special === 'root') { state.appendices = values[0]; }
    }
    const next = { values, appendix, level: entry.level, sectionCounter: special ? prior : values.at(-1) };
    trail.push(next);
    return next;
}

function appendixRole(entry, text, item, options, state)
{
    if (!options.appendix || options.appendix === 'off') { return {}; }
    if (/^appendices$/i.test(text))
    {
        state.groups.add(entry.id);
        return { special: 'group', bare: true };
    }
    const marker = /^(?:appendix|annex)\s*[:–—-]\s*(?=\S)/i.exec(text);
    const bare = /^(?:appendix|annex)(?:\s+(?:[a-z]|\d+|[ivxlcdm]+))?$/i.test(text);
    if (item?.appendix || marker || bare || state.groups.has(entry.parent))
    {
        return { special: 'root', bare, marker: marker?.[0] };
    }
    return {};
}

function present(entry, item, options, state)
{
    const text = entry.plainTitle ?? entry.title;
    const role = appendixRole(entry, text, item, options, state);
    // Preserve existing numeric references even when a prefix is too ambiguous to remove safely.
    const existing = !options.hide && !/^\d{4}\s/.test(text) && authoredNumber(text);
    const keep = !options.hide && (item || existing);
    const values = keep && (item?.values || existing.split('.').map(Number));
    const next = advance(state.trail, entry, values || null, role.special, state);
    const number = next.appendix ? appendixLabel(next.values, options) : label(next.values, options.levels || []);
    const sectionNumber = keep || role.bare ? '' : number;
    const displayLabel = options.inline || !options.sectionSign || next.appendix || !sectionNumber
        ? sectionNumber : '§ ' + sectionNumber;
    const prefix = (options.hide && item?.prefix) || (options.automatic && role.marker) || '';
    return { ...entry, prefix, title: prefix ? text.slice(prefix.length) : entry.title,
        sectionNumber, displayLabel };
}

/** Run on the complete heading index, never on the subset of headings in the viewport. */
export function sectionOutline(outline, options = {})
{
    const headings = outline.filter(entry => entry.kind === 'heading');
    const title = headings[0]?.level === 1 && headings.filter(entry => entry.level === 1).length === 1
        ? headings.shift() : null;
    const recognized = prefixes(headings, options);
    const state = { appendices: 0, groups: new Set(), trail: [] };
    return outline.map(entry =>
    {
        if (entry.kind !== 'heading') { return entry; }
        if (entry === title) { return { ...entry, sectionNumber: '' }; }
        return present(entry, recognized.get(entry.id), options, state);
    });
}
