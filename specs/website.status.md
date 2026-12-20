<!--
SPDX-FileCopyrightText: 2026 Outcrop Inc, WA, USA.
SPDX-License-Identifier: GPL-3.0-or-later
Repository: rapid
File GUID: ec57d9ae-87d3-46d0-b9a8-69798da26464
Created: 2026
-->

<!-- AGENT: Records local website validation separately from deployment. -->

# Website status

## Repository move on 20 December 2026

The [website repository](https://github.com/priyavijaikalyan2007/website) now owns the site.
Its local commit `527edde` imports Rapid revision `62e12b8`. See WEBSITE_HANDOFF.md in that repository.
The website includes copies of both app icons and the expected hashes of the four mobile screenshots.
The source, configuration, generator, URL checks and deployment tools live under its src/web directory.

A fresh clone of the website commit passed 60 Node tests and validated seven pages.
All 28 generated files matched the previous build apart from the Git revision and timestamp in the page footers.
The component also passed ESLint and three Bats checks. The move did not change Cloudflare settings.
Earlier records below describe the site before the move.

## Public site on 13 December 2026

The [catalog](https://outcrop.us/) links to [Monoleaf](https://outcrop.us/apps/monoleaf/)
and [CropPrint](https://outcrop.us/apps/cropprint/).
The deployed Monoleaf guide covers version 1.1, including remote content, offline reading, previews, and exports.
The [publication record](monoleaf.publication110.json) includes the deployed revision and verification results.
Use [Monoleaf support](https://outcrop.us/support/#monoleaf) for current links.

## Original setup on 23 October 2026

The website source and Cloudflare configuration exist under src/web.
The source includes the application catalog, CropPrint page, support, privacy, terms, and an error page.
The site uses an external theme and website-only Google Analytics, as documented in its existing README.
The native applications do not use the website's analytics configuration.

The local website build passed and validated six HTML files on 23 October 2026.
The checks cover required markup, local links, copied icons, and configured analytics markup.
These checks do not load external theme assets or verify production rendering.
No production deployment occurred during this setup task.

The owner enabled GitHub private vulnerability reporting during setup.
The GitHub API confirmed that it is enabled on 23 October 2026.
Both security.txt sources now use the private report form and the owner-provided contact address.
These source changes are local. The deployed website still needs an explicitly requested deployment.

## Source audit on 24 October 2026

The source audit completed on 24 October 2026. Website configuration and browser-state tests passed all 23 cases.
The generated site passed all six HTML-page checks. The updated development-tool lockfile reported zero audit vulnerabilities.
No deployment or production-rendering verification occurred. See the [audit report](source-audit.report.md).

## Published CropPrint listing on 24 October 2026

The source audit completed and was committed as c6799c5 before the release-status update.
The owner confirmed publication and supplied the App Store address.
The Apple listing identifies CropPrint and lists iPhone and iPad compatibility.
The home-page card and product page now show availability and the App Store download action.
The configuration is the single source for the status and address.

All 32 website tests, the six-page generated-site check, and JavaScript lint passed.
A negative generated-site fixture confirmed that a missing product download link fails validation.
These website changes remain local until an authorized push and deployment.
The update did not build or publish a new native application release.

The component deployment script now requires deploy or --dry-run explicitly. The npm deploy command passes deploy explicitly.
The repository suite passed 12 Python tests and 27 Bats tests after this guard change.

## Monoleaf catalog and reading guide — 23 November 2026

Task #76, parent #65, adds Monoleaf to the catalog and /apps/monoleaf/. The guide covers navigation, rich Markdown, local highlights/comments/Notes and explicit exports. It uses the current icon and four unchanged public synthetic screenshots. The catalog owns the pending-review status. No Monoleaf download is advertised. Mobile availability remains planned. Both #monoleaf and historical #monomark support anchors work. Sitemap, AI summary and shared footer include the product.

Four new publication regressions failed first, then passed. All 36 website tests, seven generated HTML pages and JavaScript lint pass. An isolated Chrome profile rendered desktop 1440px and phone 390px layouts, light/dark themes, loaded images/theme styles, and no horizontal overflow. Captures were visually reviewed. Production deployment and remote checks follow the source commit.

Published the verified 3b223d0 source through the existing explicit deployment command. Cloudflare version 5713db86-4332-4d28-bd14-0cfe1e5f7e37 serves both domains. All 13 live HTTPS checks pass. The four screenshots and app icon match source bytes. The product/home pages show the expected source revision and pending-review status. Current/historical support anchors work. No Monoleaf download link or public app release was added. See monoleaf.website-deployment.json.
