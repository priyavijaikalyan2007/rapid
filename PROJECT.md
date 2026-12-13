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
| Purpose | Utility applications for iOS, iPadOS and macOS users for specialized or niche capabilities. A simple static website for information about the applications and other products the company provides. |
| Intended users | All users. |
| User problem | Solves various utility problems. Completely local, using local foundational models and local on-device capabilities. |
| Expected value | These are utilities. Anyone with the specialized need these applications solve will find them useful. |
| Initial scope | Applications for cropping images in predefined ways, providing emotional intelligence and quotient feedback in meetings and more. |
| Constraints and exclusions | Should always use local foundational models for AI. Should always use on-device capabilities and APIs without requiring any proprietary external system. Open source or creative commons resources downloaded locally are allowed. Privacy and security are key. |
| Build and test commands | Root build.sh delegates to component builds. Root test.sh validates the repository and selected components. See the command table below. |
| Architecture | CropPrint for iOS, iPadOS, and macOS, Composure V1 for macOS, and the outcrop.us static website. |
| Source locations | Recorded in the component profile linked below |

Component selections are in [PROJECT_PROFILE.md](<PROJECT_PROFILE.md>).
Local refinements are in [ADDITIONAL.md](<ADDITIONAL.md>).
Licensing choices and attribution scope are recorded in the root LICENSE and THIRD_PARTY_NOTICES.md.

## Components

CropPrint is an implemented native application under src/cropprint.
Its Xcode targets support macOS 14 or later and iOS or iPadOS 17 or later.
The source version is in src/cropprint/VERSION.
The macOS scheme is CropPrint. The mobile scheme is CropPrint Mobile.

The owner confirmed that CropPrint is published on 24 October 2026.
The App Store listing is https://apps.apple.com/us/app/cropprint/id6808373041.
The listing identifies iPhone and iPad compatibility. Source changes from the audit require their own future app release.

The public website is a separate static component under src/web.
Its source uses JavaScript, HTML, and CSS. Its build uses Node.js standard-library modules.
Cloudflare Workers Static Assets serves the generated dist directory.
The existing website uses an external theme and website-only Google Analytics.
Native application processing and privacy constraints do not describe website analytics.

Composure contains an executable foundation under src/composure.
Its V1 target is macOS 26 or later, using a local ComposureCore Swift package.
The performance reference is an M3/M4 MacBook Air with 16 GB unified memory, using the M3 as the slower baseline.
Existing iPhone/iPad source and Xcode targets remain deferred scaffolding outside V1 build and acceptance gates.
Composure supports Apple silicon Macs only. Both Debug and Release Mac applications use arm64.
The core product goal is automatic, always-on coaching during an explicitly started listening session.
The owner rejected manual help requests as a substitute for automatic coaching.
The application provides privacy onboarding, saved Coaching Profile settings, Prepare mode, speech-asset setup, and content-safe local logging.
Its shared core includes a pure session transition policy and typed, bounded preference storage.
ComposureModels isolates Apple's on-device model, which generates bounded, role-aware preparation from supplied context.
Apple manages the model assets. Evaluation used macOS 26.6.2 and Xcode 27.1 without a pinned model-version identifier.
Preparation input, results, and sessions remain in memory. Model unavailability selects labeled profile-based guidance.
Settings checks speech assets, model availability, and capture permission states without starting audio.
Explicit speech setup uses Apple-managed on-device assets. Mac Debug and Release builds support explicitly started remote coaching.
Separate microphone and selected-application audio feed two on-device speech analyzers and bounded temporary context.
A shared model work slot supports Prepare and sparse live cues. A non-activating native panel provides one cue and Stop.
Speaker attribution remains unknown until route testing supports it. Speaker-dependent detectors remain planned.
A separate Debug dual-stream feasibility check remains available through a launch argument.
An optional Python MLX benchmark compares downloaded models using invented text and Core cue replay.
Its dependencies and weights remain separate from the application. No downloaded candidate passed the adoption gate on 5 November 2026.
The latest comparison added Ministral and Granite. The current recommendation is to stop generic model searches at this checkpoint.
The subsequent two-iteration constrained detector experiment also failed the original quality gate on 6 November 2026.
Its finite-output contract passed, but intervention judgment remained unreliable. No experimental detector entered the native application.
See specs/composure-automatic-detector.results.md and specs/composure-next-decision.md for evidence and the next decision.

Monoleaf is implemented under src/monoleaf with native Mac and iPhone/iPad targets.
Its initial platform floors are macOS 15 and iOS/iPadOS 18. Mac builds support arm64 and x86_64.
It uses a bundled offline WebKit renderer and local SQLite reading history. See specs/monoleaf.status.md for verification limits.
Run ./src/monoleaf/build.sh all for its tests and unsigned platform builds, or ./test.sh monoleaf for component tests.
The owner confirmed Monoleaf publication on 8 December 2026. The public listing confirms Outcrop Inc and iPhone, iPad and Mac compatibility.
The App Store listing is https://apps.apple.com/us/app/monoleaf/id6837811940.

## Development prerequisites

Native builds require macOS and a full Xcode installation with the required Apple platforms.
Existing CropPrint scripts select /Applications/Xcode.app/Contents/Developer when available.
Repository configuration and search require Python 3.10 or later with SQLite full-text search support.
Repository shell checks require Bats 1.12 or later.
Website builds require Node.js. Local setup verified Node.js 26.11.1 and Xcode 27.1.
These observed versions do not establish the oldest supported development-tool versions.
Website preview and deployment require the dependencies from src/web/package-lock.json.

## Root commands

| Command | Result |
| --- | --- |
| ./configure.sh --check | Validates profile selections and instruction routing |
| ./test.sh | Runs repository checks, CropPrint tests, Composure core tests, and website validation |
| ./test.sh repository | Checks profile, knowledge, index helpers, and command contracts |
| ./test.sh cropprint | Runs the existing macOS unit-test command |
| ./test.sh composure | Runs shared ComposureCore package tests with coverage |
| ./test.sh web | Builds and validates the static website |
| ./build.sh | Tests CropPrint, packages macOS, builds mobile targets, and builds the website |
| ./build.sh web | Builds and validates only the website |
| ./src/composure/build.sh all | Tests ComposureCore and compiles active and generic unsigned ARM64 Mac destinations |
| ./package.sh macos | Creates src/cropprint/build/CropPrint-unsigned.zip |
| ./run.sh web | Starts the existing local website preview |
| ./smoke.sh web | Checks generated website files and local links |
| ./deploy.sh --dry-run | Previews the configured website deployment |
| ./deploy.sh deploy | Publishes the website after an explicit deployment request |
| ./clean.sh | Removes generated component output and documented local caches |

Native development uses src/cropprint/CropPrint.xcodeproj and an explicit scheme and device in Xcode.
Publishing, signing, uploads, App Review submission, and releases follow PUBLISHING.md.
No local build command implies permission to publish.

## Ownership and records

The owner limits code and documentation contributions to maintainers.
Project-owned software and documentation use GPL-3.0-or-later, including existing project material.
Third-party material retains its required notices.
Project license selection is also recorded in .instructions/INITIALIZATION.json.

Use [SETUP.md](SETUP.md) for setup completion and remaining owner actions.
Use [specs/README.md](specs/README.md) for component status and verified results.
Use [agentknowledge/README.md](agentknowledge/README.md) for code navigation and recorded decisions.


Monoleaf 1.1.0 is public as of 13 December 2026. The owner confirms approval/distribution and Apple's
current lookup reports 1.1.0. The website reflects optional remote loading and current reading/export
behavior. See specs/monoleaf.publication110.json. Direct-download distribution remains separate.
