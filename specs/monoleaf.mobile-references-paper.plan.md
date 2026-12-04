<!-- SPDX-FileCopyrightText: 2026 Outcrop Inc -->
<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- File GUID: a1815bf8-b839-4308-926c-e4faf26ed393 -->
<!-- AGENT: Single-file reference and fixed-paper mobile correction plan. -->

# Mobile references and paper layout — 5 December 2026

The owner confirmed build126 fixes #84/#85 on both physical platforms. New reports concern the public Welcome/Guide examples opened as a single file and narrow-screen Pages mode. The owner selected fixed paper layout with the complete page scaled to fit width.

## Interfaces and design

No pattern required: existing native session functions and pure paper geometry suffice.
Keep the worker load/range messages, document navigation callback and saved reader preferences.
Paper geometry returns canonical CSS dimensions and a separate fit scale. Paper layout uses canonical dimensions. Only presentation and screen-coordinate conversion use the combined fit/user scale. Print dimensions remain printer points.
A testable document-root helper can recognize a file within app-owned mobile Documents and use its containing folder. Explicit workspace grants take precedence. A single external file stays limited to its file grant and receives clear folder-opening guidance for unavailable siblings.
Keep reference matching in the parser and scope selection in native file/session services. Native views retain thin presentation callbacks.

## Files and sequence

1. Add fail-first geometry/pagination tests in renderer/test/page-layout.test.mjs and host scale tests in renderer/test/host.test.mjs.
2. Add native tests in apple/MobileUITests/MobileReferenceUITests.swift and register that test file in MonoMark.xcodeproj/project.pbxproj. Extend the isolated MobileReviewFixture and prepareScene for an explicit single-file public-reference scenario.
3. Reproduce authored Guide.md, implicit Guide.md and section §2/#2/$2 with actual touch navigation and settings toggles. Add parser coverage only when a matching defect is confirmed.
4. Add apple/Tests/DocumentScopeTests.swift before introducing a core helper in DocumentAccess.swift. Route mobile single-file roots through that helper in ReaderSession.swift. Improve ungranted-sibling guidance in ReaderSession+Navigation.swift when required.
5. Separate canonical paper dimensions and fit scale in renderer/src/page-layout.mjs. Apply presentation scale consistently in renderer/src/host.mjs and reader.css, including measurements, range requests, anchor jumps, pages and zoom. Retain bounded mounted blocks and the fixed scroll regressions.
6. Run relevant fail-first tests, all renderer/core checks, native phone/tablet flows, actual WebKit page-size/line-wrap checks, source style, repository checks and unsigned platform builds.
7. Update CHANGELOG.md, CONVERSATION.md, monomark.status.md, monomark.issues.json, the verification receipt and agentknowledge. Commit/push verified fixes separately from the closed prior defects.
8. Prepare a clean local signed candidate for owner retest. Do not upload or submit mobile builds. Preserve the owner-edited Mac test scheme and the submitted Mac111 artifact.

## Accepted viewing behavior

The selected paper size determines line wrapping, margins and pagination. A narrower display scales text, tables and diagrams together. Device pixel scale affects sharpness rather than paper dimensions. Screen rotation and reader zoom change viewing scale without changing the selected paper layout. Page counts remain estimates for unmeasured blocks and oversized objects retain the existing expanded-sheet behavior.

## Evidence-driven refinements

A corrected native test proves reference settings work. App-owned sibling scope enables matching, but touch navigation still opens the hover preview instead of following a link. Native snapshots show the preview containing the companion document. Add a failing touch/focus event regression before changing preview dispatch. Touch taps navigate directly. Mouse hover and keyboard focus retain previews.

Actual WebKit clamps text size under CSS zoom on narrow pages. The first prototype still gives different page assignments. A compositor transform preserves the canonical font and produces the same first-page content at both widths. Add a lightweight stage around the existing main element in renderer/index.html. Its scaled bounds reserve document scroll space. Keep the main element and selection/event contracts intact. Update renderer/reader.css for the stage, transform origin and unscaled print layout.

## Native and paper baseline

All twelve selected native executions pass after the touch-preview and paper fixes.
The captured iPad page shows an empty Files list despite known app-owned siblings.
Add a failing native listing test before loading the adopted local folder into Files.
Keep this correction limited to the same resolved local scope.

One renderer resource check encountered a generated-output race during a native build.
Run renderer tests after native compilation finishes. Do not change the resource assertion.

## Final source verification

All 150 renderer tests and 154 Swift tests pass.
The repository checks pass all 105 Python tests and 56 Bats checks.
Source style and four unsigned platform builds pass.
Six native cases pass on each Simulator.
The final sibling/list run adds three passing cases on each Simulator.
Seven distinct scenarios have passing results per platform through these runs.
Captured phone/tablet paper screenshots show the same first eight paragraphs.
Proceed with a clean signed local candidate and owner retest.

## Signed candidate

Clean commit c1d79b9 produces Monoleaf 1.0.0 build 129.
Both local Store and device-testing exports verify.
The iPad now reports build 129 after a normal app update.
The iPhone remains locked and cannot mount its developer image.
Ask the owner to unlock it before the normal update.
Keep #86 and #87 open for exact Release owner confirmation.
