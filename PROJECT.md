<!--
SPDX-FileCopyrightText: 2026 Priya Vijai Kalyan <priyavijai.kalyan2007@proton.me>
SPDX-FileCopyrightText: 2026 Outcrop Inc
SPDX-FileCopyrightText: 2026 Outcrop Inc, WA, USA.
SPDX-License-Identifier: GPL-3.0-or-later
Repository: rapid
File GUID: 855bc0ef-2254-4e32-9d86-ceb21aa1ce2d
Created: 2026
-->

<!-- AGENT: Authoritative project facts, component boundaries, and local command contracts. -->

# rapid project facts

| Fact | Value |
| --- | --- |
| Project | rapid |
| Owner | Outcrop Inc, WA, USA. |
| Application publisher | Outcrop Inc for all applications in this repository. The owner confirmed this release identity on 17 November 2026. |
| Repository | https://github.com/priyavijaikalyan2007/rapid |
| Purpose | Outcrop publishes utilities for Mac, iPhone, and iPad and maintains their guides at [outcrop.us](https://outcrop.us/). |
| Intended users | People who review Markdown documents or prepare photos for print and screen sizes. |
| Processing | Apps process files on the device. Keep AI on the device and avoid dependencies on proprietary online services. |
| Network access | Monoleaf can fetch Markdown and images. CropPrint can download licensed fonts and frames. Neither app uploads local files for processing. |
| Build and test commands | Root build.sh delegates to component builds. Root test.sh validates the repository and selected components. See the command table below. |
| Architecture | Native Swift applications, a bundled Markdown renderer for Monoleaf, and a separate static website. |
| Source locations | Recorded in the component profile linked below |

Component selections are in [PROJECT_PROFILE.md](<PROJECT_PROFILE.md>).
Local refinements are in [ADDITIONAL.md](<ADDITIONAL.md>).
Licensing choices and attribution scope are recorded in the root LICENSE and THIRD_PARTY_NOTICES.md.

## Published applications

[Monoleaf](src/monoleaf/README.md) reads Markdown on macOS 15, iOS 18, and iPadOS 18 or later.
The Mac app supports Apple silicon and Intel. It uses a bundled WebKit renderer and local SQLite reading history.
The owner confirmed publication on 8 December 2026 and distribution of version 1.1.0 on 13 December 2026.
See the [App Store listing](https://apps.apple.com/us/app/monoleaf/id6837811940) and
[release record](specs/monoleaf.publication110.json). Direct distribution remains separate.

[CropPrint](src/cropprint/README.md) crops photos and creates print sheets.
Its Xcode targets support macOS 14 or later and iOS or iPadOS 17 or later.
The source version is in src/cropprint/VERSION.
The macOS scheme is CropPrint. The mobile scheme is CropPrint Mobile.

The owner confirmed publication on 24 October 2026.
The [App Store listing](https://apps.apple.com/us/app/cropprint/id6808373041) identifies iPhone and iPad.

## Website

The public website is a separate static component under src/web.
Its source uses JavaScript, HTML, and CSS. Its build uses Node.js standard-library modules.
Cloudflare Workers Static Assets serves the generated dist directory.
The existing website uses an external theme and website-only Google Analytics.
Native application processing and privacy constraints do not describe website analytics.

## Repository build dependency

Composure development is on hold. The root build and test scripts still include its Mac targets and core tests.
Use the individual app commands below to build or test the published apps independently.
See the [existing technical record](specs/composure.status.md) for earlier work.

## Development prerequisites

Native builds require macOS and a full Xcode installation with the required Apple platforms.
For the full repository build, use an Apple silicon Mac running macOS 26 or later.
Existing CropPrint scripts select /Applications/Xcode.app/Contents/Developer when available.
Repository configuration and search require Python 3.10 or later with SQLite full-text search support.
Repository shell checks require Bats 1.12 or later.
The website and Monoleaf renderer require Node.js. Local setup verified Node.js 26.11.1 and Xcode 27.1.
These observed versions do not establish the oldest supported development-tool versions.
Follow the [maintainer setup](CONTRIBUTING.md#maintainer-source-checks) to install both sets of locked dependencies.

## Root commands

| Command | Result |
| --- | --- |
| ./configure.sh --check | Validates profile selections and instruction routing |
| ./test.sh | Checks the repository, tests all three native components and the renderer, and validates the website |
| ./test.sh repository | Checks profile, knowledge, index helpers, and command contracts |
| ./test.sh cropprint | Runs CropPrint Mac unit tests |
| ./test.sh monoleaf | Builds the renderer and runs its tests and the Swift core tests |
| ./test.sh composure | Runs shared ComposureCore package tests with coverage |
| ./test.sh web | Builds and validates the static website |
| ./build.sh | Runs each component build, including app tests, unsigned native builds, and website validation |
| ./src/monoleaf/build.sh all | Tests Monoleaf and builds unsigned Mac, iPhone, and iPad targets |
| ./src/cropprint/build.sh all | Tests CropPrint, packages the Mac app, and builds mobile targets |
| ./build.sh web | Builds and validates only the website |
| ./src/composure/build.sh all | Tests ComposureCore and compiles active and generic unsigned ARM64 Mac destinations |
| ./package.sh macos | Creates src/cropprint/build/CropPrint-unsigned.zip |
| ./run.sh web | Starts the existing local website preview |
| ./smoke.sh web | Checks generated website files and local links |
| ./deploy.sh --dry-run | Previews the configured website deployment |
| ./deploy.sh deploy | Publishes the website after an explicit deployment request |
| ./clean.sh | Removes generated component output and documented local caches |

Use the [per-app build commands](README.md#build-from-source) for iOS. The root script passes the same mode
to every native component, and the Mac-only component rejects iOS builds.
For signing and distribution, follow the [CropPrint guide](PUBLISHING.md) or
[Monoleaf guide](src/monoleaf/AppStore/README.md).
No local build command implies permission to publish.

## Ownership and records

The owner limits code and documentation contributions to maintainers.
Project-owned software and documentation use GPL-3.0-or-later, including existing project material.
Third-party material retains its required notices.
Project license selection is also recorded in .instructions/INITIALIZATION.json.

Use [SETUP.md](SETUP.md) for the original setup record.
Use [specs/README.md](specs/README.md) for component status and verified results.
Use [agentknowledge/README.md](agentknowledge/README.md) for code navigation and recorded decisions.
