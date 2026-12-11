// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// Repository: rapid
// File GUID: 7546be72-42ab-4b61-a7ba-afae181f80fb
// Created: 2026
// COMPONENT: Monoleaf publication checks
// PURPOSE: Publish the verified App Store link and keep the product guide discoverable.
// RELATES: ../site.config.json, ../site/apps/monoleaf/index.html
// FLOW: Real static build -> generated product and discovery pages -> release boundary checks.

import assert from "node:assert/strict";
import { execFile } from "node:child_process";
import { createHash } from "node:crypto";
import { cp, mkdtemp, readFile, rm, writeFile } from "node:fs/promises";
import os from "node:os";
import path from "node:path";
import test from "node:test";
import { promisify } from "node:util";
import { fileURLToPath } from "node:url";
import { hasExactURL } from "../scripts/artifact-urls.mjs";

const runFile = promisify(execFile);
const webRoot = new URL("../", import.meta.url);
await runFile(process.execPath, [fileURLToPath(new URL("scripts/build-site.mjs", webRoot))]);
const home = await readFile(new URL("dist/index.html", webRoot), "utf8");
const appStoreUrl = "https://apps.apple.com/us/app/monoleaf/id6837811940";

/** Read the actual output so missing templates or unresolved build assets fail publication. */
async function readOutput(relativePath)
{
    return readFile(new URL(`dist/${relativePath}`, webRoot), "utf8");
}

test("the catalog exposes all Monoleaf platforms with the published App Store link", () =>
{
    const card = home.match(/<article\b[\s\S]*?<\/article>/g)?.find((value) => value.includes(">Monoleaf<"));
    assert.ok(card, "Monoleaf must have a visible catalog card");
    assert.match(card, /href="\/apps\/monoleaf\/"/);
    assert.match(card, /Available on the App Store/);
    assert.match(card, /macOS, iPhone, and iPad/);
    for (const platform of ["iphone", "ipad", "mac"])
    {
        assert.ok(card.includes(`href="${appStoreUrl}?platform=${platform}"`));
    }
    assert.doesNotMatch(card, /review pending|submitted for review|not yet available/i);
});

test("the product page offers the published download without obsolete review notices", async () =>
{
    const product = await readOutput("apps/monoleaf/index.html");
    assert.match(product, /<title>Monoleaf[^<]*<\/title>/);
    assert.match(product, /Available on the App Store/);
    assert.match(product, /itemprop="operatingSystem" content="macOS 15 or later, iOS 18 or later, iPadOS 18 or later"/);
    assert.match(product, /Mac, iPhone, and iPad/);
    assert.doesNotMatch(product, /iPhone and iPad versions are planned/);
    for (const [platform, label] of [["iphone", "iPhone"], ["ipad", "iPad"], ["mac", "Mac"]])
    {
        assert.ok(product.includes(`href="${appStoreUrl}?platform=${platform}"`));
        assert.ok(product.includes(`Download for ${label}</a>`));
    }
    assert.match(product, /itemprop="downloadUrl"/);
    assert.doesNotMatch(product, /review pending|submitted for review|after release|\.dmg["?]|\.pkg["?]/i);
    const discovery = await readOutput("llms.txt");
    assert.ok(hasExactURL(discovery, appStoreUrl));
    assert.doesNotMatch(discovery, /review pending|submitted for App Store review|not yet available/i);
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


test("delivery validation rejects lookalike analytics hosts in generated CSP", async () =>
{
    const directory = await mkdtemp(path.join(os.tmpdir(), "outcrop-csp-test-"));
    try
    {
        await cp(new URL("dist/", webRoot), directory, { recursive: true });
        const headers = await readFile(path.join(directory, "_headers"), "utf8");
        await writeFile(path.join(directory, "_headers"), headers.replaceAll(
            "https://www.googletagmanager.com", "https://www.googletagmanager.com.attacker.invalid"));
        await assert.rejects(runFile(process.execPath,
            [fileURLToPath(new URL("scripts/check-site.mjs", webRoot)), directory]),
        /does not permit the approved analytics script/);
    }
    finally
    {
        await rm(directory, { recursive: true, force: true });
    }
});

test("discovery validation rejects canonical URLs embedded in attacker destinations", async () =>
{
    const directory = await mkdtemp(path.join(os.tmpdir(), "outcrop-discovery-test-"));
    try
    {
        await cp(new URL("dist/", webRoot), directory, { recursive: true });
        const file = path.join(directory, "llms.txt");
        const source = await readFile(file, "utf8");
        await writeFile(file, source.replaceAll("https://outcrop.us/apps/cropprint/",
            "https://attacker.invalid/?next=https://outcrop.us/apps/cropprint/"));
        await assert.rejects(runFile(process.execPath,
            [fileURLToPath(new URL("scripts/check-site.mjs", webRoot)), directory]),
        /does not describe the CropPrint page/);
    }
    finally
    {
        await rm(directory, { recursive: true, force: true });
    }
});
