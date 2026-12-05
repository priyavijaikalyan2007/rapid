<!-- SPDX-FileCopyrightText: 2026 Outcrop Inc -->
<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- File GUID: bfec674d-8c9a-4309-b4fb-8f902c10d89a -->
<!-- AGENT: Adaptive mobile quick-access toolbar plan. -->

# Mobile reading toolbar — 5 December 2026

The owner confirms the build129 reference and paper fixes work. Close #86/#87 with that report.
The owner requests direct access to frequent navigation, sidebars, layout and zoom, especially on iPad.
The current toolbar uses the same compact arrangement on both platforms.

## Design and interfaces

No pattern required. Existing session navigation and native toolbar builders suffice.
Use regular horizontal space for an expanded iPad toolbar. Compact windows use a smaller top bar and bottom reading toolbar.
Keep Back, Forward and the left sidebar directly accessible. Keep the existing Notes/Annotations control visible.
Expose a one-tap Pages/Pageless switch and a zoom-level menu on both layouts.
iPad also gets direct Zoom In and Zoom Out controls. Retain export, settings and less-used actions in Document Actions.
Use native labels, symbols, accessibility values and disabled states. Keep the established keyboard mappings.

Expose read-only navigation availability from ReaderSession and publish its navigation index.
Publish the current reader zoom. Add session methods setReaderZoom(Double) and changeReaderZoom(Double).
The renderer's zoom command accepts an optional absolute scale while preserving its existing relative value contract.
Zoom values stay within the existing 0.5–3 range. Paged zoom remains relative to fitted width.
A native toolbar zoom resets additional WebKit pinch magnification before applying the requested reader scale.
UI controls dispatch session actions. Bounds and actual rendering remain in the existing services and renderer.

## Files and verification

1. Add fail-first native cases in apple/MobileUITests/MobileToolbarUITests.swift and register the test source in MonoMark.xcodeproj/project.pbxproj.
2. Add fail-first absolute/invalid zoom cases in renderer/test/host.test.mjs before editing renderer/src/host.mjs.
3. Update Mobile/MobileReaderToolbar.swift and Shared/ReaderSession.swift plus ReaderSession+Navigation.swift.
4. Exercise direct history navigation, both sidebars, layout, zoom presets/limits and phone landscape.
5. Capture actual phone and smaller-width iPad screenshots before declaring the layout usable.
6. Run renderer/core checks, appropriate native regressions, platform builds and source style. Serialize renderer checks after native resource generation.
7. Update CONVERSATION.md, CHANGELOG.md, monomark.status.md, monomark.issues.json, verification receipts and agentknowledge.
8. Commit/push verified changes and prepare a clean signed local test candidate. Preserve the owner-edited Mac scheme and submitted Mac111.

Apple toolbar guidance recommends convenient access to frequent controls. Use native toolbar placements rather than a custom bar.
Reference: https://developer.apple.com/design/human-interface-guidelines/toolbars
No mobile upload or submission is authorized.
