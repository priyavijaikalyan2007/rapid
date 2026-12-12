<!-- SPDX-FileCopyrightText: 2026 Outcrop Inc -->
<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- File GUID: fbb13139-ac09-4835-bf43-d3091a9b8669 -->
<!-- AGENT: Route the Mac About menu through the existing Settings surface. -->

# About menu routing

Route About Monoleaf to Settings > About, matching the existing Help action. Reuse an open Settings
sheet and select the requested category. With no reader window, create a Start window. Remove the
unused standalone information-window builder and its retained controller dictionary. Do not change
mobile Settings or the submitted build204 artifacts.

No pattern required - simple function/class suffices. A private AppDelegate.showInformationCategory(_:
ReaderSettingsCategory) helper selects the category and opens/focuses Settings. showAbout(_:) and
showHelp(_:) remain the standard Objective-C menu entry points.

Files: Mac/AppDelegate+Information.swift, Mac/AppDelegate.swift, Mac/ReviewLifecycleSmoke.swift, and
plan/evidence/issue/status/change/conversation/knowledge records. Add native regressions first for About,
Help, selection changes in an existing sheet, actual sheet size and the no-window launch path. Run the
new lifecycle regression red, implement, then run native lifecycle, all component builds, style and
repository checks. Commit and push separately. Prepare a clean signed Mac test build for inspection.
Do not cancel review or replace the uploaded build204 without a concrete replacement and release decision.
