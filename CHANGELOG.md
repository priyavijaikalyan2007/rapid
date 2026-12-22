<!--
SPDX-FileCopyrightText: 2026 Outcrop Inc, WA, USA.
SPDX-License-Identifier: GPL-3.0-or-later
Repository: rapid
File GUID: c2ac0b0d-fd32-4bf6-b1a8-610f3553042d
Created: 2026
-->

<!-- AGENT: Records user-visible repository and application changes from this setup onward. -->

# Changelog

## 22 December 2026

### Fixed

Monoleaf keeps highlights in formatted lists and stops reporting comments as unattached while checking them or scrolling.

## 20 December 2026

### Changed

Outcrop moved the website to its own repository. Rapid now builds and tests only the active apps and their tools.

### Fixed

Monoleaf keeps text selection inside the document column and excludes line numbers, section labels and page margins.

## 19 December 2026

The Monoleaf Reading Library now explains a conflict between two reading folders.
It shows an empty result only after a successful query.

Monoleaf now shares one release version and build number across Mac, iPhone, iPad and the Share extension.
The build stops before signing if the release settings disagree.

## 18 December 2026

### Added

- Hide or replace section numbers in Monoleaf on Mac, iPhone and iPad without changing the original Markdown.
- Choose a numbering preset or customize all six levels and appendix labels in Reading layout.

### Changed

- Monoleaf shows generated numbers inline by default. The optional gutter aligns numbers to the left. Settings previews both placements.

## 16 December 2026

### Changed

- Exclude paused Composure work from shared builds, tests, cleanup, and style checks.

## 15 December 2026

### Fixed

- Add Monoleaf to Share on iPhone and iPad for Markdown files and links, including GitHub file pages.
- Register Monoleaf separately for Markdown and plain text so Files can offer a Markdown default.

## 13 December 2026

### Changed

- Update the repository guide for Monoleaf and CropPrint, including download links, app builds, and export settings.
- Update Monoleaf website guides for published 1.1, optional remote downloads, rendered previews and reading-data exports.

## 12 December 2026

### Added

- Monoleaf Contents now shows matching automatic section numbers in an aligned gutter under the existing section-number setting.


- Monoleaf link previews now render bounded Markdown and hide comments and front matter. Content scrolls independently.
  Pointer and keyboard resizing share saved default dimensions and a remember-last-size choice in Navigation settings.
  Smaller viewports temporarily fit the box without overwriting its preferred size. Previews retain native link access checks.


- Show optional automatic section numbers in the gutter without changing Markdown, heading text or links.
- Export complete annotations and notes inside Markdown quotation boxes. Configure saved border width and light/dark box colors in Settings > Annotations.

### Fixed

- Reuse saved current-file export permission when an older tab lacks the grant in memory. Clarify that Ask every time controls cleanup.
- Remember export content, metadata, placement and destination choices across dialog and app launches.
- Open Settings > About from About Monoleaf, matching Help and avoiding a collapsed standalone window.

## 11 December 2026

### Changed

- Make Mac window position and size restoration separate opt-in settings. Both default off, so launches maximize.

### Fixed

- Preserve explicit export permission when another tab saves a newer reading checkpoint.
- Export reading data directly to the current file and retain explicit write permission for later exports.
- Use existing-file authorization when macOS needs access, without Save/overwrite confirmation.

- Restore reading locations through one Back/Forward history for section jumps and document changes.

- Remember preferred sidebar widths and restore them after temporary narrowing or collapse.
- Keep resize persistence separate from automatic layout changes and preserve widths through sidebar tab changes.

- Restore both sidebar visibility states and selected tabs per workspace or standalone file.
- Preserve sidebar layout through mobile tab changes and reject stale native inspector transitions.

- Remember regular Mac window size and position when the corresponding restoration settings are enabled.

- Honor explicit table border widths, including hairlines and zero, when enhanced contrast is active.

- Refresh app defaults before opening Settings in an existing Start session.
- Dismiss Settings without overwriting newer defaults with untouched values from an older session.
- Load reader preferences even when reading-history storage is unavailable.

## 10 December 2026

### Fixed

- Reflow narrow sidebar navigation into two text rows instead of hiding labels behind icons.

- Reserve Settings footer space so table contrast guidance stays fully visible at the scroll limit.

- Install locked Markdown renderer tools before clean GitHub application builds.

- Match About branding to the actual Monoleaf icon and use a compatible slab-serif title.

- Persist spacing, fonts, table and inspector edits without relying on Settings view lifetime.
- Restore newer document checkpoints instead of stale tab settings and preserve app defaults during restoration.

- Avoid formatter-version differences in the mobile device-family build assertion.

- Restrict workflow tokens, validate complete website URL/CSP records, and parse diagram styles through DOMPurify.

- Patch website tooling and hashed benchmark dependencies against the current dependency advisories.

- Add an independent table header styling switch and clarify its color controls.
- Keep author/device labels editable with recording off and preserve spaces during typing and relaunch.

### Changed

- Present workspaces as folder cards and history/library files as clear file rows in a bounded native layout.
- Add a searchable folder-card workspace picker that adapts to phone, tablet and Mac.

- Add selective post-write cleanup choices, conflict protection and Undo for exported app reading data.

- Add direct toolbar Light/Dark switching and native menu access to System appearance on every platform.

- Add Blue / Amber, Grayscale and High Contrast reader/table palettes, 7:1 enhanced text contrast and live system contrast support.

- Restore previous document tabs behind a selected Start page on normal launch.
- Add a paged saved-reading library and separate note/annotation file badges.

- Structure annotation cards with exact quotations, resizable comments, independent inspector fonts and visible bulk actions.
- Add confirmed annotation clearing with Undo and optional entered author/device labels and export metadata.

- Add table region colors, footer/edge-column emphasis, independent borders and character spacing controls.
- Route the Mac Help menu directly to the Settings Help category.

- Show Help and About directly in separate Settings categories and share their content with Mac menu windows.

- Organize Settings into native categories with split panes on Mac/iPad and stacked navigation on compact mobile screens.

- Move Monoleaf to src/monoleaf and standardize active project, module, renderer and command names.

### Fixed

- Migrate existing reading data to the Monoleaf folder and preserve imported-document paths and local notes.

## 9 December 2026

### Added

- Added independent app-wide remote-loading and offline controls.
- Added lazy cached remote raster images and source-relative Markdown links that open in new tabs.
- Added explicit Markdown URL import, a foreground Shortcuts share action, and local cached web documents.
- Added Mac Markdown-default selection and Finder file/folder Services actions.
- Grouped installed monospaced fonts before other font families.
- Added quick selection highlight/comment actions, annotation counts, numbers, and separators.

### Fixed

- Adapted sidebar navigation to narrow widths through text segments, icon segments, and a menu fallback.
- Dismissed link previews after the pointer leaves the link and preview.
- Preserved multiline comment typing through native text storage and metadata-only comment updates.
- Centered annotation destinations in the document and inspector when possible.

### Changed

- Reconciled Monoleaf issue status with publication and verification records.
- Prepared version 1.1.0 metadata for both Apple platforms and verified native Mac reading controls.
- Bundled public store examples so signed screenshot capture works within the existing sandbox.

## 5 December 2026

### Added

- Added direct iPad navigation, sidebar, layout and zoom controls.
- Added a compact iPhone reading toolbar and zoom presets that preserve each document's zoom.

### Fixed

- Made touch links navigate on the first tap while preserving mouse and keyboard previews.
- Resolved sibling links and Files entries for single files in Monoleaf's mobile Documents folder.
- Preserved paper dimensions and line wrapping when fitting complete pages to narrow screens.
- Removed viewing transforms during printing.

## 4 December 2026

### Changed

- Updated the bundled Monoleaf DOMPurify dependency to 3.5.1.

### Fixed

- Restored Monoleaf mobile Open File through one file/folder picker presenter.
- Retained rendered content during scrolling and removed repeated position corrections that caused flicker near document ends.

## 23 November 2026

### Added

- Prepared the Monoleaf iPhone/iPad icon, shared store identity and local-only mobile archive command.

- Added the Monoleaf website catalog entry, product guide and public screenshots while Mac App Store review is pending.

### Fixed

- Preserved heading destinations when Monoleaf opens a document tab and kept reading offsets stable through viewport changes.

- Restored the Monoleaf iPad notes inspector and kept phone dialogs and Notes usable in landscape.
- Enlarged artifact copy controls for touch and made equation controls focusable.
- Made Monoleaf local export destinations available in Files without a cloud account.

- Restored the Monoleaf phone start screen and kept primary document actions reachable in compact layouts.
- Bound each mobile document tab to its own renderer and configured navigation callbacks for every tab.

- Added the current Monoleaf support anchor while preserving links that use the former app name.

## 22 November 2026

### Changed

- Renamed the application to Monoleaf while retaining existing document data, bundle identity, and generated-section markers.

### Fixed

- Cleared stale Monoleaf build products and test caches while protecting source, dependencies and external data from cleanup.
- Made root cleanup reject unsupported arguments and show help without deleting output.
- Declared exempt encryption use in the MonoMark iPhone/iPad target to match the Mac release configuration.

## 18 November 2026

### Fixed

- Saved MonoMark reader settings automatically, including edits before opening a document, and retained them for new sessions.
- Prevented metadata-only file events from reloading MonoMark during reading and selection.
- Opened MonoMark's regular Mac windows maximized within the screen's usable area.
- Prevented deleted MonoMark history from returning through queued writes and stopped older checkpoints from rewinding positions.
- Preserved MonoMark notes, preferences, and identity across atomic replacement followed by rename.
- Restored saved tab snapshots and released inactive renderers when tab selection changes without a key-window event.

## 17 November 2026

### Changed

- Set MonoMark native and renderer release metadata to 1.0.0, with a numeric build and separate source revision.

### Added

- Added MonoMark Mac App Store listing drafts, reviewer examples, local archive/export tooling, and release metadata checks.
- Added a generated MonoMark Mac application icon and all required icon sizes.
- Added MonoMark optional file and numbered-section reference links, new-tab navigation, and a bounded shared folder index.
- Added MonoMark reload controls, a command-line launcher, source-line references, and inline or selective reading-data exports.

### Fixed

- Reattached MonoMark highlights across external block changes and kept navigation/export references current without guessing among duplicate quotes.

- Prevented older MonoMark PNG requests from replacing a later text copy or dismissing a newer artifact copy.

- Bounded MonoMark large-table layout and preserved whole-grid Copy. Kept print content until native completion and rejected oversized jobs explicitly.

- Preserved MonoMark selections and Copy across unloaded content, including full-index Select All and bounded quote anchors.
- Enabled sandboxed MonoMark WebKit startup and bounded automatic renderer recovery.
- Recovered MonoMark per-file reading state after atomic replacement and prevented duplicate history entries.
- Bundled MonoMark privacy declarations for local preferences and file metadata on all Apple targets.
- Preserved MonoMark heading highlights, table alignment after jumps, path copying, monospace code, and distinct exported comments.

## 15 November 2026

### Added

- Added MonoMark folder workspaces, a shared recent-folder switcher, remembered documents, and empty-workspace handling.
- Added MonoMark light/dark reader palettes, named swatches, presets, per-mode reset, and text contrast checks.

### Fixed

- Included MonoMark license text in offline bundles and removed obsolete renderer assets during rebuilds.
- Waited for image decoding before PNG capture and rejected stale copy completions after document changes.
- Blocked note editing without an open document and cleared note undo state across document changes.
- Kept new documents on application defaults instead of inheriting the previous file's appearance.

## 14 November 2026

### Added

- Added MonoMark app-local highlights, quote comments, reading notes, a right inspector, and explicit generated-section export.
- Added the MonoMark native reader, offline renderer, reading history, document navigation, artifact copying, and appearance settings.
- Added MonoMark paper size preferences, estimated page progress, and bounded Pages/Pageless viewing.
- Added MonoMark annotation panel controls, annotation and note search, installed fonts, version details, and offline Help.

### Fixed

- Improved MonoMark annotation jumps, active file rows, copyable title paths, settings actions, and code token styling.

## 13 November 2026

### Added

- Recorded MonoMark viewer requirements and a proposed design. Application implementation remains planned.
- Defined MonoMark single-display full screen, window switching, keyboard shortcuts, printing, scrolling, and panning requirements.
- Refined MonoMark reading-state storage, full history, large documents, document tabs, local previews, and table styles.

### Changed

- Replaced speculative MonoMark shortcut mappings with Pages and platform conventions, including Escape and document-boundary behavior.

## 6 November 2026

### Added

- Added finite-output automatic detector evaluation and frozen timed conversations. Both iterations failed the original coaching-quality gate.

## 5 November 2026

### Added

- Added optional evidence-first Composure model evaluation and a publisher-backed shortlist. Both prototype policies failed the quality gate.
- Recorded pinned Ministral and Granite comparisons and a tested tokenizer correction. Neither model passed the automatic-coaching quality gate.

## 3 November 2026

### Added

- Added an optional offline local-model benchmark with pinned artifacts, strict replies, shared invented fixtures, and Core cue replay.
- Recorded Apple, Gemma, and Qwen comparisons. No candidate passed the adoption gate, so the application's model remains unchanged.

### Changed

- Limited Composure V1 to macOS and deferred mobile build and release gates while retaining existing source.
- Set an M3/M4 MacBook Air with 16 GB unified memory as Composure's performance reference.

## 1 November 2026

### Fixed

- Preserved short meaningful speech while continuing to skip filler-only input.
- Added content-free Debug diagnostics that clear on Stop.
- Expanded live quality checks across conversation topics and added a progressing conversation regression.

## 30 October 2026

### Added

- Added explicit Mac live coaching with selected-application and microphone audio, temporary speech context, and a floating native cue panel.
- Added sparse on-device situation classification, profile-based wording, bounded model work, and independent cue validation.
- Added Mac UI journeys for explicit Start, Stop, navigation cleanup, and synthetic cue display.

### Fixed

- Bound live suggestions to current speech and reject label-only instructions.
- Allow distinct advice sharing a headline while preserving repeat controls and profile frequency caps.
- Add bounded live decision counters and fixed behavioral priority for pause and rephrase actions.
- Made the Mac meeting objective field visibly editable before Start and explained why setup stays locked during coaching.
- Strengthened Mac UI coverage to verify objective text before Start and editing again after Stop.
- Kept canceled source selection quiet and blocked restart when native audio Stop remains unconfirmed.
- Treated low-confidence output as silence and separated situation classification from profile priorities to reduce repeated generic cues.

## 29 October 2026

### Fixed

- Added speech setup and refresh directly beside the Mac audio-check controls when speech assets block Start.
- Clarified that the development check reports capture and recognition counts without coaching feedback, including Chrome selection guidance.

### Added

- Added an explicit Debug Mac audio check for separate microphone and selected-app streams through two speech analyzers.
- Added bounded PCM conversion, common-clock timing, missing-stream deadlines, and cancellation-safe cleanup.
- Kept microphone usage text and audio-input access limited to Debug builds. Release capture behavior remains unchanged.

## 28 October 2026

### Added

- Added passive Composure device-readiness checks and explicit speech-asset setup in native Settings.
- Added shared setup progress, controlled errors, retry, and recovery when Apple completes a download later.
- Added isolated phone and iPad setup journeys without real downloads or capture permissions.

## 27 October 2026

### Fixed

- Replaced Composure's finite Prepare phrase bank with bounded, role-aware generation after the owner reported repetitive advice.
- Preserved explicit manager and recipient roles, added outcome-uncertainty guidance, and removed literal duplicate suggestions.
- Added paired role regressions and separated relevance checks from functional and injection checks.

## 25 October 2026

### Added

- Added bounded, memory-only Composure preparation contracts, profile guidance, and a separate on-device model adapter.
- Added native Composure Prepare screens, model readiness, reviewed model-selected guidance, and explicit Clear and Cancel actions.
- Added mobile preparation shielding and lifecycle tests for background clearing and empty preparation after relaunch.
- Added Composure privacy onboarding and native profile settings with explicit Save, Discard, and confirmed reset actions.
- Added native iPhone/iPad UI tests for onboarding navigation and preference restoration after relaunch.

### Fixed

- Constrained Composure preparation output after live injection tests exposed attack text in free-form model responses.
- Prevented Composure profile reset from saving unrelated draft preferences.

## 24 October 2026

### Fixed

- Aligned Composure Debug app and package architectures for Xcode's My Mac destination and added that build check.
- Pinned the CI formatter to the verified SwiftFormat 0.64.1 release and selected a macOS 26 host for Composure tests.
- Bounded photo decoding, catalog metadata, resource downloads, crop geometry, and raster allocation before expensive native work.
- Preserved existing files through exclusive export publication and safe preview-media staging.
- Propagated edit cancellation and aligned exported decoration colors with native sRGB previews.
- Added recovery actions to expected errors and validated exact archive provenance before upload.
- Rejected unsafe website addresses and output paths and updated vulnerable development-tool dependencies.
- Required an explicit deployment mode in the component website helper, matching the root command.

### Changed

- Limited Composure Mac application builds to Apple silicon in both Debug and Release configurations.
- Marked CropPrint as available and added its App Store download action to the home and product pages.
- Split native types into named files and applied source layout, useful comments, navigation markers, and license notices.
- Preserved binary media and strict data formats under scoped REUSE annotations.
- Reviewed source documentation and updated knowledge anchors and component status records.

### Added

- Added bounded Composure profile models, versioned app-only preferences, and save/recovery tests.
- Added the Composure Mac and iPhone/iPad foundation, shared lifecycle and safe-logging tests, and component build commands.
- Recorded the Composure review and confirmed privacy, platform, timing, and remote-capture requirements.
- Added source-audit inventory and evidence, 79 native regression tests in total, and 23 website tests in total.
- Added component shell boundary and source-style checks to the root repository test suite.
- Added checked-in editor defaults and JavaScript lint rules, with convention checks in the build workflow.

## 23 October 2026

### Added

- Added repository checks, local development and packaging entry points, and explicit website deployment routing.
- Added source-backed agent knowledge, component status records, and an ignored local repository search index.
- Added maintainer contribution rules, a conduct policy, and a private vulnerability reporting policy.

### Changed

- Separated native application, website, documentation, and tool scopes through configure.sh.
- Applied GPL-3.0-or-later to project-owned material and updated CropPrint's displayed license and local store metadata.
- Directed website security contacts to private GitHub reporting and admin+security@outcrop.us.
- Added repository checks to the existing build workflow and corrected Composure specification links.


### MonoMark native release diagnostics

- Keep signed acceptance artifacts in app-owned temporary storage and return JSON through stdout.
- Add repeatable 1/10 MiB native rich-document workloads and separate app-only resource counters from all-WebKit upper bounds.
- Preserve current-document index timing and source-size metrics for profiling.


### MonoMark native release acceptance

- Verify actual native appearance, single-display presentation/restoration, enlarged text, and document semantics.
- Capture opaque RGB full-app screenshot drafts from synthetic fixtures through an app-owned compositor capture.
- Record successful Mac App Store and Developer ID local exports, signed review/lifecycle evidence, and exact remaining manual checks.
