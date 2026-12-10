// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: 7a09fef4-fcb1-42f9-919f-7b1b922943b9
// COMPONENT: Website artifact URL boundaries
// PURPOSE: Reject deceptive discovery destinations and respect effective root delivery policies.
import assert from "node:assert/strict";
import test from "node:test";
import { cspAllows, hasExactURL } from "../scripts/artifact-urls.mjs";

const canonical = "https://outcrop.us/apps/cropprint/";
const analytics = "https://www.googletagmanager.com";

test("discovery records match complete URLs in Markdown and XML", () =>
{
    assert.equal(hasExactURL(`[App](${canonical})`, canonical), true);
    assert.equal(hasExactURL(`<loc>${canonical}</loc>`, canonical), true);
    for (const value of [`https://attacker.invalid/?next=${canonical}`, `${canonical}other`,
        "https://outcrop.us.attacker.invalid/apps/cropprint/", "https://outcrop.us:8443/apps/cropprint/"])
    {
        assert.equal(hasExactURL(value, canonical), false);
    }
});

test("CSP requires the approved source in the effective script directive", () =>
{
    assert.equal(cspAllows(`/*\n  Content-Security-Policy: script-src 'self' ${analytics}`, "script-src", analytics), true);
    for (const policy of [`/*\n  Content-Security-Policy: script-src ${analytics}.attacker.invalid`,
        `/*\n  Content-Security-Policy: img-src ${analytics}; script-src 'self'`,
        `/*\n  # Content-Security-Policy: script-src ${analytics}`,
        `/other/*\n  Content-Security-Policy: script-src ${analytics}`,
        `/*\n  Content-Security-Policy: script-src 'self'; script-src ${analytics}`,
        `/*\n  Content-Security-Policy: script-src ${analytics}\n  Content-Security-Policy: script-src 'self'`])
    {
        assert.equal(cspAllows(policy, "script-src", analytics), false);
    }
});
