// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: d0ab7ebe-b79e-41da-85f0-a3634db770d5
// COMPONENT: Authored heading recognition
// PURPOSE: Match bounded labels and confirm ambiguous prefixes against the surrounding outline.

const romanDigits = [
    [1000, 'M'], [900, 'CM'], [500, 'D'], [400, 'CD'], [100, 'C'], [90, 'XC'], [50, 'L'],
    [40, 'XL'], [10, 'X'], [9, 'IX'], [5, 'V'], [4, 'IV'], [1, 'I']
];

export function numeral(value, style)
{
    if (value < 1 || !Number.isSafeInteger(value)) { return String(value); }
    let result = '';
    if (style === 'A' || style === 'a')
    {
        while (value)
        {
            value--;
            result = String.fromCharCode(65 + value % 26) + result;
            value = Math.floor(value / 26);
        }
    }
    else if ((style === 'I' || style === 'i') && value <= 3999)
    {
        for (const [amount, glyph] of romanDigits)
        {
            while (value >= amount) { value -= amount; result += glyph; }
        }
    }
    else { return String(value); }
    return style === 'a' || style === 'i' ? result.toLowerCase() : result;
}

function ordinal(part)
{
    if (/^\d+$/.test(part)) { return Number(part); }
    if (!/^(?:[A-Z]+|[a-z]+)$/.test(part)) { return NaN; }
    const upper = part.toUpperCase();
    let rest = upper;
    let value = 0;
    for (const [amount, glyph] of romanDigits)
    {
        while (rest.startsWith(glyph)) { value += amount; rest = rest.slice(glyph.length); }
    }
    if (!rest && numeral(value, 'I') === upper) { return value; }
    return upper.length === 1 ? upper.charCodeAt(0) - 64 : NaN;
}

// Templates contain one placeholder. Surrounding text never becomes a regular expression.
function customPrefix(text, patterns)
{
    for (const pattern of patterns)
    {
        const [before, after, extra] = pattern;
        if (extra !== undefined || after === undefined || !text.startsWith(before)) { continue; }
        const code = /^[a-z0-9]{1,12}(?:\.[a-z0-9]{1,12}){0,5}/i.exec(text.slice(before.length))?.[0];
        if (!code || !text.startsWith(after, before.length + code.length)) { continue; }
        const prefix = before + code + after;
        const space = /^\s+/.exec(text.slice(prefix.length))?.[0];
        if (space) { return candidate(prefix + space, code, true); }
    }
}

function candidate(prefix, code, strong, appendix = false)
{
    const parts = code.split('.');
    const values = parts.map(ordinal);
    const last = parts.at(-1);
    const letter = /^[a-z]$/i.test(last) ? last.toUpperCase().charCodeAt(0) - 64 : null;
    if (appendix && letter) { values[values.length - 1] = letter; }
    if (!values.every(Number.isSafeInteger)) { return; }
    return { prefix, parts, letter, values, strong, appendix, key: prefix.replace(code, '#').trim().toLowerCase() };
}

function recognize(text, patterns)
{
    const custom = customPrefix(text, patterns);
    if (custom) { return custom; }
    const named = /^(appendix|annex|chapter|section|part|§)\s*([a-z\d]+(?:\.[a-z\d]+){0,5})(?:[.):]?\s+|\s*[-–—:]\s*)/i;
    const match = named.exec(text);
    if (match && (match[1] === '§' || /\s/i.test(match[0][match[1].length])))
    {
        const prefix = match[0] + (/^[–—-]\s+/.exec(text.slice(match[0].length))?.[0] || '');
        return candidate(prefix, match[2], true, /^(appendix|annex)$/i.test(match[1]));
    }
    const wrapped = /^(?:\(([a-z\d.]+)\)|\[([a-z\d.]+)\])\s+/i.exec(text);
    if (wrapped) { return candidate(wrapped[0], wrapped[1] || wrapped[2], true); }
    const plain = /^([a-z\d]{1,12}(?:\.[a-z\d]{1,12}){0,5})([.):]|\s*[-–—])?\s+/i.exec(text);
    if (!plain || /^\d{4}$/.test(plain[1])) { return; }
    const mixed = plain[1].includes('.') && /[a-z]/i.test(plain[1]);
    const strong = !!plain[2] || mixed || plain[1].split('.').length >= 3;
    return candidate(plain[0], plain[1], strong);
}

function childOf(parent, child)
{
    return parent && child.parts.length === parent.parts.length + 1 &&
        parent.parts.every((part, index) => child.parts[index] === part);
}

function consecutive(a, b)
{
    if (!a || !b || a.key !== b.key || a.values.length !== b.values.length) { return false; }
    if (!a.parts.slice(0, -1).every((part, index) => part === b.parts[index])) { return false; }
    const family = part => /^\d/.test(part) ? 'digit' : /^[a-z]/.test(part) ? 'lower' : 'upper';
    if (family(a.parts.at(-1)) !== family(b.parts.at(-1))) { return false; }
    if (a.letter && b.letter && a.letter + 1 === b.letter)
    {
        a.values[a.values.length - 1] = a.letter;
        b.values[b.values.length - 1] = b.letter;
        return true;
    }
    return a.values.at(-1) + 1 === b.values.at(-1);
}

/** A bare digit or decimal needs a matching sibling or a matching parent and child. */
export function prefixes(headings, options)
{
    const patterns = options.detection === 'custom'
        ? (options.patterns || '').slice(0, 512).split('\n').map(line => line.trim().split('{n}')) : [];
    const found = new Map();
    const previous = new Map();
    for (const entry of headings)
    {
        const text = entry.plainTitle ?? entry.title;
        const item = recognize(text.slice(0, 160), patterns);
        const sibling = previous.get(entry.parent);
        previous.set(entry.parent, item);
        if (!item || !text.slice(item.prefix.length).trim()) { continue; }
        const parent = found.get(entry.parent);
        if (consecutive(sibling, item) || childOf(sibling, item)) { sibling.confirmed = item.confirmed = true; }
        if (childOf(parent, item))
        { parent.confirmed = item.confirmed = true; }
        found.set(entry.id, item);
    }
    for (const [id, item] of found)
    {
        if (!item.confirmed && (!item.strong || options.detection === 'conservative')) { found.delete(id); }
    }
    return found;
}
