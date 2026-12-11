<!-- SPDX-FileCopyrightText: 2026 Outcrop Inc -->
<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- File GUID: 325902fe-2177-4192-92c8-fc9d77710a7f -->
<!-- AGENT: Canonical Monoleaf source layout, reading-data migration and native settings navigation. -->

# Monoleaf naming and settings

The owner requests one canonical Monoleaf name, src/monoleaf beside the other apps, a Monoleaf reading-data
folder and category-based native settings. This work supersedes the prepared build 154 release decision.
Preserve existing reading data and the owner's separate Xcode scheme edits. Keep live personal data untouched during QA.

## Plan and file inventory

The companion monoleaf.naming-settings.files.json lists every source move, reference review and planned new file.
Update that inventory if implementation introduces another file. Keep separate logical commits for storage,
source layout/naming and settings navigation. Update current specs, profile, project facts, scripts, tests,
knowledge anchors and documentation. Preserve immutable historical build payloads and append-only records.

No pattern required. Small storage functions and native SwiftUI composition suffice.
Existing native adapters remain thin. Migration and path changes belong in the testable Core package.

1. Run the existing renderer, Core and repository tests as the refactoring baseline.
2. Add failing synthetic migration tests for fresh setup, existing databases, imported paths, restart,
   marker recovery, canonical/legacy collisions and failure preservation. Add a Help regression for the new path.
3. Implement ReadingDataDirectory.prepare(in:) throws -> URL and canonical(in:) -> URL.
   Move the whole legacy directory before opening app databases. A durable migration marker enables retry.
   ReadingDataRelocator rewrites only app-owned path prefixes in bounded SQLite batches.
   ReadingState.relocated(from:to:) updates restored local paths and keeps external paths/bookmark bytes unchanged.
   Existing app preferences retain their neutral UserDefaults keys and published bundle identifier.
4. Verify failure paths before integrating the resolver into ReaderSession, AnnotationController and WorkspaceLibrary.
   A failed migration must not create a separate empty personal store. Help displays the actual canonical location.
5. Add failing repository contracts for src/monoleaf and canonical build/test/clean commands.
   Move the source, rename targets/modules/internal renderer names and adjust relative roots.
   Rename current specs and tools. Keep old schema/URL recognition only at compatibility boundaries.
   New exported markers use monoleaf. Old exports must remain replaceable without duplication or lost source.
6. Rebase the owner's scheme rename mechanically against its HEAD version. Stage only the baseline rename.
   Preserve the owner configuration delta at the new path as unstaged work.
7. Add native settings tests before replacing the long Form. Use a category list and focused detail pages.
   Categories cover Appearance, Reading layout, Fonts, Text size, Navigation, Tables, Remote content, History and Information.
   Keep automatic saves, palette controls, reset behavior, keyboard navigation and Done available.
   Use NavigationSplitView on Mac/iPad. Compact mobile sizes use the platform's collapsed navigation stack.
8. Run renderer/Core tests, all four platform builds, repository checks, source style and focused phone/tablet UI checks.
   Inspect synthetic Mac settings without changing the owner's active reading session.
9. File and update GitHub child issues. Commit and push verified work. Record exact results and remaining release gates.
   Build 154 is superseded. Prepare a new signed candidate after source completion. Do not upload the old build.

## Compatibility boundary

Apple prevents changing the bundle identifier after an app build is uploaded.
Retain the published identifier for App Store updates and sandbox access.
Use Monoleaf for active paths and visible names. Keep previous names only where migration, legacy links,
legacy exported sections or immutable historical evidence requires them.

Reference: https://developer.apple.com/help/app-store-connect/reference/app-information/app-information/
Native layout: https://developer.apple.com/documentation/swiftui/navigationsplitview
