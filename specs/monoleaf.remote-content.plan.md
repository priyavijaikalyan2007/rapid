<!-- SPDX-FileCopyrightText: 2026 Outcrop Inc -->
<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- File GUID: 0b05719c-85a4-4121-9629-3973b44d10d1 -->
<!-- AGENT: Remote reading resources and independent network controls. -->

# Remote content and offline reading

The owner accepts lazy cached images, clicked Markdown links in new tabs, relative remote URL resolution,
and cached offline reading. Add a separate app-wide remote-loading switch. Keep local files independent.
Remote loading defaults on. Off denies remote content, including cached remote resources.
Offline mode defaults off. When enabled, remote content uses existing cached copies without network access.
Settings persist independently of document preferences and synchronize across open windows and tabs.

## Interfaces and files

Add Core/RemoteLoadingPolicy.swift: Codable value with enabled/offline flags and requireEnabled().
Add Core/RemoteContentSettings.swift: main-actor ObservableObject policy, injected optional UserDefaults,
and change notification. Shared/RemoteContentOptions.swift supplies two native toggles.
ReaderSession owns a settings adapter. Existing isolated test domains stay isolated.

Extend Core/RemoteMarkdownLoader.load with policy and preferCached inputs.
Persist normalized source URL beside each imported document. origin(of:cache:) trusts only validated imports.
Offline opens the existing UTF-8 copy. A disabled policy fails before any cache/network access.
Extend Core/RemoteMarkdownLocation with resource(_:relativeTo:) and markdownLink(_:relativeTo:) functions.
Relative URLs use the original HTTPS source, including GitHub raw mapping. Preserve clicked section fragments.

Add Core/RemoteImageLoader.swift: actor, at most four active transfers, 20 MiB encoded/20 million pixel limits,
a bounded 128 MiB/512-file disk cache, injectable URLSession, policy gates and native ImageIO validation.
Return validated raster bytes and MIME type. Existing generated SVG diagrams stay unchanged.
Use the existing custom-scheme ResourceHandler as the resource proxy. Keep renderer CSP network restrictions.
No pattern required beyond that existing adapter. Simple policy/location functions and a cache actor suffice.

Modify Shared/ResourceHandler.swift to proxy HTTPS images through native policy/cache handling.
Captured document identity and task cancellation prevent stale responses. Policy changes cancel active remote requests.
Modify renderer/src/sanitizer.mjs to route HTTPS image addresses through the native custom scheme.
Keep lazy image loading in rich-content.mjs and refresh visible image URLs after a policy change.
Modify renderer/src/host.mjs only for the image refresh command. Add focused renderer regressions.

Modify Shared/ReaderSession+Import.swift and ReaderSession+Navigation.swift for policy-aware imports,
remote-source resolution and clicked remote Markdown in a new tab. Preserve fragments and ordinary browser links.
ReaderSession cancels imports when policy changes. Resource handling reevaluates policy for every request.
Modify ReaderSettings.swift, RemoteImportView.swift and Core/ReaderInformation.swift for native controls/help.
Register new native files in MonoMark.xcodeproj/project.pbxproj. Preserve the owner's separate test scheme.

## Tests before implementation

Add Tests/RemoteContentTests.swift for settings persistence/synchronization, policy gates, relative URLs,
source provenance, cache-only Markdown, image caching/limits/type validation and disabled requests.
Use StubMarkdownProtocol for deterministic no-network tests. Add renderer/test/remote-images.test.mjs
and revise the existing blocked-HTTPS assertion to expect custom-scheme routing. Keep unsupported protocols denied.
Run targeted tests red before implementation. Run all renderer/Core tests, four platform builds and source style.
Exercise actual phone/tablet settings and local reading through isolated native UI fixtures when possible.
Track source, failures, final counts and unavailable acceptance in application-specific receipts and GitHub.
No App Store upload, submission or website deployment is authorized by this work.

Use Core/RemoteDownload.swift for the existing bounded HTTPS byte stream shared by Markdown and images.
Its data(from:maximumBytes:types:session:) interface validates HTTP status, MIME, size and cancellation.
The existing loader regression suite is the refactoring baseline. Run it after extraction.

Native acceptance uses DEBUG-only MobileReviewFixture cached remote documents/images in the existing isolated store.
Modify Mobile/MobileReviewFixture.swift and MobileUITests/MobileReaderUITests.swift for a remote-content fixture,
persisted master switch and cached relative-image/Markdown navigation. No live network or personal files are needed.

## Opt-in live import acceptance

Add MobileUITests/LiveRemoteMarkdownUITests.swift and register it only in the mobile UI-test target.
The test requires MONOLEAF_LIVE_MARKDOWN_URL in the test-runner environment and otherwise skips.
Use Xcode's documented TEST_RUNNER_ prefix to provide that value explicitly.
Import GitHub's public markup README through the actual URL form, verify rendered content and a separate tab,
and retain a public-fixture screenshot. Normal offline regression runs make no new network requests.
No production behavior changes are needed for this acceptance test.
