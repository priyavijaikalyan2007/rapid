<!-- SPDX-FileCopyrightText: 2026 Outcrop Inc -->
<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- File GUID: 83c2d90c-7e0a-4d17-8ad2-c966a8d2be08 -->
<!-- AGENT: Durable preferred sidebar widths separate from constrained presentation. -->

# Remember sidebar widths

Extend Remember Sidebar Layout to optional left/right widths. Keep old payloads readable. Remember widths
per existing file/workspace scope. Only user divider drags replace them. Automatic resize, collapse, layout
or restoration must preserve preferred widths and visibility. When space returns, restore the preferred layout.

No pattern required - simple function/class suffices. SidebarLayout owns optional normalized widths.
A pure SidebarSizing policy computes temporary widths and visibility from the window budget, reserving
readable document space. ReaderSession owns preferred metadata and effective presentation separately.
Native SwiftUI columns retain flexible bounds. A small NSViewRepresentable probe locates its public
NSSplitView ancestor, applies preferred positions once per configuration, and observes native notifications.
NSSplitViewUserResizeKey distinguishes user drags from automatic resizing. Do not replace native delegates,
use private APIs, poll continuously, or install global input hooks. Remove observers with their owning view.

New files: Core/SidebarSizing.swift, Tests/SidebarSizingTests.swift, Mac/SidebarWidthProbe.swift,
Mac/SidebarWidthView.swift, Mac/ReviewSidebarWidthSmoke.swift.
Modify Core/SidebarLayout.swift, AnnotationController.swift, ReaderInformation.swift;
Shared/ReaderSession.swift, ReaderSession+Sidebars.swift, ReaderView.swift, SidebarRestorationOptions.swift;
Mac/ReaderWindowController.swift, ReviewSidebarSmoke.swift, ReviewLifecycleSmoke.swift,
ReviewSettingsRelaunchSmoke.swift; Tests/SidebarLayoutTests.swift; native project memberships and task records.

Write failing serialization and sizing contracts first. Verify preferred, fallback and collapsed widths,
re-expansion, user-only recording, file/workspace visibility changes preserving widths, and process restart.
Exercise real native split views and probes. Run source, component/platform and repository checks. Preserve
the owner's scheme edit and commit verified work to main. Prepare a signed local test build. Publishing,
upload, notarization and owner app replacement remain separate.

References: [native resize notification](https://developer.apple.com/documentation/appkit/nssplitview/didresizesubviewsnotification),
[arranged panes](https://developer.apple.com/documentation/appkit/nssplitview/arrangedsubviews), and
[flexible inspector widths](https://developer.apple.com/documentation/swiftui/view/inspectorcolumnwidth(min:ideal:max:)).
