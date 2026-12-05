// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// Repository: rapid
// File GUID: 7546be72-42ab-4b61-a7ba-afae181f80fb
// Created: 2026
// COMPONENT: Monoleaf publication checks
// PURPOSE: Publish a discoverable product guide without claiming unreleased downloads.
// RELATES: ../site.config.json, ../site/apps/monoleaf/index.html
// FLOW: Real static build -> generated product and discovery pages -> release boundary checks.

import assert from "node:assert/strict";
import { execFile } from "node:child_process";
import { createHash } from "node:crypto";
import { readFile } from "node:fs/promises";
import test from "node:test";
import { promisify } from "node:util";
import { fileURLToPath } from "node:url";

const runFile = promisify(execFile);
const webRoot = new URL("../", import.meta.url);
await runFile(process.execPath, [fileURLToPath(new URL("scripts/build-site.mjs", webRoot))]);
const home = await readFile(new URL("dist/index.html", webRoot), "utf8");

/** Read the actual output so missing templates or unresolved build assets fail publication. */
async function readOutput(relativePath)
{
    return readFile(new URL(`dist/${relativePath}`, webRoot), "utf8");
}

test("the catalog exposes all Monoleaf platforms awaiting review without a download action", () =>
{
    const card = home.match(/<article\b[\s\S]*?<\/article>/g)?.find((value) => value.includes(">Monoleaf<"));
    assert.ok(card, "Monoleaf must have a visible catalog card");
    assert.match(card, /href="\/apps\/monoleaf\/"/);
    assert.match(card, /App Store review pending/);
    assert.match(card, /macOS, iPhone, and iPad/);
    assert.doesNotMatch(card, /apps\.apple\.com|Download on|Available on/);
});

test("the product page describes Mac and mobile releases without a premature download", async () =>
{
    const product = await readOutput("apps/monoleaf/index.html");
    assert.match(product, /<title>Monoleaf[^<]*<\/title>/);
    assert.match(product, /App Store review pending/);
    assert.match(product, /itemprop="operatingSystem" content="macOS 15 or later, iOS 18 or later, iPadOS 18 or later"/);
    assert.match(product, /Mac, iPhone, and iPad/);
    assert.doesNotMatch(product, /iPhone and iPad versions are planned/);
    assert.doesNotMatch(product, /apps\.apple\.com|itemprop="downloadUrl"|\.dmg["?]|\.pkg["?]/);
});

test("the mobile guide explains native Files, adaptive controls and separate exports", async () =>
{
    const product = await readOutput("apps/monoleaf/index.html");
    const support = await readOutput("support/index.html");
    const privacy = await readOutput("privacy/index.html");
    assert.match(product, /Open File|Open Folder/);
    assert.match(product, /Document Actions/);
    assert.match(product, /Mobile exports create a separate file/);
    assert.match(support, /On iPhone and iPad/);
    assert.match(privacy, /Mobile exports create a separate file/);
    assert.doesNotMatch(await readOutput("llms.txt"), /iPhone and iPad versions are planned/);
});

test("mobile screenshots use the verified Release captures without modification", async () =>
{
    const product = await readOutput("apps/monoleaf/index.html");
    for (const name of ["iphone-medium-reader-light", "iphone-medium-notes-light", "ipad-reader-light", "ipad-reader-dark"])
    {
        const imagePath = `assets/apps/monoleaf/${name}.jpg`;
        assert.ok(product.includes(`href="/${imagePath}"`));
        assert.ok(product.includes(`src="/${imagePath}"`));
        const image = await readFile(new URL(`dist/${imagePath}`, webRoot));
        const receipt = JSON.parse(await readFile(new URL("../../specs/monoleaf.mobile-store-assets133.json", webRoot)));
        const source = receipt.files.find((entry) => entry.path.endsWith(`/${name}.jpg`));
        assert.ok(source);
        assert.equal(createHash("sha256").update(image).digest("hex"), source.sha256);
    }
});

test("Monoleaf appears in crawler discovery and shared navigation", async () =>
{
    for (const relativePath of ["sitemap.xml", "llms.txt"])
    {
        assert.match(await readOutput(relativePath), /https:\/\/outcrop\.us\/apps\/monoleaf\//);
    }
    assert.match(await readOutput("support/index.html"), /id="monoleaf"/);
    assert.match(await readOutput("privacy/index.html"), /href="\/apps\/monoleaf\/"/);
});

test("all four public example screenshots reach the product page as real PNG assets", async () =>
{
    const product = await readOutput("apps/monoleaf/index.html");
    for (const name of ["01-reader", "02-rich-dark", "03-comments", "04-notes"])
    {
        const imagePath = `assets/apps/monoleaf/${name}.png`;
        assert.ok(product.includes(`href="/${imagePath}"`), "Visitors can open the full screenshot");
        assert.ok(product.includes(`src="/${imagePath}"`), "Screenshots must appear in the guide");
        const image = await readFile(new URL(`dist/${imagePath}`, webRoot));
        assert.equal(image.subarray(0, 8).toString("hex"), "89504e470d0a1a0a");
    }
});
