// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: 349497f5-dd63-4c5a-8177-8af5764a745f
// COMPONENT: Structured website artifact URL checks
// PURPOSE: Compare complete discovery destinations and effective root CSP source tokens.

/** Match a complete URL record rather than a substring inside a different destination. */
export function hasExactURL(text, expected)
{
    const wanted = new URL(expected).href;
    for (const match of text.matchAll(/(?:^|[\s([<>"'])((?:https?):\/\/[^\s)\]<>"']+)/g))
    {
        try
        {
            if (new URL(match[1]).href === wanted)
            {
                return true;
            }
        }
        catch
        { /* A malformed artifact token cannot satisfy the canonical URL requirement. */ }
    }
    return false;
}

/** Require every root policy to permit the explicit source, honoring the first duplicate directive. */
export function cspAllows(headers, directive, source)
{
    const policies = rootPolicies(headers);
    return policies.length > 0 && policies.every((policy) =>
    {
        const directives = policy.split(";").map((value) => value.trim().split(/\s+/));
        const values = directives.find(([name]) => name.toLowerCase() === directive)
            || directives.find(([name]) => name.toLowerCase() === "default-src");
        return values?.slice(1).some((value) => value === source) || false;
    });
}

/** Cloudflare header records apply by route. Comments and unrelated routes do not define root policy. */
function rootPolicies(headers)
{
    let route = "";
    const policies = [];
    for (const line of headers.split(/\r?\n/))
    {
        if (!line.trim() || line.trimStart().startsWith("#"))
        {
            continue;
        }
        if (!/^\s/.test(line))
        {
            route = line.trim();
            continue;
        }
        const header = line.trim().match(/^Content-Security-Policy:\s*(.+)$/i);
        if (route === "/*" && header)
        {
            policies.push(header[1]);
        }
    }
    return policies;
}
