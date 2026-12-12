<!-- SPDX-FileCopyrightText: 2026 Outcrop Inc -->
<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- File GUID: 0133fd72-fc62-4313-be6c-1c3a0007d2f7 -->
<!-- AGENT: Bounded rendered preview and persistence implementation plan. -->

# Rendered link previews

Issue #157, parent #2. No pattern required - simple function/class suffices.

1. PreviewLoader retains bounded raw Markdown instead of flattening lines. Preserve access and provider limits.
2. Parser preview mode hides complete/truncated comments and front matter. Worker previews use a throwaway index.
   Limit input to 16 KiB, blocks to 120, output to 256 KiB. Preserve the current document index and source stamp.
3. Sanitize preview HTML. Render math and highlighted code. Show image descriptions and diagram source without
   fetching resources on hover. Resolve preview links against the target file and retain native access checks.
4. LinkPreview controller owns requested dimensions, viewport fitting, scrollable content and pointer/keyboard
   resize events. Dismissal stays in host. Correlate native/worker responses with a monotonically increasing ID.
   Counter document zoom so controls and geometry remain stable. Do not persist temporary screen fitting.
5. LinkPreviewPreferences and LinkPreviewSettings store app-wide defaults and optional remembered dimensions.
   Navigation settings exposes width, height, remember-last-size and reset. Synchronize open sessions through
   the existing settings pattern without changing per-file reader preferences or reading history.
6. Add failing Core/parser/worker/geometry regressions before production changes. Verify stale responses,
   preview selection, scrolling and resizing, persistence, access boundaries and actual WebKit zoom geometry.
   Run all component builds, style and repository checks. Record evidence and close implementation separately
   from release. Preserve the owner's UITest scheme edit and existing Store submissions.
