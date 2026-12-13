<!--
SPDX-FileCopyrightText: 2026 Vijai Kalyan
SPDX-FileCopyrightText: 2026 Outcrop Inc
SPDX-License-Identifier: GPL-3.0-or-later
Repository: rapid
File GUID: 4ee0166b-20b5-4909-8da9-39a5ba4f2a56
Created: 2026
COMPONENT: README
PURPOSE: Records the README project specification.
RELATES: PROJECT.md, instructions/WORKFLOW.md
FLOW: Authored source -> component validation -> local result.
-->

<!-- AGENT: Records the README project specification. -->

# Outcrop Inc website

This directory contains the static catalog, support, and legal website for the applications in this
repository.

The site loads the Enterprise Application theme directly from `https://static.outcrop.us`.

The website uses Google Analytics only for aggregate website metrics. The applications do not contain Google
Analytics or app telemetry.

The analytics configuration disables Google signals and advertising personalization. The privacy policy
explains the website data collection and Google Analytics cookies.

The `static.outcrop.us` hostname must be a Custom Domain on the deployed theme Worker. A Domain Name System
CNAME alone does not route the hostname to that Worker.

Remove the existing CNAME before you add the Custom Domain. Cloudflare will create the required Domain Name
System record and certificate.

The Wrangler configuration also disables Wrangler usage metrics and dependency instrumentation for this
project.

The website uses the theme's ThemeToggle, MarketingHero, and SiteFooter components directly from the CDN.

MarketingHero and SiteFooter use their canonical static markup. They require their CDN stylesheets but no
component scripts.

The selected mode uses local browser storage. The preference remains on the visitor's device.

## Structure

```text
src/web/
├── VERSION
├── site.config.json
├── site/
│   ├── index.html
│   ├── apps/cropprint/index.html
│   ├── apps/monoleaf/index.html
│   ├── privacy/index.html
│   ├── terms/index.html
│   ├── support/index.html
│   ├── 404.html
│   ├── _headers
│   ├── robots.txt
│   ├── security.txt
│   ├── .well-known/security.txt
│   ├── llms.txt
│   ├── assets/
│   └── css/
├── scripts/
├── build.sh
├── clean.sh
├── preview.sh
├── deploy.sh
├── package.json
└── wrangler.jsonc
```

The `dist` directory contains generated files. Git ignores this directory.

Run `./clean.sh` to remove `dist`, `.wrangler`, `node_modules`, and macOS metadata. The script preserves all
source files.

## Public settings

Edit `site.config.json` before the first public deployment.

Set these values:

- `organizationName` sets the public publisher name.
- `siteUrl` records the final website address.
- `sourceRepositoryUrl` sets the public source and GitHub Issues addresses.
- `dunsNumber` and `dnbProfileUrl` define the Dun & Bradstreet profile details.
- `washingtonUbiNumber` and `washingtonRegistrationUrl` define the state registration details.
- `legalEffectiveDate` sets the policy and terms effective date.
- `googleAnalyticsId` sets the website-only Google Analytics property.
- `apps` defines each app card and its icon.

The public name is `Outcrop Inc`. The canonical website is `https://outcrop.us`.

The site sends ordinary support, defect, and feature requests to GitHub Issues. Security vulnerabilities use
the repository's private vulnerability reporting form or admin+security@outcrop.us. Both security.txt sources
contain these private reporting contacts.

## App catalog

Add one object to the `apps` array for each application. Point `iconSource` to the app icon in this
repository.

Set `pagePath` to the directory for the app page. Add a long-form page at the same path under `site`.

The build copies the icon into the generated website. The CropPrint card and page use the macOS application
icon.

## Build and test

Run these commands from `src/web`:

```sh
npm install
./build.sh web
```

The build performs these tasks:

1. Generate the pages from the templates and site configuration.
2. Copy each application icon from its asset catalog.
3. Link to the Enterprise Application theme on its Content Delivery Network.
4. Validate local links, required page metadata, and image text alternatives.
5. Validate the approved analytics property and reject unapproved tracking services.
6. Validate the crawler, sitemap, security contact, and AI summary files.

The semantic version, build number, and Git SHA appear in each page footer.

The build number uses the Git commit time in `YYYYMMDDHHMMSS` format. The time is in Coordinated Universal
Time.

Cloudflare supplies the source SHA through `WORKERS_CI_COMMIT_SHA`. Local builds read the same value from Git
and add `-dirty` when needed.

Set `SITE_BUILD_NUMBER` only when a controlled build requires an explicit 14-digit number.

## Local preview

Install the Node.js dependencies once. Then start the Cloudflare development server:

```sh
npm install
./preview.sh
```

Wrangler prints the local address. Press `Ctrl+C` to stop the server.

## Cloudflare deployment

Authenticate Wrangler before the first local deployment:

```sh
npx wrangler login
```

Check the upload without changing Cloudflare:

```sh
./deploy.sh --dry-run
```

Deploy the website:

```sh
./deploy.sh deploy
```

The Wrangler configuration defines both production hostnames:

- `outcrop.us`
- `www.outcrop.us`

Add `outcrop.us` to Cloudflare before the first deployment. Remove conflicting Domain Name System records for
either hostname.

## Cloudflare builds

Cloudflare Workers Builds deploys the website after a successful build from `main`.

The Cloudflare project uses `src/web` as its root directory. It runs `npm run build`, then `npx wrangler
deploy`.

The repository does not use a GitHub Actions workflow to deploy the website.

## Legal review

The privacy policy matches the current local-processing design. The terms and policy are general templates,
not legal advice.

Review the publisher identity, Washington jurisdiction, third-party services, and store behavior before
publication.

## Theme components

MarketingHero provides the responsive home-page introduction and privacy callout layout.

SiteFooter provides organization details, navigation, registration links, legal links, contact details, and
build information on every page.

## Source audit

The [source audit report](../../specs/source-audit.report.md) records the completed review, security boundaries, and verification limits.

Run `npm ci --ignore-scripts` before `npm run lint` to install the locked development tools.
The Undici override pins the security patch used by Wrangler's local tooling.
Recheck that override against upstream requirements when updating Wrangler.

## Published applications

CropPrint is available on the [App Store](https://apps.apple.com/us/app/cropprint/id6808373041) for iPhone and iPad.
The application entry in site.config.json owns its status and appStoreUrl.
The home-page card and product page use those values. The generated-site checker requires both locations to match.
App Store addresses must use HTTPS on apps.apple.com and identify an application.

The component deploy command requires an explicit mode, matching the root command. An empty invocation cannot publish.

## Published Monoleaf

Monoleaf is available for Mac, iPhone and iPad on the [App Store](https://apps.apple.com/us/app/monoleaf/id6837811940).
The public listing and Outcrop Inc publisher were verified on 8 December 2026.
The catalog and product page use the status and appStoreUrl from site.config.json.
Monoleaf also sets appStorePlatforms to iphone, ipad and mac. Each download button selects that platform on Apple's listing.
The canonical URL stays unchanged. Applications without appStorePlatforms retain their single download action.
The crawler summary also links to the same listing. No direct-download package is published by this update.

Public screenshots under site/assets/apps/monoleaf/ include four unchanged Mac synthetic examples
and four unchanged Release133 mobile JPEG captures. The mobile captures are explicitly labeled as Simulator images.
See specs/monoleaf.mobile-store-assets133.json for original capture hashes. No screenshot contains private reading data.
The product page uses the existing application icon through the standard icon-copy step.
Use the [Monoleaf support section](https://outcrop.us/support/#monoleaf) for links to reader support.


## Monoleaf 1.1 website update

The owner confirms the update is distributed. Current Apple lookup verifies 1.1.0 on 13 December 2026.
The product, support and privacy pages now explain optional remote downloads and offline caching.
The guide also covers rendered previews, Contents numbering and saved reading-data exports.
Canonical iPhone, iPad and Mac buttons remain unchanged. Existing screenshots retain their labeled provenance.
See specs/monoleaf.publication110.json for the deployed Cloudflare version and live checks.
