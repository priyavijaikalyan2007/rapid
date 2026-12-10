<!-- SPDX-FileCopyrightText: 2026 Outcrop Inc -->
<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- File GUID: 344cf01b-86bd-4494-88a2-738e7fb194d0 -->
<!-- AGENT: Inline Help/About categories and shared standalone information surfaces. -->

# Inline Settings information

The owner accepts build 159 and requests separate Help and About categories with their content directly in Settings.
The existing Information category adds a second navigation step and nested sheets.

No pattern required. SwiftUI composition reuses content without changing reader services or persistence.
ReaderHelpContent: View supplies native help sections. ReaderAboutContent: View supplies version, publisher,
privacy, license and support sections. Neither content view owns navigation, dismissal, fixed sizing or a scroll container.
ReaderSettings places these sections in its existing detail Form. Standalone ReaderHelpView and ReaderAboutView
keep their normal entry points, navigation, scroll behavior and optional Done actions.

## Files and sequence

1. Add failing inline Help/About navigation assertions to apple/MobileUITests/MobileSettingsUITests.swift.
2. Create apple/Shared/ReaderHelpContent.swift and ReaderAboutContent.swift.
3. Update ReaderHelpView.swift and ReaderAboutView.swift to host the shared sections.
4. Replace Information with Help and About in ReaderSettingsCategory.swift and ReaderSettings.swift.
   Remove the obsolete informationSection from ReaderSettings+Sections.swift and the two nested sheet states.
5. Add both new files to Mac/mobile membership in apple/Monoleaf.xcodeproj/project.pbxproj.
6. Verify real phone/tablet category navigation, content visibility, version/publisher and one Settings Done control.
   Run Core/renderer tests, all platform builds, repository checks and source style.
7. Update src/monoleaf/README.md, this plan, specs/monoleaf.settings-information.json,
   specs/monoleaf.status.md, specs/monoleaf.issues.json, agentknowledge/concepts.yaml,
   agentknowledge/decisions.yaml, agentknowledge/history.jsonl, CHANGELOG.md and CONVERSATION.md.
8. Commit and push verified work. Preserve the owner's unrelated scheme edits. Prepare a fresh signed local Mac test build.

Preserve build 159's historical receipt. Do not install over the active owner app, upload, submit or publish websites.
