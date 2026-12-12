<!-- SPDX-FileCopyrightText: 2026 Outcrop Inc -->
<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- File GUID: 18fe363b-48b8-401f-b063-211d7d3f96dc -->
<!-- AGENT: Align native Contents numbering with the existing document gutter. -->

# Contents section gutter

Issue #158 follows #53 under #2. No pattern required - simple function/class suffices.

1. Parser indexHeading adds sectionNumber from the existing heading token metadata. No new numbering algorithm.
   Update renderer section-numbering and worker tests to assert outline/block parity and stable IDs/titles.
2. NavigationEntry adds an optional sectionNumber, so older/missing fields remain readable. A computed sectionLabel
   returns a display label only for nonempty heading numbers. Add native decoding/parity checks in ReviewSmoke.
3. A shared ContentsEntryLabel(entry:gutterSample:) composes a narrow, trailing-aligned monospaced number gutter
   and a wrapping title. Reserve the same slot for every row. Cap the sample at 12 characters, truncate unusually
   long numbers in the middle, and retain their full accessible label. Keep object rows and the sole title blank.
   ReaderSession caches one gutter sample per outline update. SidebarView reuses the existing showSectionNumbers
   setting and preserves buttons, jumps, hierarchy and native colors. No text/source/anchor changes.
4. MobileSettingsUITests covers enabled/disabled row labels, actual gutter snapshots and Contents jump navigation
   on an isolated Contents.md fixture added by MobileReviewFixture under --contents-gutter-test.
   Existing Scroll.md uses authored Section N headings, so its gutter correctly stays blank. Run iPhone/iPad simulator checks. Extend Mac real-WebKit review for index parity.
5. Update ReaderInformation help, README, issue map/evidence, CHANGELOG, CONVERSATION, entities/concepts/history,
   specs index and Xcode source membership. Verify four builds, Core/renderer, style and repository checks.
   Commit/push directly to main, preserve the owner scheme edit, and prepare a clean signed Mac test candidate.
   Do not change existing Store submissions or mobile distribution artifacts.
