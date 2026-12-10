<!-- SPDX-FileCopyrightText: 2026 Outcrop Inc -->
<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- File GUID: 2e28c22f-2207-458e-98aa-46a150da70dd -->
<!-- AGENT: Native library layout review and verification evidence. -->

# Native reading-library layout review

The current native Start, library file list and library workspace list were captured before edits.
All comparison data is synthetic. Capture paths are local, ignored verification artifacts.

| Step | Observed problem | Implemented change | Evidence |
| --- | --- | --- | --- |
| Open Start | Tiny actions stretch across large screens, with weak file/folder distinction | Bound content width, use an icon/header and horizontal actions, separate folder cards and file rows | Before 516475A5; after 2A59E05C |
| Open Reading Library > Files | Full sandbox paths dominate filenames | Show document icons, filename, short folder context and distinct saved-data badges | Before 6C3F1F54; after D7AAF227 |
| Open Reading Library > Workspaces | Folder rows resemble file rows | Use adaptive folder cards, selected checkmarks and saved-data counts | Before 79A3EB49; after 16E01399 |
| Open workspace switcher | Long menu rows hide folder identity | Use searchable native folder-card popover/sheet | Dark tablet CB762ADB and phone 6982B6D5 |

The complete filenames and directories are recorded in `monoleaf.library-layout.json` and each capture manifest.
The same iPad portrait fixture steps provide the before/after comparison. All images were inspected.
The first grid inside a List produced an oversized accessibility tap area. The unchanged card-tap assertion
caught the defect. A separate native scroll container fixes the hit area, and the real navigation check passes.

Six iPad cases and five small-phone cases pass across the library, sidebar, cleanup preference and dark picker.
The iPad-only comparison case skips on the phone. Note search, note recovery, previous tabs, and selected Start
remain intact. Native Mac CUA also confirms bounded Start content and text sidebar controls. Existing source
and repository checks pass. These checks do not replace physical VoiceOver or hardware keyboard acceptance.
