// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: 8353db20-10ca-4004-919b-1511a493be47
// COMPONENT: Platform-specific App Store navigation
// PURPOSE: Select an Apple platform without changing the canonical application listing.
// RELATES: site-config.mjs, build-site.mjs, check-site.mjs
// FLOW: Validated application metadata -> named platform URLs -> escaped website actions.

/** Public Apple platform selectors supported by the website. */
export const APP_STORE_PLATFORM_LABELS = Object.freeze({ iphone: "iPhone", ipad: "iPad", mac: "Mac" });

/** Return label/url objects from validated app metadata, preserving the existing single-link fallback. */
export function appStoreLinks(app)
{
    if (!app.appStoreUrl)
    {
        return [];
    }
    if (!app.appStorePlatforms)
    {
        return [{ label: "Download on the App Store", url: app.appStoreUrl }];
    }
    return app.appStorePlatforms.map((platform) =>
    {
        const url = new URL(app.appStoreUrl);
        url.searchParams.set("platform", platform);
        return { label: `Download for ${APP_STORE_PLATFORM_LABELS[platform]}`, url: url.href };
    });
}
