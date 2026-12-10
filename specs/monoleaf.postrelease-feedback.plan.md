<!-- SPDX-FileCopyrightText: 2026 Outcrop Inc -->
<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- File GUID: 048cfc66-6646-443f-9c35-f7156112470b -->
<!-- AGENT: Owner feedback after the first public Monoleaf release. -->

# Post-release reading and opening refinements

Handle the ten owner findings as separate GitHub bugs/features under the existing hierarchy.
Preserve the owner-edited Mac UI-test scheme and historical signed/submitted artifacts.
No upload, App Review submission or public app update is part of this work.

## Reading interaction repairs

Use native adaptive navigation: text segments, compact icon segments, then a menu fallback at narrow widths.
Modify Shared/SidebarView.swift and add native acceptance in UITests/ReaderUITests.swift.
Replace AnnotationRow's submitting field with a multiline native text editor and explicit finish-editing keys.
Modify Shared/AnnotationRow.swift and Shared/AnnotationInspector.swift for numbering, counts, separators and centered reveal.
Add Core/AnnotationController count/number projections and test them in Tests/AnnotationNavigationTests.swift.
Center document marks in renderer/src/annotations.mjs and test exact scroll positions in renderer/test/annotations.test.mjs.
Repair preview leave/focus/scroll lifecycle in renderer/src/host.mjs and renderer/test/host.test.mjs.
Preserve pointer travel into preview controls and keyboard focus. Clear stale preview identity on dismissal.
Add fast selection highlight/comment actions without changing native double/triple-click selection semantics.
Modify renderer/index.html, reader.css, selection-controller.mjs, host.mjs and Shared/ReaderSession+Annotations.swift as required.
Test selection integrity and native command routing before using the actions.

No pattern required for these view repairs and projections. Retain the existing renderer/native message adapter.
FontChoices.grouped(installed:monospaced:current:) returns named monospace/other arrays.
InstalledFonts classifies families through platform font traits. ReaderSettings displays monospace choices first.
Modify Core/FontChoices.swift, Shared/InstalledFonts.swift, Shared/ReaderSettings.swift and Tests/ReaderInformationTests.swift.

## Explicit system integration

Mac default selection uses NSWorkspace.setDefaultApplication(at:toOpen:completion:) for Markdown types only.
Expose a File menu action and a command-line option. Preserve confirmation through the system consent flow.
Finder file/folder actions use document registration plus a native Service. Do not replace Finder's folder default.
Modify Mac/Info.plist, Mac/AppDelegate.swift, Mac/AppDelegate+CommandLine.swift and tools/monomark.
Add a separate Mac integration adapter when needed and register source membership in the Xcode project.
Test command parsing/launch arguments and plist/service contracts before implementation.

RemoteMarkdownLocation resolves explicit HTTPS and GitHub blob URLs. RemoteMarkdownLoader bounds download size/time.
Use explicit user URL import, local cached copies and normal renderer loading. Do not intercept arbitrary GitHub links.
Expose a URL scheme and platform import UI through thin session adapters. Shared HTTP links require platform-supported entry points.
Read Apple extension limits before selecting a share entry point. Keep that boundary explicit rather than using private launch tricks.
New import policy/services, routing and native UI files require focused failing tests and Xcode target membership.
Any new paths or final interface choices are recorded here before their implementation.

## Verification and records

Write and run failing regressions before each implementation. Verify renderer and Swift package tests independently.
Run source style, repository contracts and active/generic Mac plus mobile builds.
Execute applicable native acceptance on isolated fixtures. Keep unavailable or unexecuted checks explicit.
Commit and push verified logical groups. Update specs/monoleaf.issues.json, specs/monoleaf.status.md,
CONVERSATION.md and agentknowledge/history.jsonl with actual results.

## Quick selection interface

Add renderer/src/selection-actions.mjs and renderer/test/selection-actions.test.mjs.
createSelectionActions(window, { emit }) exposes update(anchors), annotate(focusComment) and reset().
Only a nonempty captured selection enables the two explicit actions. Pointer-down keeps native selection intact.
The existing selection adapter supplies anchors. The quickAnnotation bridge validates the same anchors before persistence.
AnnotationController.addSelection(focusComment:) requests comment focus only for the explicit Comment action.
The Mac Edit menu uses Pages' Highlight Selection shortcut, Command-Shift-H. Comment remains a named action.

## Opening interfaces and final source paths

Add Core/RemoteMarkdownLocation.swift, Core/RemoteMarkdownLoader.swift and Core/RemoteMarkdownFailure.swift.
RemoteMarkdownLocation.resolve(_:) returns a validated HTTPS Markdown source URL and maps GitHub blob paths to raw content.
RemoteMarkdownLocation.sharedURL(_:) unwraps monoleaf://open?url= and preserves ordinary HTTPS input.
RemoteMarkdownLoader.load(_:cache:session:) asynchronously streams a bounded UTF-8 document into an app-owned cache.
Inject URLSession for deterministic URLProtocol tests. Add Tests/RemoteMarkdownTests.swift and Tests/StubMarkdownProtocol.swift.
Add Shared/ReaderSession+Import.swift, Shared/RemoteImportView.swift and Shared/OpenMarkdownIntent.swift.
The Shortcuts action opens the documented monoleaf URL scheme in the foreground. Users can enable it in the share sheet.
A native share extension cannot reliably launch its containing app through public APIs. Do not add private responder tricks.
Use Open URL directly or the supported Shortcuts share action instead. This scope answers the requested setup path.
Add Mac/AppDelegate+Integration.swift for incoming URLs, Markdown default selection and Finder Services.
Register all new app sources in MonoMark.xcodeproj/project.pbxproj. Do not edit the owner-modified test scheme.
Add URL type declarations to both Info.plist files and file/folder service declarations on Mac.
Modify ReaderSession.swift, ReaderView.swift, MobileReaderView.swift, MobileReaderToolbar.swift and Mac/AppDelegate.swift.
Cancel pending imports on close or a newer document action. Keep failed downloads visible without replacing existing notes.
Add remote/CLI/plist regressions before changing these entry points and update Core/ReaderInformation.swift and README.md help.

## Native comment input regression

Fresh phone acceptance reproduces lost characters inside SwiftUI TextEditor even with a row draft.
Add Shared/NativeCommentEditor.swift and Shared/NativeCommentTextView.swift to both app targets.
NativeCommentEditor(text:identifier:focusRequested:) uses NSTextView/UITextView and a nested editing coordinator.
While the editor owns first responder, its native text storage is authoritative. External model refreshes cannot reset active typing.
NativeCommentTextView keeps Return as a newline and handles Command-Return/Control-Return as finish editing.
Add a metadata-only commentChanged callback to AnnotationController and an annotationComment renderer command.
Update visible mark titles without replacing marks or rerunning document-wide quote recovery.
The iPad run creates the highlight but does not present its inspector while both navigation columns occupy the width.
Close the left mobile sidebar before a quick annotation opens the reading inspector. Preserve wider normal sidebar controls.
