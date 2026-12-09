// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: c016fb6f-caba-4374-9a6d-8ca59c5d947a
// COMPONENT: Platform-specific App Store navigation tests
// PURPOSE: Preserve the canonical listing and select each requested Apple platform.
// RELATES: ../scripts/app-store-links.mjs
// FLOW: Validated application metadata -> named platform links -> public navigation.

import assert from "node:assert/strict";
import test from "node:test";
import { appStoreLinks } from "../scripts/app-store-links.mjs";

const url = "https://apps.apple.com/us/app/monoleaf/id6837811940";

test("unpublished applications have no store actions", () =>
{
    assert.deepEqual(appStoreLinks({}), []);
});

test("applications without platform selection preserve the canonical download action", () =>
{
    assert.deepEqual(appStoreLinks({ appStoreUrl: url }), [{ label: "Download on the App Store", url }]);
});

for (const [platform, label] of [["iphone", "iPhone"], ["ipad", "iPad"], ["mac", "Mac"]])
{
    test(`${label} receives its own selected-platform URL`, () =>
    {
        assert.deepEqual(appStoreLinks({ appStoreUrl: url, appStorePlatforms: [platform] }),
            [{ label: `Download for ${label}`, url: `${url}?platform=${platform}` }]);
    });
}

test("platform selection replaces a previous default and preserves unrelated URL parameters", () =>
{
    const links = appStoreLinks({ appStoreUrl: `${url}?platform=mac&l=en`, appStorePlatforms: ["ipad"] });
    assert.equal(links[0].url, `${url}?platform=ipad&l=en`);
});
