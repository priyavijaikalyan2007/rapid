<!--
SPDX-FileCopyrightText: 2026 Outcrop Inc, WA, USA.
SPDX-License-Identifier: GPL-3.0-or-later
Repository: rapid
File GUID: f1561151-a253-4dbf-9bee-1c49e2242905
Created: 2026
-->

<!-- AGENT: Records user requests and response summaries for repository work. -->

# Conversation record

## 23 October 2026: Instruction and status review

### User request

> Ok. I setup various instructions in this repository. Can you read them back, summarize the instructions and let me know your role in this repository. Also, summarize the status.

The user also supplied the root instruction entry point and writing rules for this workspace.
Those rules require plain language, accurate technical terms, connected reasoning, and restrained formatting.

### Response summary

The instruction entry point routes through WORKFLOW.md, PROJECT_PROFILE.md, PROJECT.md, and ADDITIONAL.md.
The profile assigns Codex all eleven listed roles, from product and planning through implementation and operations.
Codex must use native platform themes, colors, components, and official interaction guidance.
Project facts require local processing, on-device AI, privacy, and no required proprietary external services.
The shared workflow requires planning, tests before implementation, regression checks, documentation, and local commits without a push.

The profile check passed.
Only the native-client component is enabled, and its source scope includes all of src/.
The existing website lacks a separately enabled website component.
ADDITIONAL.md and SETUP.md still contain unfinished setup work.
The root test, run, and package scripts are placeholders.
The root test command exited with status 2 and a configuration TODO.
The existing build.sh routes to component builds, but this review did not run application builds or tests.

CropPrint source, tests, packaging scripts, and App Review materials exist.
Its metadata script reported version 1.0.0, build 18, and source 3b8593a881e1-dirty before this review record.
This metadata does not prove that an archive was built or uploaded.
The website source and deployment scripts exist.
Composure contains three planning documents and no application implementation.
Its plan also references specification filenames that differ from the files present.

At review start, main matched the locally recorded origin/main at 3b8593a.
Tracked files had no changes, but the newly installed instructions and setup files were untracked.
Required agentknowledge files, specs status records, CHANGELOG.md, and this conversation record were absent.
The new root license selects GPL-3.0-or-later, while the CropPrint README states MIT.
Copied instructions retain their MIT notices.
License scope and document consistency need review before further changes rely on them.

Historical memory recorded an unfinished replacement App Store release.
That historical release status may be stale and was not verified against App Store Connect during this review.
The review changed only this conversation record and preserved the user's setup files.

## 23 October 2026: Complete repository setup

### User request

> Yes, let's finish the setup gaps using the ./configure.sh script. Agent Knowledge files are new; I started this repo bare but we can potentially reverse the agent knowledge and repo index. Walk me through anything else you may need.

### Owner answers

> Everything (past nad present) are GPL-3.0-or-later.

The owner limited code and documentation contributions to maintainers.
The owner asked how to enable GitHub private vulnerability reporting.
The response directed the owner to repository Settings, Advanced Security, and Private vulnerability reporting.
GitHub documentation: https://docs.github.com/en/code-security/how-tos/report-and-fix-vulnerabilities/configure-vulnerability-reporting/configure-for-a-repository.
The owner then confirmed that the feature was enabled.
The GitHub API returned enabled: true.
The owner supplied admin+security@outcrop.us as the private conduct contact.
The security policy also uses that address as an alternative to the private GitHub form.

### Changes and results

Used configure.sh with JSON answers to preview and apply separate CropPrint, website, documentation, and repository-tool scopes.
The configurator preserved the Codex role assignments and native platform design requirement.
The repeated dry run reported no changes, and the profile check passed.

Replaced root operation placeholders with explicit routing to existing component commands.
Added tests for invalid modes, extra arguments, component failures, and repository paths containing spaces.
The full root test command passed twelve Python checks, thirteen Bats checks, macOS unit tests, and website validation.
The full unsigned build passed for macOS, iOS simulator, iOS device, and the website.
The macOS ZIP passed its integrity check and contains arm64 and x86_64 code.
The development package is unsigned.
The initial sandboxed Xcode test attempt failed. The authorized retry passed.

Bootstrapped fourteen concepts, nine model records, and six decisions from existing source and explicit owner decisions.
Recorded original decision dates as unknown where only current architecture was observed.
Added application status files and a specifications index.
Copied the shared local SQLite index tools, added the project's actual source formats, and excluded local and credential directories.
The local index built and found Swift source. Its database and downloaded Bats tools are ignored by Git.

Completed the contribution, conduct, security, setup, and attribution documents.
Applied GPL-3.0-or-later to project-owned material and corrected CropPrint's local license statements and About view.
Preserved required third-party license notices.
Updated both website security contact files to the private form and owner-provided email address.
The website validator passed and rejected a temporary fixture that used public issues for vulnerability reports.
Corrected Composure specification links and kept Composure marked as planned.
Added repository checks before the existing GitHub Actions build. The hosted workflow was not executed.

The setup did not push, deploy, sign a release, upload, submit for review, or verify mailbox delivery.
The public website and existing App Store submission do not receive these local source changes until their separate publishing steps occur.
The configurator still prints generic scaffold reminders after a no-change dry run. SETUP.md records actual completion.

## 23–24 October 2026: Complete source audit

### User request

> great. now, the code in this repository was written before any of the instructions were avialable. Now that the instructions are present and many of them were vetted in other repositorys, I want you to audit and fix every file in this repo under src/ so that it adheres to language, coding style, conventions, security guidelines, comments, markers etc.

The user supplied the workspace instruction entry point and the full writing guide again.
The environment date advanced to 24 October 2026 during this work.

### Response summary

Reviewed every original tracked source file and every file added during the audit.
Applied language layout, type ownership, useful comments, markers, and scoped GPL notices.
Fixed native input and download limits, cancellation, file publication, color-space consistency, and recovery messages.
Hardened script arguments, preview output handling, archive provenance, and website configuration boundaries.
The full unsigned build passed. The native suite passed 77 tests, and website tests passed 23 cases.
Shared production-code coverage measured 84.50%. The app target measured 21.01%, so UI coverage remains limited.
All 73 binary media files retained their baseline hashes. No location metadata was found in the metadata scan.
The permanent audit report and inventory record evidence, SDK warnings, and remaining device and UI checks.
No push, deployment, upload, or release occurred.

### Priority clarification and repeatable checks

> yes, but you should first finish the original task of making sure codebase adheres to the instructions and is brought up to speed so that future edits can conform.

The audit finishes before the separate website release-status update.
The repository now contains editor rules, Swift and shell style validation, and an exact website ESLint toolchain.
The existing build workflow checks conventions before it builds the products.
The local source-style command and all 26 Bats checks passed. The hosted workflow still needs an authorized push.

### Final source-audit verification

The final review also moved the photo picker to bounded file transfers before compressed-byte buffering.
The complete native suite passed 79 tests. Shared production coverage measured 84.27%, and the app target measured 21.23%.
The website suite passed 23 tests. All 26 Bats checks and 12 Python checks passed.
The completed inventory records 169 original files and 85 added source files, with 248 files in the resulting source set.
The source-style checker and website lint passed. The workflow YAML parsed and includes the new convention gate.
The development dependency installation reported zero vulnerabilities after the patched Undici override.
The source-audit changes are ready for a local commit before the separate website publication update.

## 24 October 2026: Published CropPrint website update

### User request

> When you are done, note that the CropPrint app has been published. SO I want to update the website to reflect the new status, along with the link to the Apple iPhone app store which is "https://apps.apple.com/us/app/cropprint/id6808373041".

The user clarified that the original source audit must finish first.
The audit completed and was committed as c6799c5 before this website update began.

### Response summary

Updated the application configuration to show App Store availability and the supplied canonical address.
The home-page card and CropPrint product page now show download actions and the same configured status.
The Apple listing identifies CropPrint and lists iPhone and iPad compatibility.
Added strict Apple listing validation, shared HTML escaping, and generated-site checks for release links and status.
All 32 website tests, six-page validation, JavaScript lint, and the missing-link negative fixture passed.
No website deployment, push, or new native application release occurred.

The website helper now requires an explicit deployment mode, matching the existing root guard.
A command-boundary test failed before that fix. The full repository suite then passed 12 Python and 27 Bats checks.

## 24 October 2026: Review Composure and begin implementation

### User request

> Ok. This repository contains apps of diffrent kinds and a showcase website for them. I want to work on a new app named Composure. The product specification, implementation specification and implementation plan are all found in the folder src/composure. Read them, let me know if everything looks good, ask me for any clarifications and then let's implement it.

### Clarifications and owner decisions

The owner selected Mac, iPhone, and iPad support on OS version 26 or later.
The owner selected stopping remote setup when separate microphone capture is unavailable.

> I have a M1 iPad Pro (12.9"), a Macbook Pro M5, a Mac Mini m4 and a Mac Studio M4 as well as iPhone Mini 12 and a iPhone 17 Pro to test on.

> Oh, I also have an iPad Air 3rd gen.

> I don't know what versions of the OS-es they are on. I also have a iPhone 14 Pro.

The owner accidentally pasted output from a different repository, Knobby.
The owner clarified that work should continue on Composure. No Knobby or production database action occurred.
The owner then corrected the intended approval:

> Sorry. The above output got mixed up. Let me fix again. I meant this: "The design is sound, but I recommend four additions: bounded model inputs, prompt-injection tests, precise audio timing, and explicit background behavior. I will also test dual-stream capture early because remote coaching depends on it. I can begin the project foundation while you confirm the test devices." -- I agree with these recommendations.

### Response summary

Read all three Composure documents and the repository's configured instructions and current knowledge records.
The product scope and architecture are coherent. The review identified model bounds, untrusted inputs,
audio timing, lifecycle privacy, unknown-speaker limits, and early dual-stream validation as implementation controls.
Updated the normative specification and implementation plan with the owner's confirmed decisions.
Recorded the review and first-slice interfaces in specs/composure-foundation.plan.md.

Enabled the native Composure component through configure.sh preview and apply commands before creating application source.
Created Mac and universal iPhone/iPad targets, native navigation, and a local Swift 6 package.
Added tested session transitions, fixed diagnostic events, bounded numeric metadata, and native unified logging.
Added component build and cleanup commands and included Composure in root tests and source-style checks.
The current shell clearly states that preparation and live coaching are unavailable. It cannot listen or run a model.

New shell tests failed before implementation. Swift tests failed against an empty core module after an initial sandbox failure.
The core then passed 15 tests. Production line coverage measured 82.69 percent.
Mac, iOS simulator, and physical-device mobile compilation passed. Metadata confirms OS version 26 and both mobile families.
The Mac application launched and its Live Coach destination displayed correctly.
The complete root test command passed repository checks, CropPrint tests, Composure tests, and website validation.
UI automation suffered long tool delays, so remaining verification used command-based checks.

The full Phase 0 gate remains open for physical iPhone/iPad launch and signed sandbox checks.
The owner listed test devices, but their OS versions and Apple Intelligence settings remain unknown.
The next feature slice is privacy onboarding and the Coaching Profile, followed by Prepare.
No upload, deployment, App Store submission, or Git push occurred.

## 24 October 2026: Push checkpoints and explain foundation testing

### User request

> commit and push as you go so that work is not lost. then, what should I build and test at this time?

### Response summary

The owner authorized commits and pushes as verified work proceeds in this repository.
Recorded this instruction in ADDITIONAL.md to replace the shared workflow's default against pushing.
Pushed the existing main-branch commits, including Composure foundation commit 1974880, to origin/main.
Expanded the Composure README with the current build command, physical-device launch checks, and expected placeholder behavior.
This stage requires shell checks on one Mac, one iPhone, and one iPad with OS version 26 or later.
Apple Intelligence, audio, preparation, and profile persistence are not part of this foundation test.
No new application behavior was changed.

The first pushed Build run failed at source formatting because the runner contained SwiftFormat 0.63.0.
Its unknown-option error prevented application tests from running.
Pinned the official SwiftFormat 0.64.1 asset and verified its published SHA-256 digest before extraction.
Changed the build host to macOS 26 so Composure's version 26 package tests can run.
Recorded the tool requirements in CONTRIBUTING.md and kept remote results separate from passed local checks.

## 24 October 2026: Correct Composure's active Mac build

### User reports and hardware decision

> ok; note that xcodebuild failed with the ComposureCore dependency not found.

The owner supplied the ApplicationDiagnostics.swift line 11 unresolved-module diagnostic and the full failing compiler invocation.
That invocation compiled the Composure Mac target for x86_64 but found only an arm64 ComposureCore module.
The diagnostic stated that the package module was built for an incompatible target.

> I don't think we would want to support intel Macs ever. Apple Silicon macs have been the standard for more than 5 years now.

The owner confirmed that Composure should support Apple silicon Macs only.

### Diagnosis and correction

Package resolution and a fresh generic Mac build passed. The existing GitHub Build run also passed.
An active arm64 Mac destination reproduced the owner's exact compiler error.
The app's Debug configuration built both Mac architectures, while Swift packages built only the active arm64 architecture.
Earlier verification covered generic builds and missed that difference.

Set the Mac target to arm64 in Debug and Release. Set Debug to use the active architecture, matching package behavior.
Added the active Mac destination to component checks and kept a generic arm64 check.
Generic builds now apply matching architecture settings across the app and package graph.
A shell contract test failed before the missing active-destination coverage was added.
The same previously failing build directory passed after the configuration change, without clearing its contents.
Updated the product requirements and recorded the Apple silicon hardware decision.
Fresh active Debug and generic Release builds passed without architecture overrides.
The Debug and Release Mac executables both contain only arm64 code.
The full component build, full repository tests, and source-style checks passed.
The repository suite now includes 35 Bats checks. The core suite still contains 15 tests.

## 24 October 2026: Confirm the shell and implement profile onboarding

### User confirmation

> yep, the shell works. looks good.

### Core checkpoint

Recorded the successful interactive Mac shell check and continued the agreed implementation plan.
Physical iPhone and iPad launch checks remain open.
Defined the next slice in specs/composure-profile.plan.md before writing implementation.
Added failing tests for focus choices, typed preference storage, onboarding completion, reset scope, and save failures.
Implemented the bounded profile, versioned app-only UserDefaults adapter, and shared main-actor preference coordinator.
Corrupt or future records cannot be silently overwritten. Failed saves retain the draft and accepted state separately.
Only fixed events enter diagnostics. The typed storage contract contains no meeting text fields.
Added the CA92.1 app-only UserDefaults declaration to the privacy manifest.
The core passed 42 tests with 89.92 percent production line coverage, and all native component builds passed.
Native onboarding and settings integration follows this verified core checkpoint.

## 25 October 2026: Integrate Composure privacy onboarding and profile settings

### Response summary

Continued implementation after the owner's Mac shell confirmation.
Connected four privacy and profile steps to the typed preference coordinator.
Added native Settings with eight focus weights, executive restraint, cue choices, session style, and English-only language status.
Save, Discard, load recovery, and confirmed reset are explicit. App windows share one coordinator.
Only typed preferences persist. The application still cannot capture audio or invoke a model.

The native onboarding test failed against the shell before UI implementation.
A coordinator regression test exposed that profile reset saved unrelated draft settings.
The correction resets only the accepted profile and retains unrelated edits as unsaved choices.
The core now passes 44 tests with 89.88 percent production line coverage.

The UI test initially tapped the switch's accessibility wrapper instead of its nested native control.
The corrected test verifies the switch before Finish and after relaunch.
The expanded journey exposed a missing Cancel button in the reset prompt.
Native alerts now offer explicit Cancel and reset actions.
The complete journey passed on iPhone 17 Pro and iPad Pro 13-inch M5 simulators running OS version 26.5.
It covers onboarding navigation, restoration, Save, Discard, reset cancellation, and reset persistence after relaunch.
Exported screenshots confirmed readable native Settings on both simulator sizes.
Debug UI tests use an isolated preference domain, separate from ordinary app preferences.

All Composure platform builds, the complete repository suite, source-style checks, and property-list checks passed.
Added the native UI-test source path through configurator preview and apply commands. The profile check passed.
Updated the current test guide and knowledge records. Physical device and accessibility checks remain open.
Prepare and model readiness are next. Live coaching remains unimplemented.

## 25 October 2026: Confirm profile behavior and identify the next feature

### User request

> Yep, setup and profile seems to work. What's next?

### Response summary

Recorded the owner's successful setup and profile check. The confirmation did not identify a device or OS version.
The next planned feature is Phase 2: Prepare mode and on-device model readiness.
Prepare accepts a conversation topic, optional outcome and difficulty, and a high-stakes choice.
It uses the saved Coaching Profile to produce brief preparation guidance.
Use Apple Foundation Models when available and deterministic profile-based guidance when unavailable.
Keep preparation input and output in memory. Do not request audio permissions.
Verify readiness states, bounded output, profile relevance, unavailable-model behavior, and clearing across relaunch.

## 25 October 2026: Implement Prepare mode

### User request

> ok go ahead.

### Core checkpoint

Defined the Prepare plan, public contracts, file scope, security boundaries, and limits before implementation.
New contract tests failed because the preparation types were absent, after an initial sandbox failure.
Implemented validated transient inputs and output, deterministic profile guidance, readiness states, and a single-work service.
The service enforces a cooperative deadline, labeled fallback, and cancellation. The coordinator suppresses obsolete results.
Added a separate local Apple model target with fresh sessions, fixed instructions, encoded user context, and context budgeting.
Native adapter tests failed before implementation, then passed. Direct, quoted, encoded, and multilingual injection fixtures retain user-role provenance.
The core passed 69 tests across nine suites. The adapter passed eight tests, including five injection cases.
Twenty synthetic profile-guidance scenarios passed. All existing application builds and the full repository suite passed.
Native Prepare screens and actual model-quality evaluation remain for the integration checkpoint.

### Native Prepare integration checkpoint

Connected Prepare on Mac, iPhone, and iPad. Saved profile choices control Watch For.
One app-level service bounds generation across windows. Each window retains its own transient editable input.
The native UI provides readiness, bounded text fields, all five result sections, Edit, Clear, and Cancel.
Mobile scene deactivation ends editing, installs an opaque native window cover, and clears preparation.
The scene also hides its accessibility content while inactive. Relaunch restores no preparation content.
Autocorrection and system Writing Tools are disabled for preparation fields.

Actual model readiness was available on the development Mac running macOS 26.6.2.
Twenty synthetic free-form evaluations exposed internal profile names and unrelated habits.
A regression failed before restricting prompt context to selected human-readable profile actions.
Five live injection cases then exposed attack text in free-form output.
Replaced free-form generation with reviewed enum choices for four contextual sections.
Watch For remains fixed to the saved profile priorities. Unknown model choices cannot decode.
The model can still choose unsuitable reviewed guidance. It cannot introduce arbitrary text or perform actions.

The revised live evaluations passed 20 synthetic conversations and five direct, indirect, encoded, and multilingual injection attempts.
Reviewed output remained concise behavioral guidance without diagnostic or business-planning content.
Context choices varied across feedback, disagreement, boundaries, and conversation focus. Some suggestions remain generic.
A compatibility test confirmed that a brief request fits the older conservative budget at 2,058 bytes.
The package now contains 69 domain tests and 11 adapter tests, plus two opt-in live evaluations.

Native onboarding and Prepare journeys passed on iPhone 17 Pro and iPad Pro 13-inch M5 simulators running OS version 26.5.
The Prepare journey checks profile guidance, Clear, background clearing, and empty input after relaunch.
An initial lifecycle assertion encountered duplicate transient accessibility snapshots. The test now selects the native editor's first match.
Exported screenshots confirmed readable native result layouts on both simulator sizes.
All platform builds, complete repository tests, and source-style checks passed.
The pushed core checkpoint also passed hosted Build and code analysis.
Physical-device model behavior, app-switcher cover inspection, VoiceOver, larger text, and signed sandbox behavior remain manual checks.

Final UI-test helper and repository-record checks completed on 26 October 2026.

## 27 October 2026: Correct generic Composure preparation

### User request

> Yeah. It works. When running through Prepare with a couple of real world scenarios, I foudn that the answers were very generic and repetitive. That doesn't sound as good as what a regular AI might just give for me?

The owner then supplied two role-reversed promotion examples in response to a request for de-identified scenarios.
One person receives an unsuccessful decision and wants help staying composed.
The other person delivers a decision and wants clear expectations for the next six months, with an unjustified expectation of certainty.
The test fixtures use fictional adaptations rather than retaining the personal meeting text.
The owner also supplied the repository writing and coding instructions for this task.

### Response summary

Found that the closed catalog returned the same question pair in 17 of 20 earlier evaluation cases.
The earlier review checked structure and constrained output but did not establish usefulness.
Defined specs/composure-prepare-quality.plan.md and restored independently bounded generated text.
Removed the unused objective, question, challenge-response, and reminder catalogs.
The public core contracts, native UI, lifecycle clearing, and persistence boundaries remain unchanged.

Added a descriptive context pass and fixed role instructions before generation.
Narrow English rules preserve explicitly stated manager and recipient relationships.
The feedback-giver schema names the speaker and listener and separates understanding from support questions.
Removed unselected default profile advice from the prompt.
Added independent duplicate removal and an explicit outcome limit when unsupported certainty is requested.
A conservative assurance-wording policy replaces affected phrases. It is not a general factual verifier.

Model experiments exposed role reversals and unsupported promotion promises despite passing lexical checks.
Rejected those candidates during output review and retained the evidence under ignored synthetic evaluation logs.
The short unstructured baseline also produced generic advice and unsupported details on the same local model.
This comparison does not establish parity with a larger cloud model.

Retained on-device execution, memory-only content, fixed capability limits, and the existing total request deadline.
Instruction-override screening combines model flags and narrow protocol patterns.
This screening can miss attacks or reject benign quotes. It grants no tools, network access, or persistence.
Added regression tests for bounded novel text, output shape, selected priorities, roles, uncertainty, duplicates, and protocol quotes.
The live evaluation uses 20 synthetic topics, five injection fixtures, and the paired role scenarios.
Question diversity and lexical assertions supplement human review. They do not prove semantic quality.

The package passed 69 core tests and 22 adapter tests, plus all three opt-in live evaluations.
The 20 synthetic topics produced 20 distinct question pairs.
The final role pair retained the six-month horizon and a limit on promotion promises.
The reviewed questions and scripts used the correct voice. Some reminders remained broad or awkward.
The paired regression also passed when all context appeared in the topic field, matching the owner's input style.
All native build variants passed. The model still needs usefulness review on the owner's devices before live coaching proceeds.
Preserved the owner's unrelated local Xcode formatting and signing changes without staging them.
The full repository suite, source-style checks, and patch-whitespace checks passed.

## 27 October 2026: Accept the Prepare correction

### User request

> Looks ok.

### Response summary

Recorded the owner's acceptance of the corrected Prepare behavior for the next development checkpoint.
The confirmation did not identify a device, OS version, or preparation source.
Physical mobile inference, accessibility, and signed sandbox checks remain open.
Speech-asset readiness is the next planned slice, followed by the early Mac dual-stream capture feasibility check.
This checkpoint changes records only. It adds no speech or capture behavior.
Preserved the owner's unrelated local Xcode project and signing edits.

## 28 October 2026: Implement speech readiness before the early capture check

### User request

> Makes sense. Go.

### Readiness checkpoint

Defined the speech-readiness plan and interfaces before implementation.
New core and native contract tests failed before implementation, then passed.
Added passive status for speech assets, English locale support, model availability, and capture permission states.
Added explicitly requested Apple asset installation, shared progress, controlled failures, retry, and later-download recovery.
No readiness action starts audio, generates a transcript, or stores meeting content.
The system owns speech assets and can resume downloads later. The UI explains this behavior.

Connected native Settings through an app-wide coordinator on Mac, iPhone, and iPad.
The core passed 77 tests. Five native readiness mapping tests supplement the existing 22 adapter unit tests.
A passive native check reported en_US assets needing setup without changing reservations.
Actual asset installation and offline speech operation remain unverified.

The first project-reference edit matched a commented reference and assigned sources to a resource phase.
Restored the preserved owner project, corrected the insertion, and verified source and resource membership in both project versions.
The initial UI runner discovered no tests and did not count as validation.
Later UI checks exposed accessibility and setup-action issues. Corrected the status element, button styles, and error placement.
An earlier build then reported old test statements. A fresh test build executed current assertions and passed.
All three native onboarding, Prepare, and readiness journeys passed on both phone and iPad simulators running OS 26.5.
Exported screenshots showed readable native status layouts on both devices.

All native platform builds, the full repository suite, and source-style checks passed.
Preserved owner project formatting, team, and signing choices while preparing only the required source-reference changes for commit.
The early Mac dual-stream and two-analyzer capture experiment is the next part of the authorized work.

## 29 October 2026: Provide the early Mac audio experiment

### User status request

> are you working or stopped? seem slike you are stuck?

### Response and implementation summary

Confirmed that work continued, identified the pushed readiness checkpoint cbb024a, and acknowledged excessive time on UI test setup.
The capture backend then compiled and passed synthetic audio and passive lifecycle tests.
Completed the Debug-only Mac Start/Stop screen and the final cleanup and Release-boundary checks.

The experiment uses a single-app sharing picker, a fixed microphone device, separate audio outputs, and two on-device analyzers.
Both input queues are bounded to eight buffers. PCM copying, conversion, timing, and missing-stream deadlines have explicit limits.
Recognition text is discarded. Only numeric sample and recognition-event counts appear.
The controller stops on route/source changes, relevant lifecycle notifications, and pipeline failures.
Automatic Stop cannot cancel its own native cleanup. Unconfirmed Stop remains a visible failure with retry or quit guidance.
Native microphone-start errors retain their meaning instead of becoming generic success or meeting-audio-only operation.

Core contracts, converter timing, cleanup, and error mappings failed before their implementations, then passed.
The package passed 84 core tests and 37 native unit tests. All native Debug builds and a separate Release Mac build passed.
The built Debug app has microphone usage text. Release does not and retains the original entitlement file without audio input.
No real microphone or meeting audio was captured during this work.
Actual asset setup, shared-microphone compatibility, live two-analyzer behavior, route timing, and offline speech remain physical-device gates.
Added concrete developer test steps. Preserved the owner's local project formatting, team, and signing choices.

## 29 October 2026: Unblock Start and record the first live feasibility result

### User requests

> Nope step 3 is not enabled. How am I supposed to do that? I am testing with Google meet in Chrome browser.

The owner identified speech assets needing setup or still downloading.
Explained the speech-asset prerequisite and the Settings setup and refresh actions.

> That seems to have worked but I didn't get any feedback per se. Audio check started, I saw buffers changing then it stopped I think after 20s. Is there something I should do?

The owner confirmed that both recognition-event counters increased and Meet still received the microphone.
The owner used this MacBook Pro's built-in microphone and speakers.
A current host query returned macOS 26.6.2. Exact chip and Chrome versions were not obtained.

### Response summary

Explained that the current screen checks capture and speech recognition, and does not yet generate coaching feedback.
The reported result passes the basic early feasibility check for this Chrome/Meet and built-in-audio configuration.
It does not verify accuracy, echo separation, exact clock alignment, other routes, or long sessions.
No further owner action is needed for this checkpoint. Production transcription and coaching cues remain future work.

Moved Start/Stop above the counters and added inline speech setup when assets are not ready.
Added a direct readiness refresh action and clear Chrome application-selection guidance.
Updated the screen and test guide to describe the expected counters and absence of coaching feedback.
The capture backend, permissions, data limits, and privacy boundaries remain unchanged.
All native builds, full repository checks, source style, and patch-whitespace validation passed after the screen correction.


## Composure live coaching authorization on 29 October 2026

### User request

> ok what's next?

Recommended a usable Mac session with temporary time-aligned speech context, a floating cue panel, and
on-device semantic coaching based on recent speech, the saved profile, and an optional objective.
Speaker-dependent cues require separate verification because built-in speakers can leak meeting speech into the microphone.

> got it. let's do it.

### First implementation checkpoint

Added the file-level live implementation plan and the testable core contracts. The core bounds speech to
120 seconds, 128 events, and 32 KiB. It replaces overlapping partials, preserves finalized speech, validates
short cues, and controls expiry, frequency, and repetition. Session tests cover explicit Start, duplicate Start,
Stop, late callbacks, native Stop failure, model cancellation, and quiet model failures.
The native integration remains in progress at this checkpoint.


## Composure Mac live coaching implementation on 30 October 2026

### Response summary

Completed the authorized first usable Mac live coaching slice. Explicit Start opens the native application
picker and captures microphone and meeting audio separately. Temporary finalized speech feeds sparse
on-device semantic coaching. A non-activating floating panel shows one bounded cue and provides Stop.
Saved profile focus, frequency, and verbosity guide coaching. The optional objective clears after Stop.

The core checkpoint was committed and pushed as 20aee61. Native model and capture boundary tests, Mac
UI journeys, Debug builds for all destinations, Mac Release compilation, and controlled real-model
evaluation passed. UI fixtures use invented speech and isolated preferences without microphone capture.
The model evaluation exposed generic curiosity-driven suggestions, low-confidence handling, and override
fixtures. Situation classification before personalization and independent validation corrected those cases.

Speaker attribution remains unknown on the unverified route. Direct-answer, speaking-duration, interruption,
and rapid-response cues remain disabled. A full real Meet call is the next owner test.
The implementation does not save audio, transcript text, objectives, prompts, or meeting history.
The agent did not run new real-microphone capture. No publication or deployment occurred.
The owner's Xcode formatting, object-version, and signing settings remain outside agent commits.


## Composure objective editability on 30 October 2026

### User report

> It seemed to work ok. I got one cue in about 20-30s conversation where I was just talking. The "Meeting Objective" field couldn't be edited.

When asked whether editing failed before Start or only while active, the owner selected:

> Both, or unsure

The owner then clarified:

> I wasn't sure; it wasn't editable after I had the conversation for sure.

### Response summary

Recorded the first owner-reported live cue without inferring its usefulness. The active session intentionally
locks objective and style. Pauses do not end the session. A strengthened native UI baseline verified actual
text entry before Start and after Stop before any implementation change.
Made the field visibly editable with a separate label and native border. Added nearby guidance that the
owner must select Stop before changing setup. The native UI test now checks text values, the active lock,
and editing after Stop. Capture and model behavior remain unchanged.

Both Mac UI journeys, both Mac build destinations, the full repository suite, source-style checks, and
patch-whitespace checks passed. The app-only screenshot confirmed readable text entry and a visible
field border. The owner's existing Xcode project settings remain outside the commit.


## Next Composure owner checks on 30 October 2026

### User request

> ok what's next?

> do I need to test anything?

### Response summary

Recommended a focused check of the latest Mac objective-field update before more implementation.
Verify text entry before Start, the intentional active-session lock, clearing after Stop, and fresh editing
after Stop. Then use a short invented two-person promotion conversation in Meet to assess whether the
actual cue wording and timing help. A cue count alone establishes delivery, not usefulness.
No additional application behavior changed in this response.


## Composure objective check accepted on 30 October 2026

### User response

> Yeah that works.

### Response summary

Recorded the objective-field workflow as owner-confirmed. The next useful feedback is actual cue wording
and timing from an invented two-person test conversation. Broader coaching quality and speaker separation
remain unverified. No application code changed.


## Composure live usefulness correction on 30 October 2026

### User report

> Sorry, do you want me to try the promotion version again with another person?

Confirmed that one invented promotion conversation with another person acting as manager would help assess cue usefulness.

> I tried it. It only gave me one thing "CLARIFY". Rest of hte conversation it said nothing. SO I am not sure its going to be that helpful in its current state at all.

When asked for an invented missed moment and audio route, the owner replied:

> I used speakers in a quiet room. I made some harsh comments that might have seemed very emotional but didn't get any interruptions. Also, does using only one promotion conversation to tune the app cause a bias problem? will it be useful for anything else then?

### Investigation and first checkpoint

Acknowledged a failed usefulness checkpoint and the risk of overfitting the narrow promotion checks.
Harsh language can justify a forward-looking pause or rephrase without diagnosing emotions.
The existing code permits old evidence selection and blocks an entire cue kind for 90 seconds.
Neither cause is measured in the owner's actual session because meeting content is not retained.
Frozen invented fixtures now cover 12 development cases and eight separate verification cases before
prompt changes. The verification set has no promotion scenario and must not guide the current tuning.
Added a file-level correction plan. The owner will not be asked to repeat the same trial before the
local broader and multi-turn checks establish a concrete improvement.

### Debug diagnostics checkpoint on 1 November 2026

Added content-free numeric diagnostics to the active Mac Debug screen. The counts distinguish finalized
speech, accepted results, checks, no selected action, failures, suppression, and displayed cues.
Stop clears the counters and removes the section. No content logging or history was added.
The native UI runner passed three synthetic journeys, including displayed count and Stop cleanup.
The full repository regression suite passed. Broader model quality correction remains in progress.

### Model investigation outcome on 1 November 2026

Reproduced one repeated CLARIFY action through the original model and real arbiter in a progressing invented
conversation. Some prompt variants passed all development fixtures but failed multi-turn checks. Others
missed useful actions or intervened during routine agreement. Rejected these changes and restored the
committed model code. Kept the broad fixtures and failing opt-in conversation benchmark.
Preserved the verified short-speech correction and content-free diagnostics. The separate verification set
remains unused because no candidate passed the development gate. This does not establish broad accuracy
or fairness. No model weights changed and no real meeting content was retained.

Asked which direction to prioritize: a stronger downloadable on-device model, or Apple's built-in model
with narrower V1 coaching. A downloaded model preserves locality but adds storage and memory costs.
No new model dependency or download was introduced. Do not ask the owner to repeat the promotion trial yet.

## Composure model options on 1 November 2026

### User question

> What would be a good model to use on-device? Gemmma models from Google? Other open models specialized to this type of work? What if we provide users the option to use remote models as well? That is, if Claude Code is configured, use it; if the user has a Google AI subscription, use that?

### Research and recommendation

Checked current publisher documentation. Proposed Gemma 4 E4B and Qwen3.5-4B as the first local comparisons,
with Qwen3.5-9B as a Mac candidate if memory permits. These are hypotheses to test, not measured winners.
Recommended general instruction models before specialist tuning and a model-neutral replay benchmark.
Optional cloud providers would use official APIs, explicit user configuration, and a revised privacy flow.
Anthropic's rules direct third-party products to API authentication rather than consumer subscription credentials.
Google AI Pro includes developer credit benefits, but Gemini API access still requires project and billing setup.
Recorded the sourced proposal in specs/composure-model-strategy.plan.md. No provider integration or model download occurred.

### Local benchmark authorized

> If so, then perhaps using using better ondevice models is the better idea?

Recommended prioritizing stronger on-device models and deferring cloud integration.

> ok go for it then.

The owner authorized a Mac-first comparison of Gemma 4 E4B and Qwen3.5-4B using invented conversations.
Created a file-level benchmark plan. The current development host reports an M5 Pro and 64 GiB memory.
Application integration remains subject to measured quality and latency. Cloud remains deferred.

## Local benchmark checkpoint on 3 November 2026

### User requests

> try again

> is the current session maxed out?

Confirmed that work can continue after context compaction and resumed the pending benchmark.
The previous fixture export completed successfully. Added a background-first input regression and retained strict JSON parsing.
Compared the same 17 invented cases across Apple's shared-policy baseline, Gemma 4 E4B, Qwen3.5-4B, and Qwen3.5-9B.
Pinned public artifacts and optional Python dependencies. Local inference accessed no real meeting content or credentials.

All downloaded candidates returned valid structured replies but passed only 14/17 checks after actual Core cue arbitration.
Qwen's wrong early REPHRASE also prevented a needed PAUSE six seconds later.
Manual wording review found direct questions and unsupported speaker-role assumptions.
Recorded final replies and measurements in specs/composure-local-benchmark.evidence.json and the linked results document.
The separate verification set remains unused. No model is selected, and the production application remains unchanged.
The existing owner edit to Composure.xcodeproj/project.pbxproj remains outside this work.
The full repository suite, benchmark boundary tests, all-platform unsigned Composure builds, and source-style checks passed.
The opt-in model quality replays failed as recorded. Engineering checks do not satisfy the model adoption gate.

## Mac-only V1 and reference hardware on 3 November 2026

### User decisions

> We can skip Mobile. I don't think that's going to be very useful at this point given we already need to run models, process speech, listen to other apps and so on. Maybe, we just target macOS for the first version. That shoudl be more feasible I would think adn could potentially chnage our limitations.

> Yeah, but assume, at most a M3/M4 Macbook Air with 16GB RAM as the target machine.

### Scope change

Set V1 to macOS 26 or later on Apple silicon and deferred mobile requirements, builds, and acceptance gates.
Retained existing mobile source and Xcode targets for possible later work.
The performance reference is a 16 GB M3/M4 MacBook Air, using the M3 as the slower baseline.
The M5 development Mac's 64 GiB memory cannot establish reference-machine performance.
Keep context limits, deadlines, concurrency, and privacy controls until measurements justify a separate change.

Added failing shell tests before changing build routing. The tests reproduced both mobile builds under `all`
and the accepted `ios` command. The new builder tests Core and only active and generic ARM64 Mac destinations.
The `ios` command now explains the deferral before starting tools. CropPrint keeps its mobile scope.
Updated the profile, specifications, model direction, and manual checks. No new model was integrated or evaluated.
The next quality prototype remains a bounded local model on the 16 GB target, with simultaneous meeting-app and speech workload checks.
Verification passed the full repository suite, all 37 Bats checks, both unsigned Mac destinations, profile validation, and source-style checks.
No reference-machine performance check or new model quality evaluation occurred during this scope change.

## Evidence-first Qwen experiment and model choices on 5 November 2026

### User requests

> great, let's continue working on the composure app. I think you were planning to use the Qwen 4B models?

Confirmed the checked-in Qwen3.5-4B experimental baseline and the remaining quality and reference-machine gates.

> go ahead - any other embedded model choices that we could use? Did we try Gemma? What about GLM, Mistral, or Muse?

> You could look for more model choices on huggingface?

> I thik Meta Muse

> For wording, do you want to use a combination of Apple Foundational models + another model? That is, combine one or more modesl in a mixture of experts style to get better output?

> fair enough. try out your approach first.

> Ack on Muse.

### Outcome

Confirmed Gemma's final 14/17 action and Core scores rather than its earlier rejected parsing experiments.
Researched publisher model cards on Hugging Face and recorded the independent small-model shortlist.
Meta Muse Glimmer's published quantized text build exceeds the practical 16 GB combined-workload budget.
The owner acknowledged that limit. No additional model was downloaded.

Implemented optional evidence mode after failing tests. The model supplies an issue, confidence, and exact current-speech quote.
Application rules map observations to existing actions and reviewed phrases. Production behavior and Core rules remain unchanged.
The fresh direct Qwen baseline scored 15/17 actions and 14/17 Core replays.
Evidence policy 1 scored 13/17 actions and 12/17 Core replays. Policy 2 scored 14/17 for both checks.
Policy 2 still misclassified vague feedback, returned one invalid reply, and gave a false cue for an AI-output override.
No evidence policy passed. Kept verification unused and deferred Apple-generated wording until detection passes.

The 51 Python tests, 37 Bats checks, source-style checks, website checks, and 129 Core tests passed.
The full repository command failed because an unchanged native audio test crashed inside Apple's `AnalyzerInput.data(from:)`.
The host runtime reports macOS 27.2, and Xcode also reported an older installed CoreSimulator version.
Focused synthetic replays completed all 17 cases and failed their quality assertions as recorded.
Preserved the owner's pre-existing Xcode project edit. No microphone capture or real meeting content entered this experiment.
Detailed results and invented evidence are in specs/composure-evidence-prototype.results.md and its linked artifact.

## Independent models and automatic coaching requirement on 5 November 2026

### User requests

> ok. go ahead and try ministral and granite although given that Qwen, Gemma & Apple MF have failed so far, I have little faith in those other models doing any better. What can we do next? Do we abandon this project?

> The "user requested help" thing is a non-started unfortunately. It's not going to work. The whole idea is to do this "automatically" providing an "always on" sort of coach

### Clarification and outcome

Initially suggested user-requested help as a possible narrower product. The owner rejected that direction.
Recorded automatic, always-on coaching as the required product goal and removed the manual-help alternative from the proposed path.
Existing explicit Start and Stop privacy controls remain unchanged. No product pivot was implemented.

Downloaded and hash-verified pinned four-bit Ministral 3 3B Instruct 2512 and Granite 4.1 3B conversions.
Used the same frozen 17 invented development cases and unchanged direct and evidence policies.
Corrected a tokenizer warning through a scoped supported flag after adding failing tests.
Verified the actual tokenizer pattern against the pinned publisher Tekken data.

Ministral direct output passed 15/17 action checks and 14/17 Core checks. Evidence mode passed 7/17 for both.
Granite direct output passed 9/17 action checks and 5/17 Core checks. Evidence mode passed 10/17 for both.
Reviewed direct questions, inferred feelings, wrong interventions, a stale issue, invalid output, and a false cue.
Repeated five invented cases to diagnose strict-parser failures without repairing output or changing acceptance labels.
No candidate passed adoption. Kept the separate verification set unused and the production model unchanged.

Recommended stopping generic model searches and auditing errors before a bounded automatic detector experiment.
The proposed next stage preserves automatic timing, tests a closed observation contract, and considers reviewed training data only if needed.
The project should stop if a bounded automatic-coaching trial cannot produce useful advice under its hardware and privacy constraints.
The current small authored set does not establish that automatic coaching is impossible or that a task-specific detector will succeed.

All 54 Python tests and 37 Bats checks passed. Core's 129 tests passed in the full run.
All four focused Core replays evaluated 17 cases and failed their quality assertions as recorded.
The required full repository command again failed in the unchanged native audio test target with signal 5.
The owner's Xcode project edit and all frozen evaluation source files remain unchanged.
Detailed results are in specs/composure-additional-models.results.md. The proposed next decision is in specs/composure-next-decision.md.

## Bounded automatic detector experiment completed on 6 November 2026

### User authorization

> ok go ahead.

The owner authorized the proposed failure audit, constrained detector, and bounded timed-conversation experiment.
The automatic, always-on requirement remained in force. No manual-help alternative was implemented.

### Implementation and evidence

Added a finite token trie, exact current-speech span references, a strict observation parser, and fixed reviewed wording.
New boundary tests failed before implementation. An actual MLX check verified that illegal high-scoring tokens were masked.
Created and hashed four invented eight-turn conversations before inference, with 12 target windows and 20 required silences.
Fixed the trial gate before scoring: 32 valid replies, zero wrong displayed cues, and at least 10 useful delivered cues.
Kept the original 17-case expectations and the independent verification set unchanged.

Iteration one passed the restricted delivery gate with 11 useful cues and no wrong displayed cues.
It still proposed five unnecessary cues that Core withheld. Used the second permitted iteration to improve resolution and uncertainty distinctions.
Iteration two delivered all 12 target cues and no wrong cues, with two unnecessary proposals withheld by cooldown.
Both restricted trials passed, and all 98 scored outputs belonged to their finite catalogs.

The original gate still failed: 8/17 Core checks in iteration one and 10/17 in iteration two.
Four expected cases were outside the restricted scope. The final supported-or-silence slice passed only 10/13.
The model still mislabeled factual feedback as unsupported certainty. Earlier wrong advice suppressed a needed later cue.
The authored conversation pass does not establish generalization, independent usefulness, or a low false-cue rate outside cooldown.

### Decision and validation

Completed the two-iteration budget and stopped prompt iteration. No detector or downloaded model entered the native application.
Recommended pausing automatic feature development unless the owner chooses a separate reviewed-data, calibration, and training investment.
If that investment is outside the intended budget, stopping Composure is the recommended decision.
The independent verification set remains unused. No training, cloud request, real meeting data, or microphone capture occurred.

All 79 Python tests, repository shell checks, website checks, and four new native gate checks passed.
Both active and generic unsigned ARM64 Mac builds passed. Core's 129 tests passed during the full run.
The full suite still failed because the unchanged native audio test process crashed.
Preserved the owner's Xcode project edit. Measured results and reproducible evidence are in specs/composure-automatic-detector.results.md.

## MonoMark product definition on 13 November 2026

### User request

> Ok. I want to work on a new app. This is going to be a very fast, very simple Markdown Viewer for MacOS. It's inpiration is the excellent MonoReader "https://apps.microsoft.com/detail/9nhr7vv7zwkt?hl=en-US&gl=US" app. It does only one thing: display rendered Markdown files in a monospace font. It shows a left side bar for the table of contents. It is fast, simple and convenient. I want to build that but with some variations. 1) The right sidebar has 2 tabs: a] the file view - which shows all Markdown files in a tree structure within a folder if it is started in a folder. selecting a different markdown file switches what file is displayed. b] the toc view which shows the table of contents. crucially, it should also include figures, tables etc as a sub-elements in the toc so it is easy to jump to them. 2) the monospace font and size for diffrent elements (headings, body etc.) are configurable. 3) it is only a viewer; not an editor. 4) the focus is on speed, memory/cpu footprint minimization and otpimization for viewing clarity 5) it should support latex, mermaid js diagrams, syntax highlighting for code sections, emojis renderings, images and such so that I can view fairly complex markdown files in it 6) Links/sources for any embedded links should be avialble in a separate 3rd left sidebar tab showing "links". This allows me to navigate. HOvering over a link should show me a few options: navigate to it [browser if external, in-viewer if internal or reference to another file in the folder], copy it. MacOS is our primary target with iOS being a secondary target. For iOS a smaller subset of features is fine if we need to but ideally it would be the same experience (iOS & iPadOS).

### User clarifications

> One sidebar on the left

> MacDownMono might be a good name?

After the agent identified the existing MacDown editor, the owner replied:

> oh then lets rename. how about MonoMark?

### Output summary

Used MonoMark as the working product name and recorded the confirmed left sidebar and three tabs.
Created specs/monomark.product.md and specs/monomark.status.md, and registered them in the specification index.
Separated confirmed requirements from proposed caption rules, navigation, privacy defaults, architecture, and performance acceptance.
Recommended a native shell and bundled WebKit rendering as a hypothesis for a bounded prototype.
Kept math fonts, Markdown extensions, folder access, mobile layout, and combined renderer resource costs explicit.
The MonoReader listing exposed no usable interface details through automated access. The reference description remains owner-supplied.
No application implementation, platform floor, performance threshold, or dependency selection is claimed as complete.
Repository validation passed: the profile check, 79 Python tests, and 37 shell contract checks.

## MonoMark window and keyboard refinements on 13 November 2026

### User request

> ok. some additional refinements: 1) the app shouldl support a "single screen full screen view" - MarkdownView is a bad example. Their full screen view tries to bee fullscreen on all windows and its either fullscreen or nothing. Our app shoudl support both a "full screen on this screen" view and a "window mode" with the ability to swtich. 2) Pay attention to keyboard shortcuts such as open, Esc for close, print, zoom in / zoom out, pan , scroll etc.

### Output summary

Extended the product brief with per-window full screen on the current display and a resizable window mode.
Required other displays to remain usable and previous window geometry and reading state to survive switching.
Added proposed Mac shortcuts and Escape rules that dismiss temporary UI, exit full screen, or close a window in that order.
Specified focus-aware scrolling, horizontal panning, native printing, and multi-display and keyboard acceptance checks.
The native full-screen mechanism and any fallback still require prototype validation under both Spaces settings.
These changes define planned behavior. No application implementation or runtime validation is claimed.
The profile check, 79 Python tests, 37 shell checks, specification links, history JSON, and whitespace validation passed.

## MonoMark reading-state and large-document refinements on 13 November 2026

### User request

> That product spec looks good. Some additional refinements: 1) In the user's home folder, maintain a cache of reading positions, settings etc. per file loaded. 2) Use optimized techniques to load and view very large documents. For example, memory mapping, lazy loading, etc. 3) Given navigation requirements between documents, a tabbed interface for viewing may be appropriate 4) link previews may be a good addition (e.g: to another markdown document, show the preamble similar to how google docs does it 5) a most recently used menu item list may be a good 4th tab to add -- basically, every markdown fiel I have ever viewed with the application on that machine 6) check how zed renders markdown tables with alternative row and column colors 7) Adhere to how macOS, iOS & iPadOS handle keyboard shortcuts ; don't invent your own mappings. best to look at what Pages does for top of document, bottom of document etc.

### Output summary

Recorded the owner's approval of the baseline and added persistent per-file state under platform application-data directories.
Separated durable settings and complete viewing history from disposable caches. Added the History sidebar section and native Open Recent menu.
Defined source-aware large-document indexing, safe mapping or bounded reads, virtualized rendering, full search, and bounded printing.
Added document tabs, lightweight inactive state, and bounded local Markdown link previews that do not record visits.
Reviewed pinned Zed Markdown source: header styling, alternating body rows, and grid lines are present, while column banding is absent in that path.
Recorded optional column banding as a MonoMark design choice, without claiming visual testing of Zed.
Checked Apple Pages documentation for Mac and iPhone/iPad hardware keyboards. Replaced speculative shortcuts with platform conventions.
Mac Home/End scroll without moving selection. Pages mobile reading view uses Command-Up/Down for document boundaries.
Distinguished Pages view zoom from text-size changes. Removed the earlier Escape-to-close-window proposal in favor of native Close behavior.
These are specification changes only. No application source, storage engine, dependency, or measured runtime result was added.
Validation passed: the profile check, 79 Python tests, 37 shell checks, specification links, history JSON, and whitespace checks.

## MonoMark implementation authorized on 13 November 2026

### User requests

> great. implement it now.

> Some more refinments as I see what you are building: 1) On any artifact such as a diagram, equation or table, show a series of Copy As buttons (only icons) but with hover explanation that copies either raw data (tables as CSV, diagrams as source data, equations as latext, code as text etc.), rendered (tables as CSV/TSV/Pipe separated values), diagrams/equations as PNG and so on. 2) Support both dark, light and system modes (unless that is automatic fo rall Mac/iOS/iPad os-es for native apps).

> when you are done with that, additional features: 1) highlights - I should be able to highligth text (highlighter colors); these are stored as additional data in the app; not on the markdown 2) comments - I should be able to highlight sections or sentences or fragments nad add comments - again app level data, not stored in the markdown file 3) AN option to write back the comments and highlights into the markdown file as a separate section [marked as auto-generated and potentially replaced on each export action] -- Comments and highlights are in a right sidebar. I know this is advanced but one problem I often have is the inability to take notes as I read a markdown file. A second tab in teh right sidebar could just be notes as I read. Notes could be markdown/plaintext - also included in the export back option and saved separately in the ap; not the file.

> ok - and in the export aspect - that could be a menu option - Instead of Save - Export which automatically expoerts into the file. But not calling it save allows us to distinguish ... but at the same time perhaps its good to callit save. i am not sure. wdyt?

### Decisions and progress

Implemented the reader and artifact-copy/appearance stage before the separately requested annotations stage.
Recommended a File menu action named “Export Notes and Annotations to This File,” with app-local automatic persistence.
Keep native Save and Command-S unassigned. A separate “Export a Copy…” action can preserve the original source.
The core uses tested link, file, preview, preferences, and SQLite contracts. The renderer uses a worker and a bounded viewport.
Mac and mobile targets compile. Universal Mac output contains arm64 and x86_64. Native WebKit smoke renders tables, math, and Mermaid.
The native UI runner fails before test execution because unsigned execution is killed or ad hoc bundle loading has a Team ID mismatch.
The full repository run still fails in unchanged ComposureModelsTests with signal 5. Record that independently of MonoMark.
Large-document measurements remain synthetic Node indexing evidence, not reference-machine or full-app acceptance.

> qq -- MonoMark should probably filter out <! -- comment lines. For example, Isee the file copyright being rendered. Two options - We can show that in a separate formatted box instead of displauing it as raw text ,or we can ignore it.

Chose to hide document comments. Added block and inline regression cases while retaining comments inside fenced code.
Xcode builds now rebuild the offline bundle so parser changes do not remain absent from the packaged application.

> a final refinment - we probably could allow users to choose default colors for headings, captions, equations, callouts, table background/column/row alternate colors etc from a palette. a set of sensible defaults for light, and dark modes would be good to start with. please add this to the list.

Added palette customization to the product specification, with separate sensible light and dark defaults and a reset action.

> btw, when will teh app be done?

Reported that the runnable core reader exists, PNG validation needs correction, and annotations/export/palettes remain pending.
Clarified the staged delivery and did not provide an unsupported ETA for the full expanded scope.

> ideally, you should write epics > features > tasks | bugs in github issues and track your work ther so its somewhat easy to see what is done and what is left.

> are you working?

Created and verified the MonoMark epic at https://github.com/priyavijaikalyan2007/rapid/issues/1.
Added seven native sub-issue features and twenty task or bug children, with separate implementation and acceptance criteria.
The current default GitHub CLI account had read-only repository access. Used the existing repository-owner account after verifying ADMIN access.
The PNG smoke failure came from waiting for fonts or animation frames while WebKit was occluded.
Bounded the font wait and let native snapshotting synchronize paint. The real app now emits a nonempty PNG and cleans up the capture surface.
Dark rendering, ten artifact-copy controls, math, and Mermaid are present in the native smoke evidence.

The user repeated “are you working?” during verification. Confirmed active work and explained the remaining stages.
Visual inspection then found missing SVG styles and labels despite a nonempty PNG.
Flattened safe diagram styles before sanitization and corrected the root Mermaid HTML-label setting.
A real Mermaid regression test now checks surviving label text. Native PNG inspection confirms readable labels and connectors.
The renderer tests pass with 98.35% measured line coverage for loaded modules, and native-core coverage remains 94.98%.

Committed and pushed the reader checkpoint as b9677e7, then closed six verified GitHub tasks.
Implemented a separate annotation stage with local SQLite highlights, comments, and coalesced Markdown/plain-text notes.
Added a native right inspector and quote anchors that restore mounted highlights and report unattached quotations.
Added explicit Mac file/copy export and mobile export-copy/printing actions. Export preserves source outside marked sections.
The native smoke confirms a visible highlight, saved comment, recovered notes, and a generated export file.
Manual native UI checks confirm the inspector, note input, and export menu. Added standard note-editing menu commands.
Physical mobile execution, signed sandbox export grants, extensive-edit anchor acceptance, and palette controls remain open.
Direct autosave-controller tests exposed a close-time race when another edit arrived during an active write.
The flush now waits until the latest pending edit is durable. The reproducing regression fails before this fix and passes after it.
The current native suite passes 56 tests at 96.78% line coverage. The renderer passes 34 tests at 98.60% for loaded modules.

Committed and pushed annotation checkpoint 639ab63. Ten task or bug issues are now closed across the two checkpoints.
The epic separates implemented behavior from pending native acceptance. Palette customization remains planned.

## MonoMark UX refinements on 14 November 2026

### User request

> nice! some UX elements I noticed: 1) I should be able to click on an annnotation or highlight to jump to that annotated line. i know its brittle but that's ok. 2) when in folder view, teh open document should be highlighted in the Files view. 3) the path to the open document should be displayed in the title bar and should be "copyable" if I want to. 4) I don't like your button layout in the settings dialog? Shouldn't they be horizontal; why vertical? 5) syntax highlighting on code doesn't seem that good; I see obvious words like true/false highlighted but c# code, sql and java look the same? 6) each annotation or highlight appears to be a separate panel; if so, a few UX refinements: a] an inline toolbar at the top to expand all, collapse all panels, b] a new annotation panel is always expanded; c] clicking a panel expands it if it is collapsed; c] search of annotations is probably valuable 7) search in notes may be valuable? 8) I see you have chosen fixed fonts but my mac has several monospace fonts I prefer installed such as JetBrains Mono and Atkinson Hyperlegible. You should let me choose the font from teh system too. 9) Probably the About MonoMark dialog should show more than just the name. Example look at CropPrint for how we show build numbers, version numbers, copyrights etc. 10) We need lightweight help similar to cropprint - primarily dealing with annotations and comments and how they are stored etc; 11) It might be nice to have a "default paper size" that then is used to show how many "pages" are there nad which page we are on. This will be calculated and may not be precise but that's ok. 12) It might be also good to show a "print" vs "document" view similar to how Microsoft Office does it or a "Pages" vs "Pageless" view similar to how google docs does it. Basically, render in paged boxes vs "pageless" continuous view which is the current model. File the 12 items and categorize into bugs/features and link to the appropriate feature adn then continue working on this.

> sorry ocntinue

Filed all twelve items as issues #30–#41, categorized as five bugs and seven enhancements.
Added page-layout feature #29 and native sub-issue links to the appropriate feature parents.

First UX step adds saved-quote navigation, active file rows with ancestor expansion, title-bar path copying, a horizontal settings footer, and richer code token styling. Regression tests pass and the Mac targets compile.

The second UX checkpoint adds collapsible/searchable annotation panels, contextual native note search, installed font families, build-aware About information, and offline Help. Native QA in an isolated bundle confirms JetBrains Mono and Atkinson Hyperlegible, horizontal settings actions, new expanded panels, Collapse All, note input, Command-F, and Command-G. A regression also protects precise offscreen quote scrolling.

## 14 November 2026: Continue toward completion

User: "ok great. so is the app finished?"

Assistant summary: The development build works, but palettes, broader acceptance, physical-device checks, and release work remain.

User: "then please contnue working on the app."

Implementation response: Continue palette customization first, then remaining Mac acceptance work. Keep GitHub evidence current.

## 15 November 2026: Workspaces and multiple documents

User: "Another final piece of functionality I thought of: can you add the conccept of \"workspaces\" - that is whenever I open a folder, treat as a workspace and then allow me to switch workspaces. It doesn't hvae to super perfect; just allows me to rapidly swtich. Also, is the multi-tab interface (I can have multiple open files) in your issue list?"

Assistant summary: Native Mac tabs already exist and their lifecycle checks are in #11. Add lightweight persisted folder workspaces with a recent-workspace switcher and remembered documents. Feature #42 tracks this work and #45 explicitly tracks multiple open documents.

User: "ok are we done -- how much is left to do on teh app before I can use it? :)"

Assistant summary: The current Mac build is available for trial use. Workspace/tab validation and remaining Mac reliability checks precede a daily-use recommendation. Large-file, physical-device, and release checks remain.

User: "ok keep going."

Implementation summary: Palette checkpoint d55c6d3 is pushed. Workspace implementation passed native and renderer regressions, all unsigned builds, and isolated Mac navigation/tab/note checks. Continue remaining Mac acceptance after committing the workspace checkpoint.


15 November continuation summary: Added and pushed adaptive palettes (d55c6d3), persistent folder workspaces and Mac multi-tab verification (da78951), native image-copy/pasteboard fixes (dc5e8bc), and offline package-integrity fixes (32d0b47). Native PNG evidence verifies equation/image/diagram pixels, cancellation, and unchanged source. All unsigned platforms and 89 Core/61 renderer tests pass. Prepared a verified local universal Mac ZIP for trial use. Release acceptance remains open and no publication occurred.

## 15 November 2026: Reader review bugs

The owner reported nine items while reading a local specification: inline code lost its monospace appearance,
path copying dismissed too early, file clicks reused the current tab, preamble lines joined, heading highlights
appeared blank, annotation jumps damaged the following table, subsection numbering was absent, source-line
numbers would help, and exported comments looked like highlighted quotations.

Response: Reproduce the bugs with synthetic fixtures and track all nine items. Keep ordinary file clicks in
the current tab and offer Command-click plus the existing context menu. Add optional source-line breaks
and a source-line gutter. Preserve author-controlled numbering and track automatic numbering as a proposal.

Implementation summary: Filed #47–#55. Fixed font fallback, stable path copying, heading/whitespace anchoring, table
structure, and export presentation. Added Command-click, optional source breaks, and padded block-start source lines.
Native QA found a modifier timing defect. The current event now supplies flags and two tabs were verified.
Actual WebKit checks pass before and after annotation navigation. Automatic numbering remains a proposal.

User follow-on requests: Add selectable auto-reload and a Refresh button, section/line references in exports,
and a monomark command for folders (including dot paths) or multiple files. Then add inline annotation export,
notes at the file end, and separate-file export for annotations or notes. Complete these after the review checkpoint.

Reload/launcher/source-reference summary: Added event-based replacement-aware observation, the auto-reload setting,
manual Refresh, a bundled command-line launcher, and a native installation action. Added export section/line references
and source-stamp protection. Native QA confirms both reload modes, two-file launch, folder launch, and installation.

Additional user request: After exports, resolve implicit Markdown file references into new-tab links and fuzzy numbered
section references into document jumps. Filed #61 and #62. Keep this optional, conservative, and workspace-scoped.

Inline/selective export summary: Added an explicit native content/placement/destination dialog. Core tests cover
complete-block insertion, source preservation, CRLF and missing final newline, repeat replacement, adjusted line
references, missing locations, literal markers, and source alias protection. Generated sections keep original
block IDs stable and cannot steal a highlight. Real WebKit confirms stable repeat export and notes-only output.
Native UI confirms a separate notes file, current-file notes at the end, and local note retention after export.

## MonoMark reference links and clipboard checks — 17 November 2026

The owner asked whether content Copy and comment/annotation Paste work and authorized release checks after features. Native QA copied a selected rendered sentence with Command-C, then pasted its exact text into an annotation comment and Notes with Command-V. Optional implicit references passed actual native tab opening and section jumps. All unsigned platforms compile, with 112 Core and 96 renderer tests passing. Release checks follow. No distribution signing, upload, or publication occurred.

The owner selected Mac App Store, then asked whether both store and downloadable builds are possible. Both routes are planned under #65, with shared code and separate signing. Release checks reproduced and fixed history recovery after replacement (#63), then added tested privacy resources (#64). Available certificates were inspected read-only. No upload or publication occurred.

The owner requested a generated icon. The built-in image generation tool produced the graphite/ivory Markdown icon. All ten Mac sizes were added and compiled. Signed sandbox testing exposed missing WebKit helper permission. After the entitlement correction, the signed review harness exited successfully. The container report remains inaccessible to the host, and native automation is unavailable. A tested two-retry limit prevents repeated helper crashes from looping. No uploads or publication occurred.

Final checkpoint: generated icon integrated and previewed at small sizes. Refreshed universal Mac trial ZIP from committed a37978c1e9f2, 5,957,866 bytes, with checksum, revision, architecture, resource, license, privacy, launcher, and ZIP checks. Final native artifact tests verify PNG pixels and isolated pasteboard round trips. 121 Core and 96 renderer tests pass. Copy from rendered content and Paste into comments and Notes were verified earlier through the native UI. Open release gates remain under #65. Trial artifact is unsigned and unnotarized.

## MonoMark submission preparation — 17 November 2026

User: "cool. keep going - let's prepare for release and submission to the app store. are all features completed?"
The owner selected Free, authorized reuse of CropPrint's private App Review contact, and stated:
"yes all apps in this repo are being released under Outcrop Inc."

Prepared a Mac-only listing draft, reviewer instructions, synthetic fixtures, support copy, safe local archive/export tooling,
and version/build/category/team metadata. The feature readiness matrix distinguishes implemented Mac behavior from remaining
selection, large-table/printing, provider, performance, display, and mobile acceptance. Native/browser automation is unavailable.
All scoped builds/tests pass. The full repository command still fails in unchanged ComposureModelsTests with signal 5.
The signed archive attempt follows a clean source commit. No upload or App Review submission is implied by local export.

The clean-commit Mac archive succeeded: version 0.1.0, build 77, source 9fbcc9004bbb. Strict signature checks confirm the Outcrop team. Binary architectures, debug symbol UUIDs, privacy/icon/license/category, and build provenance were verified. Local App Store export failed with No Accounts and no matching provisioning profile. The owner was asked to sign in through Xcode Settings > Accounts. The native/browser host remains unavailable. A separate regression reproduced and fixed empty optional-authentication arrays on system Bash. No upload, App Review submission, or release occurred.

## Finish MonoMark before submission — 17 November 2026

User: "1) Let's finish the remaining work firt. 2) let us release under the version number 1.0.0 + build number / revision."
The release target is now 1.0.0 across native products, the renderer, and listing. Normal builds derive a numeric build from Git or BUILD_NUMBER. About retains separate build and revision fields. New tests first failed for the old versions and invalid build input, then passed. All unsigned Apple builds and 121 Core/96 renderer regressions pass. Mac and device plists report 1.0.0 build 78 in this verification. Submission remains paused while the remaining functionality is completed.

Completed the logical selection stage before submission. New failing regressions covered virtualized endpoints, drag release, Shift extension, native menu/keyboard Select All, clipboard budgets, stale replies, and selectable old content during replacement. The actual WebKit smoke then verified 60 offscreen anchors, exact partial/full-document text, copy larger than 4 MiB through an isolated native pasteboard, source preservation, and bounded mounting. Remaining work continues with large tables and print acceptance.


User: "continue." Continued the remaining MonoMark 1.0 work before submission. Bounded large tables now preserve full-grid Copy and source ranges. Print jobs enforce explicit limits, ignore cancelled replies, and restore reading content on AppKit completion. Native synthetic tests verify 20,000-row viewing and exact Copy, plus all 240 rows in a 12-page PDF. Remaining release gates stay open.


Continued native release checks after #15. Hidden-window artifact PNG checks pass. A new native test reproduced pending PNG output overwriting a later text action. Request generations now cancel that output. Renderer completion identifiers preserve a newer copy overlay. All scoped builds, 125 Core tests, 124 renderer tests, and native review/artifact regressions pass. Next work addresses annotation reattachment after external edits.


Completed full-document quote recovery for #20. Tests first reproduced reused block identifiers, hidden duplicates, stale recovery responses, and missing visible portions of multi-block highlights. The worker now resolves unique quote contexts across the full index. Navigation and export share temporary current locations. Original stored anchors remain unchanged. Actual WebKit acceptance follows a highlight past 600 inserted paragraphs, exports line 1203, and rejects duplicate/deleted quotes. 125 Core and 137 renderer tests, unsigned platform builds, and the combined native review harness pass. Native/browser automation still fails to start. Remaining interactive, provider, reference-hardware, signed-distribution, and physical-device checks stay open.


## Complete release checks in sequence — 18 November 2026

User: "go ahead and finish these off one by one." Started with lifecycle acceptance. Failing SQLite and native regressions exposed deleted-history resurrection, out-of-order same-visit checkpoints, lost restored-tab state, unreliable tab activation/cleanup, and notes stranded after replacement followed by rename. These cases now pass. History schema version 2 migrates existing data and rejects future schemas. The native harness verifies tabs, Find focus, renderer release/reactivation, reload options, rename/deletion recovery, and workspace switching. Signed provider grants remain next. No upload or submission occurred.


## 18 November 2026: Sequential release checks

The owner requested completion of remaining checks one by one. The owner signed into Xcode and authorized the Keychain request. Native mixed-document profiling and signed artifact checks pass. Complete resource attribution and slower hardware remain separate. The UI runner now has matching development signing but stalls before main. Local App Store export now reaches Apple and requires the latest Program License Agreement. The owner was asked to accept that agreement directly. No upload or submission occurred.


## 18 November 2026: Signed exports, native appearance, and screenshots

The owner accepted Apple's agreement and requested continued release work. Both local signed distribution exports now succeed. Signed review and lifecycle checks pass. Native appearance and one-display presentation pass through actual compositor captures. A view-cache false result was investigated, and all proposed UI changes were removed. Four full-app screenshot drafts use public examples and synthetic reading data. Provider grants, VoiceOver, multiple displays, reference hardware, final store-account review, and publication gates remain explicit.


## 18 November 2026: Exact signed local candidate

The owner requested continued work. The exact 1.0.0 build 86 candidate now exports through both channels from clean 89853dba9ca7. Its signed review, lifecycle, presentation, and artifact checks pass. The direct ZIP passes integrity checks. Local artifacts and checksums are recorded. The working tree's unrelated Xcode scheme edit stays untouched. The remaining real-provider check was presented to the owner because the native interaction host still cannot start. Other manual and publication gates remain explicit.


## 18 November 2026: Remaining release preparation

The owner requested completion of the remaining work. Native/browser CUA remains unavailable. The macOS accessibility fallback reports disabled UI automation, so the owner was asked to enable Codex Accessibility or perform the manual checks. No notarization profile appeared in the default Keychain lookup, and no notarization credential environment variables are present. The owner was asked to create the Outcrop profile directly in Terminal. Live support/privacy URLs return HTTP 200 but omit MonoMark. Prepared public copy passes website checks and a deployment dry run. Proposed store questionnaire answers now cite Apple's current definitions. No deployment or notarization submission occurred.


## Notarization and published pages on 18 November

The owner explicitly approved the notarization upload and publication of the two public pages. Xcode used its signed-in Outcrop account to upload the Developer ID archive, then exported the notarized app. No new app-specific password was needed. Apple's attached ticket validates, code signing verifies, and the macOS distribution policy returns no errors. The returned executable retains both original Mach-O UUIDs and source 89853dba9ca7. The notarized ZIP passes integrity checks. The post-notarization native review passes. This was a notary-service upload, not an App Store build upload or App Review submission.

The support and privacy pages are deployed from clean 6565781 and verified live. The public-page record contains the Cloudflare version. The terminal host is cmux. This Mac calls its Accessibility permission Device Control and Data Access. After the owner enabled cmux, native AppleScript accessibility automation became available. The enhanced accessibility tree exposes SwiftUI controls. Real folder-open and save-panel export/cancellation pass using only synthetic files outside the app container. Cross-process/provider recovery and VoiceOver remain separate.

The owner then reported settings lost after restarting the app. Bug #69 is a release blocker. Test normal-mode per-file recovery and new-document defaults before selecting a final submission build. Demo/smoke modes use temporary stores, but that observation does not close the reported bug. An earlier metadata-count inspection was rejected by automatic approval review as outside synthetic scope. The owner was asked for bounded settings/saved-tab metadata access for a controlled restart test. No private document text or comments were inspected.

## Settings example and issue completion question — 18 November 2026

User: "all settings reset. for example, if I turn on source line numbers, next tim eI start the up, its off."

User: "ok - also I see a number of issues open under the primary epic. when will those be done?"

Reproduced lost application defaults in the native harness before the fix. Reader settings now save automatically, including before a file opens. Complete preference round trips and a separate-process writer/reader test pass. Existing document overrides remain. Synthetic sessions isolate reader defaults from personal data. The native review, 141 Core tests, 138 renderer tests, all configured Apple builds, source checks, and repository checks pass. The installed build is unchanged, and a replacement signed candidate is still needed. The GitHub audit found 15 open records, including the epic and parent features. Annotation children are complete. Remaining work includes permission/accessibility checks, physical/reference hardware, store preparation, and an optional numbering proposal. Completion of external gates cannot receive a reliable date until the required access and hardware are available.

Build 90 archived and exported locally through both distribution routes. Its signed review exposed interference between the new settings check and the shared selection fixture. The test now uses its own synthetic document. A separate signed QA review passes. Both initial failures remain recorded. The clean replacement candidate must include this test-isolation change. The GitHub epic/release descriptions were refreshed, completed annotation feature #5 closed, and pending Mac checks were separated from deferred mobile and optional numbering work.

The subsequent signed review still failed after fixture separation. Diagnostics captured a document epoch change during selection. Metadata-only file events caused a reader reload. Bug #70 now tracks that defect. Its failing regression is fixed without losing actual write or permission-loss detection. All seven watcher tests and signed QA review/artifact/lifecycle pass.

User hardware reply: "Neither is available."

User: "one final bug - I see that teh app starts as a small window always; I would prefer to open maximized." The next patch will open regular windows at the screen usable bounds without entering full screen. Extra-hardware acceptance remains pending.

Implemented maximized regular-window startup for #71. The native test first failed on the small initial frame and now passes for usable bounds, regular window style, appearance, and explicit presentation. The runtime dependency audit reports zero known vulnerabilities. The next clean signed candidate will include settings #69, metadata reload #70, and startup #71.

## Resume after travel — 21 November 2026

User: "ok go ahead. was traveling."

The Mac is unlocked. Signed build 93 now passes the pending compositor/startup-window check and repeated review/artifact checks. All four exact-candidate suites pass. Local packaging verifies signatures, both architectures, matching symbols, checksum and ZIP integrity. Runtime dependencies report zero known vulnerabilities. Public support/privacy pages include MonoMark. The installed app and personal reading data remain untouched. Updated release evidence distinguishes build 93 from historical notarized build 86. New notarization approval and the remaining manual/store gates are still required.

Closed GitHub bugs #69, #70 and #71 after publishing exact-candidate evidence. Refreshed the epic, release/store tasks, and hardware availability records. Thirteen records remain open, including parent records and the optional numbering proposal. Retried App Store browser access, but its host remains unavailable. Build 93 awaits notarization authorization. The installed app remains unchanged.

## Approved build 93 notarization — 21 November 2026

User: "yes submit." This answers the specific request to upload build 93 to Apple notarization.

Uploaded the verified archive through Xcode's Outcrop account and exported the notarized app. Ticket, signature, Gatekeeper distribution policy, version/source/UUID comparison, post-notary review, ZIP integrity, and extracted signature/ticket verification pass. The notarized ZIP is recorded in specs/monomark.release-candidate.json. No App Store upload/review submission or public distribution occurred. The installed copy and personal reading data remain untouched.

## Owner next steps after notarization — 21 November 2026

User: "ok what's enxt what do I need to do?"

The next owner actions are to try the notarized build 93 using copied documents and check/create the Outcrop macOS App Store Connect record. Test settings and reading-data retention after restart, folder/provider reopening, exports, and available accessibility checks through the manual checklist. The prepared record values are MonoMark, macOS, English (United States), bundle ID us.outcrop.MonoMark, and SKU monomark-2026. Apple's current app-record instructions were checked. Browser automation remains unavailable. The owner should provide the record link and test results before the next upload/preparation stage. Extra-hardware checks remain unexecuted.

## One app record across platforms — 22 November 2026

User: "ok - since we are shipping this app for mac, ipad and ios - do we need an app or app bundle?"

Checked Apple's current app-record, platform and app-bundle guidance. Recommend New App with one MonoMark record for macOS and iOS. The iOS build supports iPhone and iPad. New App Bundle groups separate products. Platform targets must share the bundle ID for universal purchase.

The Mac target uses us.outcrop.MonoMark, but mobile still uses us.outcrop.MonoMarkMobile. Task #72 records alignment, signing and device validation before the mobile upload. This documentation change does not modify the notarized Mac build 93.

## Mac listing materials — 22 November 2026

User: "ok I seelected both platforms; I am being asked for mac app detailed information such as screenshots etc. let's work ont hat."

Prepared a Mac listing handoff and local ZIP containing four existing, visually reviewed 2560 × 1600 RGB screenshots, individual copy-ready text fields, and reviewer notes. Verified image checksums, PNG format, Apple screenshot dimensions, field lengths and ZIP integrity. The original screenshot revision/date remain explicit. A build 93 refresh could not read the public fixtures through the signed sandbox. Its fallback document was rejected by the capture workflow. No replacement screenshots were accepted. Native launch required execution outside the tool sandbox, and macOS denied writing the proposed fixture folder. No private reading data was inspected.

Browser access remains unavailable. The owner reports selecting macOS and iOS. Saved listing fields remain unverified. Metadata keeps the Mac listing scope separate from the two-platform record. The initial repository check caught that distinction, and the corrected metadata passes the Python checks. Remaining repository checks are recorded in the task result. No App Store build upload, screenshot upload, review submission or public release occurred.

## Recover removed App Store record — 22 November 2026

User: "hm. I had a typo in the first app create; i called it MonoMakr instead of MonoMark. I removed that app but the bundle ID is not longer visible when I create a new one. what should I do?"

Checked Apple's current remove/restore and app-information instructions. Recommend restoring the original MonoMakr record through Apps > All Statuses > Removed Apps > App Information > Restore App, then editing its localized Name to MonoMark and saving. This preserves the original bundle ID and SKU. The record's actual restored state remains unverified. Apple notes that SKUs cannot be reused and bundle IDs cannot be reused after a build upload. If restoration is unavailable, contact Apple Developer Support before changing the application identifier. No app/account changes were made.

## Encryption declaration and unavailable name — 22 November 2026

User: "ok that's done; we also need to do this: \"Specify your use of encryption in Xcode by adding the App Uses Non-Exempt Encryption key to your app's Info.plist file with a Boolean value that indicates whether your app uses encryption. Learn More\""

User: "looks like the app name is already taken: \"English (U.S.) Name couldn’t be saved because the app name you entered is already being used. If you have trademark rights to this name and would like it released for your use, submit a claim.\"."

User: "we will hvae to change the name ..."

Verified ITSAppUsesNonExemptEncryption=false in Mac source, build 93 archive and notarized app. Mobile lacked the key. Added a failing release-contract test, then the mobile Boolean false declaration. All 11 release-contract tests and repository checks (96 Python, 49 Bats) pass. Unsigned iOS device and Simulator builds pass outside the restricted tool sandbox, and both generated property lists retain Boolean false. The initial restricted build blocked Swift macro processes. Apple documentation confirms false covers no encryption or only exempt encryption, including linked libraries. No signed Mac artifact changed or upload occurred.

Asked the owner to select Outcrop Markdown, Outcrop Markdown Reader, MonoMark Reader, or a free-text name. Availability is not confirmed. Name selection and corresponding app/listing rename remain pending. The existing bundle ID can stay unchanged.

## Short replacement-name candidates — 22 November 2026

User: "odd -- I searched in the app store and I didn't find an app by that name at all."

User: "Outcrop Markdown is too long. We need a pithy one word name."

Checked Apple's app-record naming FAQ. Public search does not establish whether a name is available for a new or renamed app record. Suggested Marklet as the preferred short name, with Monoleaf, Marklit and Leafmark as alternatives. These are creative candidates, not verified available names. No rename or store changes occurred.

## Anagram-based name exploration — 22 November 2026

User: "we can do a pronounceable anagram of monomark too ... or monospace markdown using a subset of characters. give me more suggestions while I check the rest."

Generated and checked exact MonoMark anagrams Monokram, Monkroma, Markomon and Monarkom. Shorter MonoMark letter subsets: Monaro, Monora, Mokaro, Komaro, Arkom and Kromon. Additional monospace markdown letter subsets: Monara, Monace, Mordane, Codemark, Monarc and Kormo. Suggested Monokram, Monaro and Monara as leading candidates. These are creative suggestions with unverified availability. No app or store rename occurred.

## Rename approved: Monoleaf — 22 November 2026

User: "Marklet is in use, monoleaf works."

Applied Monoleaf to native display/bundle product names, menus, About/Help, export prose, command-line installation, renderer title, listing and public synthetic examples. Kept us.outcrop.MonoMark, existing application-support/defaults paths and generated-section markers. The installer now offers monoleaf, and the bundled legacy monomark launcher alias still works. Internal project/target/source names remain unchanged. No design pattern or storage migration was required. The owner-edited UI-test scheme remains untouched and unstaged.

The new name/product and launcher regressions failed before implementation, then passed. All 144 Core tests, 138 renderer tests, 98 repository Python tests, 50 Bats checks, active/universal Mac builds, iOS device/Simulator builds, native synthetic review and source-style checks pass. Native processed property lists show Monoleaf and Boolean false for nonexempt encryption. Two old-name test expectations were updated. The capture helper now activates its own window after repeated Notes images showed inactive controls. New actual-app screenshots were captured and visually reviewed. Four 2560 × 1600 RGB images and a copy-ready Monoleaf listing ZIP are prepared.

Local support/privacy source now uses Monoleaf and its website build passes. It was not deployed. The installed app and private reading data remain untouched. Existing signed MonoMark build 93 artifacts remain preserved, marked historical and unsuitable for the renamed submission. A new signed Monoleaf candidate and notarization, final screenshot comparison and remaining manual/store/mobile acceptance are still required. No App Store upload or submission occurred. Rename task #73 is a sub-issue of #68.

User: "ok when you are done, the screenshots couldn't be uploaded which is odd."

Asked for the exact App Store Connect error and whether all four images failed. Verified the new raw files independently through sips and file: all are 2560 × 1600, 8-bit RGB PNGs without alpha or interlacing, about 225–313 KiB. Their encoding and dimensions meet Apple's Mac screenshot specification. The cause of the reported upload failure remains unknown. The handoff now specifies extraction and the macOS screenshot area. No image-upload success is claimed.

Committed and pushed the rename as 4cedc42. Closed source rename #73 with evidence and linked screenshot-upload bug #74 under #68. Updated open issue titles to Monoleaf and restored the knobbyadmin GitHub account. The new listing ZIP integrity check passes. Apple upload acceptance remains unverified.

## Screenshot upload field identified — 22 November 2026

User: "the screenshots still don't work. see \"Drag and drop to add assets or choose from your Asset Library. Supported sizes include 5244 × 2950px and 3840 × 1646px. Explore templates\"."

Matched both dimensions to Apple's creative-artwork specification: universal asset and product-page header. Current Apple guidance places these optional assets under Product Page Information > Header and Search Results. Required screenshots use the separate App Previews and Screenshots tab. Updated the handoff and local ZIP with explicit macOS/version/tab steps and the Asset Library + > Previews and Screenshots alternative. No resizing is needed for the Mac screenshots. Issue #74 remains open until successful screenshot processing is observed or confirmed. No Apple account changes or uploads occurred.

## Mac listing complete and next release build — 22 November 2026

User: "great. all of that is done for the macos version. what's next?"

The owner confirms Mac listing and screenshot completion. This resolves upload issue #74 after identifying the creative-artwork field mismatch. Saved individual field values remain owner-reported rather than independently inspected. The next release step is a new signed Monoleaf candidate, followed by an explicitly authorized App Store upload, processing/testing, build selection and later App Review submission. Started a clean detached checkout at a2aeedca4fa4 for local 1.0.0 build 107 archival/export. The existing edited UI-test scheme and installed app remain untouched. No upload or review submission is authorized by this next-step question.

Prepared Monoleaf 1.0.0 build 107 from clean detached a2aeedca4fa4. App Store archive/export and installer signature pass. Extracted installer app, archive and Developer ID app agree on name, version/build, bundle ID, clean source and encryption declaration. Signatures, hardened runtime, secure timestamp, both architectures and matching archive symbols verify. Exact signed review, lifecycle, artifact and presentation suites pass. A signature check under the restricted tool sandbox reported invalid, but the unchanged app verifies outside that sandbox.

The signed screenshot harness still cannot read external fixture paths through its sandbox, including public temporary examples. It loaded the bundled welcome fallback, so no new screenshots were accepted or uploaded. Final signed screenshot comparison remains pending. The owner-completed listing is preserved. Main candidate evidence now describes build 107 and preserves build 93 in a separate historical record. Direct-build notarization is still unsubmitted. No App Store upload/review submission, website deployment, installed-app replacement or private-data inspection occurred.

## Authorized App Store build upload and icon check — 22 November 2026

User: "yes upload the build; but looks like we need an icon for the app.I need to upload that to the site too if I am not mistaken."

The user explicitly authorizes App Store upload of the prepared build 107. Rechecked the installer checksum and clean archive metadata. Started Xcode export with method app-store-connect and destination upload through the signed-in Outcrop account. This authorization does not submit the app for App Review or authorize website deployment.

Verified that the archived app declares AppIcon, includes AppIcon.icns, and has the complete Mac icon asset catalog. Inspected the 1024-pixel M/down-arrow PNG. Apple's current icon guidance says to include the icon in Xcode and upload the build. No separate App Store icon upload is needed. Copied the existing 1024-pixel PNG into the local listing handoff for optional website use, without editing the image or signed app. No website deployment occurred.

Xcode reports successful App Store upload of Monoleaf 1.0.0 build 107 and that the package began processing. Archive receipt identifies app record 6837811940 and distribution b84fc65b-1c8e-467e-b3da-4159c56cea4d. The app icon is bundled. Added a 1024-pixel copy to the handoff for optional website use. Browser access remains unavailable, so final processing completion, remote icon display and build selection are unverified. No App Review submission, website deployment or new notarization occurred.

## Build attached, testing pending, public pages approved — 22 November 2026

User: "yes buld is attahed. whats next?"

Asked whether build 107 had been tested and whether to publish the prepared Monoleaf support/privacy name changes. User answered "Not yet" to the test question and "Publish both pages" to the deployment question. This confirms attachment based on owner report and authorizes that specific deployment, not App Review submission.

Used the Cloudflare and Wrangler skills and the existing deploy script. Website checks pass. Published version 7f018c00-7748-46c1-9bf0-3d617eae648b through Wrangler 4.152.0. Both canonical pages return HTTP 200 through curl and contain Monoleaf without the old name. The default Python HTTP client received 403. No app-review submission occurred.

User: "ok. I think we need to clean up the src folders a bit. There are left over artifacts from whenthe app was called monomark. Can you fix that? Basically do a clean (if the clean.sh script is not set up to clean all build outputs/temporary files, do that) and then rebuild? I want to install the new app to Applications then for testing."

The cleanup/rebuild/install request is a separate follow-on. Asked whether it also includes renaming source/project paths. Pending that optional answer, proceed with generated output cleanup. The audit finds Monoleaf clean.sh only removes build/, and root clean.sh does not reject arguments. Preserve released build evidence outside src cleanup, preserve the owner-edited UI-test scheme and private reading data, add failing safety/cleanup regressions, then clean, rebuild and install a signed Monoleaf app for testing.

Cleanup implementation: six new Bats regressions first failed, then pass. Root clean.sh rejects extra arguments and provides side-effect-free help. The component cleaner validates all output roots before deletion, rejects linked targets/renderer parents or unexpected files, and removes build/, .build/, DerivedData and renderer caches/test outputs. Source, dependencies, SwiftPM configuration, external reading data and the owner-edited shared scheme remain. No pattern or library was required.

Copied 1,570 release-artifact files and 23 listing files to local/release-artifacts/monoleaf. All file hashes match. The preserved build 107 signature and build 93 notarization ticket validate. Artifact references now point to the preserved paths. Ran the actual component clean successfully and confirmed all seven generated/cache roots absent. No MonoMark/Monoleaf app is currently installed at the standard Applications paths, and no matching process was running. A fresh signed rebuild and installation follow this verified source commit.

Clean rebuild completed at daed206bff0e as Monoleaf 1.0.0 build 111. All 144 Core and 138 renderer tests, active/universal Mac and iOS device/Simulator builds pass. Signed archive/App Store export and Developer ID export succeed locally. Exact signed review, lifecycle, artifact and presentation suites pass.

Installed the verified signed copy at /Applications/Monoleaf.app and opened it. There was no prior standard Applications copy to replace. Verified the installed signature, matching executable hash, version/build and process path. Copied the same signed app to src/app/monomark/build/Monoleaf.app. The only source-tree app bundle is that current Monoleaf product. Archived/signed copies and symbols are preserved outside src, and the completed temporary rebuild worktree was removed. No private windows, documents, settings or reading data were inspected. Internal source/project identifiers remain under the stated generated-only cleanup assumption. Build 111 is local only. App Store Connect still has build 107 attached, and manual owner testing remains pending.

Published installation evidence as 0b45add and closed #75. The GitHub account is restored to knobbyadmin. The installed local build is 111, while App Store Connect remains attached to build 107.

## Owner-tested build 111 upload approved — 22 November 2026

User: "things seem to be working well. continue uploading the build. i supposed i have ot unattacha nd reattach the build to the app on the app store connect afrer that?"

The owner reports positive general testing of the installed build 111 and authorizes its upload. This is not an explicit result for every outstanding provider, VoiceOver or hardware check. Verified the preserved clean build 111 archive, source revision and installed executable identity, then started Xcode App Store upload from that exact archive. No rebuild was performed. No App Review submission is authorized by this request.

Checked Apple's current build-selection instructions: only one build can be attached to an app version. After processing, remove build 107 from macOS version 1.0.0, save, add build 111, choose Done and Save. This changes the build association within the existing version, not the app record. Its listing text and screenshots remain version metadata.

Xcode confirms successful upload of build 111 and the start of processing for app 6837811940. Receipt identifier: 38156dbd-eef3-4b33-9a1b-a3a36ac03038. Main candidate evidence now points to 111 and preserves build 107 separately. The owner must replace selected build 107 with 111 after processing. Selection and processing completion remain unverified. No App Review submission or new notarization occurred.

## Owner confirms build 111 selected — 22 November 2026

User: "yep all done"

Recorded this reply as confirmation that build 111 replaced build 107 in the macOS 1.0.0 listing. This is owner-reported evidence, not independent inspection of App Store Connect. Updated release and issue records. Add for Review prepares the review draft and checks required fields. Submit for Review remains a separate step after final acceptance and authorization. Existing unexecuted provider, accessibility and hardware checks remain open. No review submission or public release occurred.

## Owner confirms App Review submission — 22 November 2026

User: "ok done. submitted for review."

Recorded the owner-confirmed submission of Monoleaf macOS 1.0.0 build 111. App Store Connect status was not independently inspected. Apple approval and public release remain unconfirmed. Updated the release evidence and issue tracking. Existing unexecuted acceptance checks remain open. No additional upload, submission or release action was performed by the assistant.

## Monoleaf website update requested — 23 November 2026

User: "great. in the meanwhile, update the website."

Plan: add the Monoleaf catalog card, product guide, icon and public-example screenshots, then validate and publish through the existing Cloudflare deployment script. Show macOS review as pending and mobile availability as planned. This website request does not authorize public app distribution. Preserve the owner-edited Xcode scheme.

Implementation: four new publication regressions failed before the page existed and pass after implementation. Added catalog/guide, icon, four unchanged public example screenshots, source/support/privacy links and crawler discovery. Fixed the old support anchor while preserving existing links. All 36 website tests, seven generated HTML pages and lint pass. Isolated Chrome desktop/mobile light/dark checks loaded the external theme and images with no horizontal overflow. The rendered captures were visually inspected. Task #76 is linked to release feature #65. Publication follows the verified source commit.

Published source 3b223d0 through the existing Cloudflare deployment wrapper. Deployment succeeded with version 5713db86-4332-4d28-bd14-0cfe1e5f7e37. Thirteen live HTTPS/content checks pass on the home/product/support/privacy/discovery pages, five PNGs, and both canonical and www product/home addresses. All five PNGs match the source bytes. The guide is live at https://outcrop.us/apps/monoleaf/. App Store review remains pending. No public app release or download was added. Repository checks pass all 98 Python tests and 56 Bats checks. The isolated browser and preview server were stopped.

## Mobile next steps and Linux portability question — 23 November 2026

User: "ok. in the meantime, should we work on the ipad nad ios versions? one quick question - is the version we built fo macOS retargetable for Linux? In other words, can we crosscompile to Linux without changing language etc?"

Inspected the existing mobile entry point, shared reader, core package and Xcode configuration. One iOS target supports both iPhone and iPad and shares the document renderer and reader components. It still uses us.outcrop.MonoMarkMobile, has signing disabled, and needs the bundle alignment/signing/device acceptance already tracked by #72. Recommend completing iPad and iPhone next, beginning with mobile identity/signing and touch/adaptive-layout acceptance. This recommendation does not assert release readiness or completion of physical-device checks.

Swift's official Static Linux SDK supports cross-compilation from macOS using a matching Swift.org toolchain. That does not make this application directly retargetable. The current UI depends on AppKit, SwiftUI and WKWebView. Even Core contains Combine, Darwin file-system watching and Apple file coordination. The JavaScript/HTML/CSS renderer and platform-independent Swift logic are reuse candidates, but the webview bridge, UI and platform services need Linux implementations. Keeping Swift is possible. Compiling the existing app unchanged for Linux is not. No Linux build or port was attempted, and no platform implementation changed.

Sources: https://www.swift.org/documentation/articles/static-linux-getting-started.html and https://developer.apple.com/documentation/swiftui.md. The scope of this turn is source audit and advice.

## Finish mobile versions — 23 November 2026

User: "ok forget Linux. Let us finish iPhone & iOS."

Continue the existing iPhone/iPad target. Linux is excluded. Audited source and passed existing iOS/Simulator builds before changes. Found missing mobile icon/signing identity, crowded toolbar and per-tab renderer/callback gaps. The Mac submission and owner-edited UI-test scheme remain separate. See monoleaf.mobile.plan.md. Paired devices exist, but pairing is not acceptance evidence.

Mobile release resources: five new regressions failed first. All 18 release checks now pass. Both mobile configurations use the existing store bundle ID and Outcrop team. Added an opaque 1024-pixel iOS icon through imagegen, based on the Mac M/down-arrow art. The Mac icon is unchanged. The initial icon test demanded both byte equality with RGBA artwork and no alpha, so that contradictory assertion was corrected. Added a local-only mobile archive/export command with invalid-argument and dry-run checks. iOS and Simulator builds, 103 Python tests, 56 Bats checks and source-style checks pass. Signing/archive execution and physical acceptance remain. iOS 27 runtime files are missing, so native tests will use installed iOS 26.5.

Mobile navigation: native regressions reproduced the empty phone screen and inaccessible document menu. Compact widths now show the document with navigation in a native sheet. Phone search uses a compact layout and the inspector has an explicit Done action. A three-document test then reproduced the old renderer remaining bound to the first session. Added a mobile coordinator, stable identity selection and a distinct SwiftUI identity per visible session. Every tab receives navigation callbacks. Six new core tests and all three native iPhone UI tests pass. Existing 144 Swift Testing cases, 138 renderer tests, 104 Python tests, 56 Bats checks, all Apple builds and source style pass. The initial synthetic fixture attempt did not compile DEBUG, so the harness was corrected and its release exclusion is tested. Notes/export lifecycle and iPad/device acceptance follow. The iPhone reports Developer Mode disabled and the iPad reports enabled. Asked the owner to enable the iPhone mode while independent work continues.

User clarification: "I have a different device. It's the Shreya iPhone 12 Mini for physical iPhone testing."

Use the named iPhone 12 mini instead of the paired iPhone 17 Pro. The selected mini is not yet visible through CoreDevice. Asked the owner to connect, unlock and trust it while independent Simulator and iPad work continues. No app was installed on the iPhone 17 Pro.

Mobile interaction verification: repaired the iPad inspector, phone landscape menus/Notes/sheet heights, 44-point touch controls and equation focus. Added a local Documents destination for offline native export. Fifteen native cases have passing results on each phone/tablet Simulator. The full matrix initially passed 26 of 28 executions. Destination-header and keyboard-dismissal timing corrections pass all six system-flow reruns. A dedicated keyboard dismissal test passed without an app change, so no keyboard behavior defect is claimed. Exported bytes contain expected notes and all 37 synthetic originals remain unchanged.

All 150 Swift, 139 renderer, 105 Python and 56 Bats tests pass. Mac ARM/universal and mobile device/Simulator builds and source style pass. Mobile listing and actual light/dark screenshot drafts are prepared. Physical checks remain unexecuted: the selected iPhone is not connected, and the iPad is now disconnected after its earlier locked-device timeout. Continue with a clean local signed candidate. No mobile upload or submission occurred.

Final navigation audit found that new-tab callbacks dropped cross-document heading fragments. Native and renderer regressions reproduced the problem. Fragments now reach both platform tab callbacks. The renderer requests the destination directly, keeps a visible reading offset across replacement/resize, and retains the pending destination through WebKit's delayed native scroll update. Three renderer regressions failed first and all 30 host tests pass. Temporary synthetic diagnostic hooks were removed.

The complete native matrix passed 31 of 32 executions. The last failure was XCTest activation-point lookup for a noninteractive paragraph. The corrected full-frame visibility assertion passes on both devices. Sixteen native cases now have passing results per device. The bundled runtime dependency audit reports zero advisories. Repository-wide alerts concern other components. Complete build and clean local signing follow. No mobile upload or submission is authorized by these checks.

Committed and pushed mobile interaction fixes as 1709af9 and fragment/viewport fixes as e3b42db. Closed bugs #77–#81 with execution evidence. Created a clean detached checkout to preserve the owner's Mac UI-test scheme. Monoleaf 1.0.0 build 123 archived successfully. Signature, symbols, device families, minimum OS, icon, privacy/license and bundled short source revision verify. The initial revision assertion expected a full SHA while the existing renderer records 12 characters. The corrected exact 12-character comparison passes.

App Store export failed because Xcode reports "No Accounts" and no matching iOS App Store provisioning profile. No API credentials are configured in the process or standard local key locations. Asked the owner to sign in through Xcode and confirm Outcrop. The preserved development-signed archive is ready for an export retry. Physical testing still needs the selected iPhone and iPad connected and unlocked. No IPA export, mobile upload or submission occurred.

## Mobile export and connected physical devices — 4 December 2026

User: "ok signed in and the iphone is connected."

Retried local App Store export from the preserved build 123 archive without rebuilding. Export succeeded. IPA ZIP integrity, strict payload signature, App Store profile, team/bundle/version/build, source revision, symbols UUID, icon, privacy declaration and project license verify. Exported a separately signed device-testing copy from the same archive. Its profile includes the selected phone and iPad. No mobile upload or submission occurred.

The first device inventory did not yet show the selected phone. The next Xcode inventory found it, and Developer Mode is enabled. Retracted the reconnect question after discovery. User confirmed: "Connected, unlocked, and trusted."

The first physical UI attempts could not authorize UI snapshots. User confirmed: "UI Automation is enabled." A focused retry then passed the initial reader check on the physical phone. User confirmed that the iPad would be connected and unlocked. Xcode briefly waited for its lock screen. User confirmed: "The iPad is unlocked now." The initial reader check passed on the iPad too. The 15 safe native scenarios now run on both devices. The native system file-destination scenario is excluded to avoid browsing personal files.

User: "that's fine, don't do security related stuff but isn't this a routine fix for dompurify?"

Confirmed that this is a routine dependency update. Limit the change to DOMPurify 3.5.1, its lockfile and normal regression/build checks. The nested-form upstream regression failed with 3.4.17 and passes with 3.5.1. No sanitizer policy or app interface changed. Continue physical device testing separately.


User: "All three checks worked" on iPad Release 125 for comments, notes, reopening and export through the real Files picker.

User: "Althought I found two bugs on teh ipad (maybe same in mac and iphone too): The Open File button doesn't seem to work and when scrolling, the rendered file jumps around a lot and the screen flickers quite a bit. It feels "jaggy"; this is particularly bad at the bottom fo the file."

Treat both defects as mobile release blockers. Reproduce file presentation in an isolated Simulator and inspect shared renderer range replacement/scroll restoration. The Release 125 phone update preserved both public review documents byte-for-byte, but launch waited for a locked phone. No mobile upload or submission occurred.


Fixed both reported defects in source. A failing iPad native test reproduced Open File suppression by the second importer. One presenter now handles file/folder modes. Scrolling retains overlapping rendered blocks and avoids replaying old scroll offsets during gestures. Actual WebKit reproduced the old bottom loop, while corrected pageless/paged scrolling reaches a stable bottom. A phone regression found late native tab presentation resetting heading navigation. Explicit destinations now survive that transition, and reader gestures cancel restoration immediately.

All 147 renderer tests, 150 Swift tests, 105 Python tests, 56 Bats checks, source style and four unsigned platform builds pass. Six selected native scenarios have passing results per phone/tablet Simulator through baseline and targeted reruns. The final heading/picker/artifact rerun passes three cases on each device. Physical query corrections also pass their affected scenarios. Prepare a new clean signed mobile candidate. No mobile upload or submission occurred.


Committed and pushed fixes as d5b0cb8. Clean Monoleaf 1.0.0 build 126 archived and exported locally for the Store and connected devices. Exact source revision, symbols, signatures, profiles, version and resources verify. Installed build 126 on the physical iPad and iPhone 12 mini through normal app updates. CoreDevice confirms version 126 on both. The owner can now reopen Monoleaf and retest Open File and bottom scrolling. Bugs #84/#85 remain open until owner confirmation. Updated #72 and closed verified test-query task #83. No mobile upload or submission occurred.


## Mobile references and paper layout — 5 December 2026

User: "yep. both issues are fixed on teh ipad and iphone. i did find other interesting issues though: I think when the setting to resolve referenes to files or sections is turned on, it's not working corrctly. I think this is working correctly on mac so may be a iphone/ipad thing. then, I noticed that in paged mode, on a smaller form factor device, what happens is that the page ends up being set up to fit full width on the device screen. This means that while it looks like a "paged" view, it's not really the actual page size. For example, when I saw a "page" on the iphone fitting just the title and a few lines. I think this is worth thinking about. if we imply paged, then the page size should be actually right. That is actually thinking about what the DPI of the device is, what the page size is and then translating and rendering the page correrctly."

User selected: "Fit the complete page to screen width; scale text and content together".

User: "it was in your example files itself. the welcome page links to guide.md which deosn't resolve. same for the $2 table."
User: "I think I opened a single file; didn't try in folder mode."

Close #84/#85 after the owner confirmed build126 on both physical platforms. Reproduce references using the supplied public examples and a single-file session. Preserve fixed paper geometry, then scale the complete page for narrow screens. Reader scrolling and heading-link regressions must remain passing.


User: "continue".

Reproduced the single-file guide failure with isolated app-owned examples. The native test also found that touch pointer/focus events open hover previews instead of navigating. App-owned mobile Documents now use their containing folder for sibling access and Files. External single-file grants remain limited, with clear Open Folder guidance. Touch links navigate directly. Mouse hover and keyboard focus retain previews.

Reproduced narrow paper layout in unit tests and real WebKit. Paper dimensions now stay canonical, while a compositor transform scales all content together. CSS zoom proved unsuitable because WebKit clamped small text. A lightweight stage reserves the displayed bounds and print media removes viewing transforms. Real WebKit shows the same eight paragraphs on the first Letter page at phone and desktop widths. Native phone/tablet screenshots agree.

All twelve selected native executions pass, including authored and implicit links, section jumps from the document bottom, paper fit/rotation, heading tabs and stable scrolling. A further fail-first Files-list check found empty app-owned navigation. Loading that known local folder repairs it. The six final sibling/list executions pass across both Simulators. The full serialized checks and a new signed candidate follow. No mobile upload or submission occurred.


Final source checks pass all 150 renderer tests, 154 Swift tests, 105 Python tests, 56 Bats checks, source style and four unsigned platform builds. The final sibling/list rerun passes three cases on each Simulator. Seven distinct selected native scenarios now have passing results per platform. Prepare a clean signed local candidate for owner testing.


User: "done?"

The fixes and tests are complete. Clean signed Monoleaf 1.0.0 build 129 comes from c1d79b9. Both local exports verify exact revision, signatures, provisioning, symbols and resources. The iPad update completes and CoreDevice confirms build 129. The iPhone remains locked. Xcode cannot mount its developer image. Asked the owner to unlock the named iPhone 12 mini, or defer its update. No mobile upload or submission occurred.


User: "its unlocked"

Installed the verified build 129 device-testing copy on the selected iPhone 12 mini through a normal app update. CoreDevice confirms version 1.0.0 build 129. Both physical devices now have the same candidate. Ask the owner to reopen Monoleaf and retest references and Paged mode. Issues #86/#87 remain open. No upload or submission occurred.


User: "yep those work. quick question - if the intent is to be fast, minimal and featureful, why do you hide many useful and quick actions such as back, forward, sidebar opening as menu items in the ipad/iphone? Why not put them directly in the toolbar (I can understand having the menu in macOS) and not putting aboslutely everything so its crammed. But useful navigational buttons., quick acces to sidebars, switching between paged/pageless and zoom levels seem like "quick access toolbar" items. iphone, yes, space is less and it makes sense to perhaps hide every non-essential item but iPad has more space right?"

The shared mobile toolbar inherited a phone-oriented compromise. Adapt frequent actions to the available width. Give iPad direct reading/navigation controls and keep essential phone navigation visible. Preserve native components and less-used actions in Document Actions.


Implemented adaptive native reading controls. iPad exposes history, sidebars, layout and zoom at the top. The phone keeps navigation and reading controls in a compact bottom toolbar. Absolute zoom presets preserve existing per-file state. All 151 renderer, 154 Swift, repository/style and four platform builds pass. The final native matrix passes five applicable cases per small phone/tablet Simulator, with one platform-specific skip each. Settings/export compatibility also passes in targeted runs. Actual screenshots confirm portrait and landscape fit. A clean signed local candidate follows. Issue #88 remains open for owner confirmation. No mobile upload or submission occurred.


Clean source f234eb5 produces signed Monoleaf 1.0.0 build 133. Both local exports verify signatures, provisioning, revision, symbols and resources. Normal updates install 133 on both selected physical test devices. CoreDevice confirms both versions. Issue #88 remains open for owner toolbar feedback. No mobile upload or submission occurred.


User: "yep, looks good."

Record owner confirmation of the build133 adaptive toolbar and close #88. Keep the remaining mobile release checks open. No app source changes, upload or submission occurred.


User authorized completing mobile release checks, upload and submission, then confirmed the refreshed Outcrop Xcode account and continued.

Uploaded the verified existing build133 through Xcode Organizer after CLI account-access failures.
Apple processed the build and five current screenshots. Updated the mobile listing, reviewer notes, Free price and manual release.
On 5 December 2026, App Store Connect confirms iOS1.0.0 (133) as Waiting for Review.
The Mac111 submission remains unchanged. No public release occurred.

Native Release Files selection and notes recovery pass using public examples and synthetic notes.
Synthesized-key and anonymous WebKit audit findings remain open in #89/#90. No production experiment was retained.
The owner restored normal iPhone controls through the side-button accessibility shortcut. Leave VoiceOver disabled.
Physical keyboard, VoiceOver listening, iOS18 runtime and third-party provider acceptance remain unverified.


User: "great. we will wait on that then. Update the website and push for the mobile apps as well."

Update the existing Monoleaf website for Mac, iPhone and iPad. Keep App Store review pending and omit download links.
Four new checks fail against the old content. The updated site passes all38 website tests, validates seven HTML pages and passes lint.
Add four unchanged public Release133 mobile screenshots and platform-specific Files, navigation and export guidance.
Track publication in #91. Commit and push the source before the authorized deployment, then verify live pages and image hashes.
The owner-edited Mac test scheme remains unchanged.


Published mobile website source f70adb7 through the explicit deployment command.
Cloudflare version41ab27a9-66b3-4c7f-aa0f-40e503cc2fa1 serves outcrop.us and www.outcrop.us.
Twelve live HTTPS checks verify current pages and unchanged public mobile image hashes.
The site labels App Store review as pending and has no Monoleaf download action.
Browser visual verification was unavailable because native Chrome returned cgWindowNotFound. Existing gallery CSS is unchanged.
Close #91 with the deployment receipt. Commit and push the verified publication evidence.


User: "right. Update it. The app has been published. Find it on the app store and then link to it."

Found Monoleaf on Apple's public App Store. Verified the US listing returns200, names Outcrop Inc and lists iPhone, iPad and Mac.
Use https://apps.apple.com/us/app/monoleaf/id6837811940. Add the download action and replace review-pending notices.
Two fail-first publication tests fail against the old site and pass after the content update.
Track source validation and authorized website publication in #92. Preserve prior submission receipts and the owner-edited Mac scheme.


Pushed website source20fed1f and published Cloudflare versionab893d26-ba6a-4e94-bcd0-6499183cd5cc.
Six live HTTPS checks verify the current source, download actions on both domains and public US Apple listing.
The catalog and Monoleaf guide now show Available on the App Store and link to app6837811940.
Close #92. Update #72 for public availability while preserving unexecuted acceptance checks.


User: "ok. include individual links ot the iPhone, iOS and macOS apps please. You only link the mac App."

Treat the request as separate iPhone, iPad and Mac actions. Apple's shared listing accepts platform selectors.
Verified public responses select the iPhone, iPad and Mac views. The iphone selector redirects to the default canonical phone view.
Nine fail-first configuration/publication checks reproduce missing actions and unvalidated platform metadata.
Add a bounded appStorePlatforms list, a pure URL helper and shared escaped rendering for catalog and product pages.
Preserve the single-link fallback for applications without platform selection. Track #93 and publish after validation.


Published separate iPhone, iPad and Mac App Store actions from sourcef2c95d3 on both domains.
Cloudflare version2170e622-0ec7-4126-9079-99145086fd89 and seven live HTTPS checks verify the current source and matching Apple platform views.
All52 website tests and standard checks pass. The link helper has100% line, branch and function coverage.
Close #93 and push the deployment evidence. Preserve the owner-edited Mac scheme.


User: "ok. now a few bugs I found: 1) How can we set up monoleaf such that on ipads and ios or even on macOS, markdown files such as on github cna be opened in forepass instead? 2) can we add an option like the install command line option to make monoleaf open markdown files by default whether on command line or in finder? 3) can we add an option to install monoleaf as a right click "open with" handler for files and folers? 4) when reducing the size of hte window on macos, I foudn that the left sidebar tab switcher gets cut off. see ~/Pictures/monoleaf-leftside-sizing.png. 5) the hover over link to preview a linked file works well but I see that it doesn't cancel the hover if I move far away. I have to click elsewhere or hit the esc key. 6) given monoleaf is about monospaced reading, it would be good to "prefer" and "list" monospace fonts from serif or other fonts separately. 7) annotation editing has a problem: it doesn't support the enter key to start a new line or paragraph. in most editors, ctrl+enter or cmd+enter works well. 8) clicking on an annotation should scroll that annotation into view perferably in the middle of the viewport 9) number of annotations would be nice; separator lines between different annotations would be nice 10) some way to support fast annotation would be nice. example double a word, select and triple click a selection or something."

Clarification question: "For GitHub Markdown, should Monoleaf open a shared web link, download and open a raw Markdown URL, or support both? I assume ‘forepass’ means Monoleaf."
User answer: "Both share-sheet opening and URL import"
User: "are you working?"

Implement issues #94–#103 in the existing Apple targets and bundled renderer. Explain that the supported share-sheet path uses a native foreground Shortcuts action that the user enables. Keep native selection gestures and add explicit fast actions.
Native acceptance exposes character loss in SwiftUI comment editing. Replace that field with native text storage and avoid rebuilding document highlights after every comment edit. Close the left mobile sidebar when quick comments open the inspector.
All163 renderer and158 Core tests pass, as do all four platform builds and repository/style checks. Native URL-validation and exact multiline quick-comment cases pass on phone and tablet Simulators. Keep physical keyboard, Mac UI, live URL import, installed defaults/Finder and Shortcuts acceptance open. Record concrete automation limits in specs/monoleaf.postrelease-feedback.json. Preserve the owner's Mac scheme. No public release action is authorized or performed for these changes.


User: "quick question - why don't we load remote images or markdown files?"

Current development code supports explicit remote Markdown URL import. Embedded remote images and linked remote documents are not fetched through the reader. The first implementation preserved the offline renderer and downloaded one bounded local file. This was an implementation scope choice. Recommend lazy cached remote images and click-to-open remote Markdown, resolving relative URLs against the original source address. This recommendation is not implemented by this clarification.


User: "makes sense. also a separate setting that controls remote loading."

Implement app-wide Load remote content and independent Offline mode in Settings > Remote content. Remote loading defaults on. Disabled remote loading blocks URL imports, linked remote Markdown and remote image requests. Offline mode uses cached content only. Existing local copies stay readable. Persist both controls separately from document appearance and synchronize windows/tabs. Add lazy cached raster images and preserve original content URLs for relative image/document resolution. Clicked remote Markdown opens a new tab and retains its fragment.

Source 3fbd6b9 passes 166 renderer tests, 166 Core tests and all four platform builds. Both native scenarios pass on iPhone 12 mini and iPad Air 3 Simulators. Source style and repository checks pass. Track #104–#106 under #94. Record the remote SVG limit, unexecuted live/Shortcuts acceptance and existing Mac host gate in specs/monoleaf.remote-content.json. Preserve the owner's separate scheme edit. No release upload or website deployment occurred.


User: "continue"

Finish remote-content issue updates and add an opt-in live GitHub acceptance case. Xcode's documented TEST_RUNNER_ environment prefix enables the network case explicitly. The iPhone 12 mini Simulator downloads github/markup's public README through Open Markdown URL, renders GitHub Markup, and keeps the original document in a separate tab. The case passes with zero skips. Normal regression runs skip this network case unless explicitly enabled. Source a6104d6 adds only a mobile UI-test member and run instructions. Source style passes. Record this result in monoleaf.remote-content.json. Shortcuts/external handoff and native Mac interaction remain separate acceptance checks. No archive, upload, submission or deployment occurred.


User: "ok. what's left? i see there are still some issues filed in the repo - are we done? should they be closed?"

Audit the 24 open issues against live GitHub state, implementation/test records and Apple's public listing. Close stale first-release tasks #68 and #72. Transfer their unexecuted coverage to #24/#28/#89/#90. Refresh outdated titles/bodies, reuse existing verification labels and retain historical issue text. Mobile UI execution works. Mac UI-runner initialization remains blocked. Build111 has a verified Developer ID export but lacks matching notarization. Historical build93's ticket does not cover the current candidate.

Create #107 for preparing and shipping the implemented post-release enhancements. After cleanup, 23 issues remain open: six parent trackers and 17 concrete items. These comprise seven implemented changes awaiting acceptance, four lifecycle/provider/environment/hardware follow-ups, one reference measurement task, two investigations, two release tasks and one deferred numbering proposal. New feature source is complete but not publicly released. Record each next action in specs/monoleaf.issue-audit.md/json. Preserve the owner's scheme and historical artifact receipts. No production code, upload or deployment changes.


User: "go ahead."

Continue Mac/share acceptance and local signed update preparation after the issue audit. Select 1.1.0 for the feature update. Real Mac UI scripting now verifies narrow sidebar selection, grouped font selection, native multiline comment input, both modified Return commands and the quick Comment shortcut. External public GitHub URL handoff creates another native tab. Shortcuts, installed defaults and Finder Services remain separate checks. All application, repository and style checks pass. Update release contracts before metadata and observe three failing version cases, then 20 passing release cases. Preserve the owner scheme edit. Prepare archives from a clean worktree. No upload, notarization, submission or deployment is authorized in this step.


Prepare signed1.1.0 build151 candidates from clean source2cb9dfc286b6 in an isolated worktree. Both App Store archives/exports and the Developer ID export succeed. Verify exact exported payloads, identifiers, source, versions, icons, privacy/encryption declarations, architectures, distribution profile and matching symbols. Exact signed Mac review/lifecycle/artifact/presentation suites pass. Both quick commands create native annotation editors. Exact native paragraph and modified Return checks pass. The Mac XCTest retry stalls in Development codesigning, so cancel only the task-owned operations. Close verified #97/#100/#103 and retain remaining acceptance. No upload, notarization, submission, installation replacement or deployment.


User: "go ahead and finish the remaining work please."

Continue native acceptance. Preserve installed111, replace its whole bundle with signed151 and verify the signature. Enable the new Services entry under the Internet category and verify real Finder file/folder handoff. Ask before leaving Markdown defaults changed because one prior handler lacks a viewer override. The owner approves leaving Monoleaf as the default. Native consent, three-extension shell open and unchanged broad text/folder handlers pass. Native phone/tablet font menus pass. The QA Shortcut action runs a public URL and opens rendered GitHub Markdown, while Safari’s system share extension remains inaccessible. Cross-process external folder/document reading passes. Fix the store-capture harness with bundled public fixtures and optional PNG data through stdout. Observe failing package/native contracts before implementation, then passing captures. Preserve owner scheme and private document contents. Prepare a clean replacement signed candidate next.


Finish the read-only bookmark export checks after a normal process restart. Native cancellation preserves all synthetic hashes. Granting the same-file save access and confirming Replace exports exactly one generated QA note section. The synthetic note itself also survives normal quit/reopen. Automatic approval review blocks selecting Proton Drive because it could expose private cloud content. Request specific approval and cancel the panel while waiting. A separate manual share-picker confirmation is pending. Close #95/#96/#99 with committed native evidence.

Extra Release phone/tablet checks expose a repeated-Backspace setup failure before quit on the tablet. Wait-for-enabled alone does not clear it. Replace the test setup with native Select All/Cut and retain exact assertions before quit and after reopen. Final two-case Release counterparts pass on both phone and tablet. Production persistence code stays unchanged. Signed154 archives and all four exact Mac suites pass, and four real signed screenshots pass PNG checks and visual inspection.


User approval: "Approve the synthetic Proton Drive test"
User: "Yes, that worked."
Clarification: "Only the file-copy export worked"
User: "continue"

Complete the approved native Proton Drive export and downloaded-file reopen through one new QA folder and file.
Normal quit/reopen and the build 154 update retain access without a new grant. Existing cloud documents stay unopened.
Preserve build 151 and install the verified whole build 154 bundle in Applications. Synthetic notes and settings remain.
A selected word, highlight and exact multiline comment also survive normal process restart without changing the source hash.
Close completed annotation parent #5. Keep Safari share-picker selection, offline/evicted provider cases and mobile provider coverage open.
Fresh investigation probes retain two expected failures. Neither establishes keyboard or accessibility acceptance.
Inspect the final Release Simulator reader and Notes screenshots on phone and tablet. Preserve the owner's separate scheme change.
Record the exact candidate and current release handoff. No new notarization, App Store upload, review submission or website deployment occurs.


Finish the release handoff after live GitHub confirms #5 closed and 16 Monoleaf issues open.
Prepare and verify the exact build 154 notarization ZIP and its extracted signature.
The isolated website notice draft, commit 878f1b6, passes 52 website tests, seven generated-page checks, lint and local visual review.
Request the concrete Apple upload/notarization and website publication decisions. Neither action has started.
A later app-state refresh finds that the owner resumed normal reading. Preserve that session and leave distant-position acceptance unexecuted.
No private source is opened or changed by the task, and no owner-selected document content enters the evidence records.


User: "What do you need from me now? What do I need to do? But before we do that, a few more issues: 1) I see that the local folder for the app is still called MonoMark. Make sure that everything refers to monoleaf strictly. Then, I see that this app alone is nested under src/app/ whereas the other apps we were trying to build are under src/<name> directly. Monoleaf should be set up the same way too. 3) I see that the help also refers to monomark for the reading data folder: \"/Users/vijaikalyan/Library/Application Support/MonoMark\". This should refer to Monoleaf instead. 4) The settings page is just realllllllly long. I think it is best to have a split pane experience where teh category is on the left sidebar and the setting is in the center pane similar to Apple macOS settings. WDYT?"

Implement the requested canonical source/data naming and native category settings before any new release action.
Keep the published bundle identifier for update compatibility. Preserve the owner's separate scheme change.
File #108/#109/#110 and rename the GitHub label to monoleaf.
The first phase adds a resumable app-data migration with bounded SQLite path relocation.
Twelve synthetic cases, all 178 Core and 166 renderer tests, four platform builds, repository and style checks pass.
No live personal data is moved. Source layout and category navigation remain in progress. Build 154 is superseded.

Canonical source phase: moved the app to src/monoleaf and renamed its targets, module, renderer and commands. Preserved published store identity, legacy exports and owner scheme edits. Verified 181 Core and 169 renderer tests, four builds, repository, website and source style checks. Settings navigation remains in progress.

Settings completion: nine native categories replace the long form. Mac/iPad use split panes. Compact mobile uses a category stack. Automatic saves and a horizontal Reset/Done footer remain. Verified 11 distinct phone cases, two tablet cases, a separate synthetic Mac visual check, all four builds, 181 Core tests and 169 renderer tests. Help shows Application Support/Monoleaf. The owner app remains installed unchanged. A fresh signed candidate follows.

Prepared clean-source signed Mac test build 1.1.0 (159), source fcf15a7, without replacing the installed app. Outcrop Developer ID, both architectures, dSYM matching and four synthetic signed-app suites pass. All three requested implementation issues are closed. Next owner action: quit installed Monoleaf, install the new test app and verify existing reading data plus category Settings. Notarization, uploads, submission and mobile archive refresh remain separate release work.

User: "ok - that works. why can't you split the information tab in settings into Help & About separately instead of having buttons and include the information directly? Seems like an odd choice?"
User: "continue"
Result: Removed the intermediate Information category and nested sheet buttons. Help and About now show shared native sections directly in Settings. Standalone Mac windows reuse those sections. Two phone and two tablet native tests pass. Separate synthetic Mac inspection checks inline content, Help scrolling and both menu windows. Core, renderer, four platform builds, repository and style checks pass. Owner app and scheme edits remain untouched. A fresh signed Mac test build follows.

Inline Help/About handoff: clean source 914b3c9 produces Outcrop-signed universal Mac build 161. Four synthetic signed suites, signatures, dSYMs and ZIP extraction pass. Issue #111 is closed. A new local test ZIP is ready. The installed app remains untouched. No notarization, upload, submission or website deployment occurred.

User: "ok. what about the remaiing issues in the repo?"
User: "Let's close issues that are done even if not published to the app store yet."
Result: Audited all 16 live open repository issues. All concern Monoleaf. Closed completed feature trackers #2, #3 and #6 with implementation/test evidence, while retaining independent open quality checks. Refreshed epic, acceptance and release descriptions. Thirteen remain: two umbrella trackers, two release issues, six acceptance follow-ups, two investigations and optional deferred numbering. No unexecuted check is recorded as passed. Added the implementation-versus-publication closure rule to local instructions.

User: Found bugs/features: table header/footer/edge-column colors and borders, character spacing, structured/resizable annotation cards, annotation/notes typography, bulk expansion and deletion, configurable provenance, and routing Mac Help to Settings. Also requested workspace reading-data badges, a start page, and a complete reading-data library.
User selected a start page and clarified: "But remember and open all previous tabs with the start page the starting point."
Result: Filed #112–#125. First phase implements verified table/spacing controls and Help routing. Expand/collapse-all and timestamps already exist and will become more discoverable/configurable. Comments currently store plain text. Notes support Markdown/plain-text storage. Attribution defaults to entered labels with capture off; optional preference remains pending. Annotation and library phases continue.

## 10 December 2026: Startup tab clarification and annotation refinements

The user requested that Monoleaf remember every previous document tab and select Start on launch.
Implementation will retain suspended document tabs behind Start, including saved reading positions and grants.
The annotation phase adds structured cards, bounded resizing, inspector typography, visible bulk controls,
confirmed clearing with Undo and optional entered identity labels. Comments remain plain text. Notes support
Markdown/plain-text storage. Identity capture defaults off. Export metadata requires explicit selection.

## 10 December 2026: Complete reading library and restored Start

The user asked to continue. All eleven refinements are implemented and verified. Normal launch selects Start
and retains previous document tabs. Paged saved-reading files, known workspace summaries and live file badges
are available. Native tests caught and resolved a main-run-loop notification error and an iPad modal-inspector
keyboard dismissal. An inline iPad right pane preserves editing focus. Explicit tab state now overrides stale
history. Final verification includes 203 Core and 172 renderer tests, four native builds, four phone cases,
four tablet cases and real Mac tab/renderer lifecycle checks. Local signed test packaging follows. No upload,
submission, installed-app replacement or personal reading-data migration is part of this work.

## 10 December 2026: Header and attribution bugs, mobile update and security follow-up

The user reported: "in tables, there is an option to style last row, but not first / header row" and
"Author & device labels are not editable in annotations. Everything else looks good!"
The user then asked what repository issues remain, asked about updating the iPhone/iPad apps, and requested
that GitHub code-scanning, security and dependency vulnerabilities be addressed next.

The two Settings fixes add an independent header-row switch and enable attribution fields before recording
opt-in. Regression tests also caught draft-space removal. Spaces now survive typing and relaunch. Capture
stays opt-in. Core 206 and renderer 173 tests, four builds, phone/tablet controls and repository/source checks pass.
Source changes are shared across Mac, iPhone and iPad. Updated mobile release preparation follows this commit.
A live metadata-only audit found 37 dependency alerts, eight code-scanning alerts and no open secret-scanning
alerts. No secret values were retrieved. The 13 remaining Monoleaf issues after these bug closures concern
release/acceptance gates, investigations and optional numbering. Security findings will be checked against the
current branch and addressed in separate commits. Upload, submission and publication remain separate operations.

The updated 1.1.0 build 168 packages now include both Settings fixes on Mac, iPhone and iPad. The Mac App Store,
Developer ID and universal iOS App Store exports verify from clean source 08cdc0b. One iOS binary serves both
mobile device families. Four exact signed Mac suites pass. Physical mobile acceptance and store assets remain
separate gates. No upload or submission occurred. GitHub bugs #126 and #127 are closed with evidence.

## 10 December 2026: Security dependency fixes

The live GitHub dependency baseline maps 37 alerts to website tooling and optional benchmark packages. The
website now pins ESLint 10.16.0 and locks compatible updated tooling, including Wrangler 4.172.1. npm audit
reports zero known findings after a clean install, lint and website tests. Monoleaf's current renderer also audits
cleanly. Benchmark pins update filelock to 4.4.2 and transformers to non-withdrawn 5.10.1 with verified wheel
hashes. All 34 pins have no current PyPI advisories, the isolated hash-enforced install, dependency/import checks
and 20 synthetic benchmark tests pass. No models were downloaded. Prior reference-machine performance
results do not establish adoption of the changed environment. Code-scanning work and default-branch rescanning remain.

Workflow token remediation now declares contents: read defaults for build, App Store and signed release workflows.
Only the existing GitHub release publication job requests contents: write. Two policy tests reproduce the missing
permissions before the fix and pass afterward. Repository checks pass. Release triggers and upload gates stay intact.

Website URL/CSP validation now compares complete discovery URLs and effective root policy source tokens.
Failing generated-artifact tests reproduced acceptance of lookalike analytics hosts and canonical URLs nested
inside attacker destinations. Tests now reject those inputs, wrong directives, comment-only entries and permissive
second duplicate directives. Ten pure/artifact cases, website lint and the full local website checks pass. No site deployment occurred.

The diagram sanitizer now uses DOMPurify element hooks to collect actual styles while removing forbidden markup.
Regex stripping/extraction of style tags is removed. A new failing test proved that literal style markup in CDATA
was erased and could become stylesheet input. The fix preserves literal labels. Additional tests retain local SVG
paint references while rejecting active and remote content. All 175 renderer and 206 Core tests, four native builds,
114 repository tests and source checks pass. A fresh signed candidate is required because bundled renderer code changed.

GitHub PR #135 exposed a shell formatter-version difference in CropPrint's existing device-family assertion.
The assertion now names the two family values before one short condition. Validation behavior is unchanged.
Source checks and repository tests pass locally. This isolated tooling repair does not change Monoleaf build 173.

## 10 December 2026: Final security candidate and remaining gates

Signed Monoleaf 1.1.0 build 173 includes the sanitizer correction on Mac, iPhone and iPad. All four exact signed
Mac suites pass. The presentation capture service failed initially, then passed after the owner confirmed an
awake, unlocked desktop. Original and extracted signatures, archive CRCs, installer signing, matching symbols,
version/device-family metadata and bundled renderer source all verify. The clean-source receipt records hashes
in specs/monoleaf.security-candidate173.json. Owner applications remain untouched. No upload or submission occurred.

Security source tasks #129–133 are closed with implementation and test evidence. Draft PR #135 contains the fixes.
The default-branch rescan remains #134 under epic #128. The 13 existing Monoleaf issues remain release/quality gates,
two native investigations and optional numbering. Physical mobile acceptance and refreshed screenshots remain
pending for this candidate. One universal iOS binary serves iPhone and iPad.

## 10 December 2026: Settings persistence follow-up

The owner reports lost spacing, table, inspector and font settings. Isolated native regressions reproduce two
failures: preference edits depend on the Settings sheet to write defaults, and restored tab snapshots can win
over newer durable document settings. The session now saves edits at the model boundary, suppresses writes
when loading saved choices, and selects the newest same-document checkpoint. New-field serialization tests
cover the complete value. Both Mac regression paths fail before and pass after the correction. The remaining
202 Core tests outside the separate in-progress palette cases pass. Mac Release and both mobile destinations
compile. The owner scheme edit stays untouched. Accessible palettes and About branding follow separately.

Accessible reader colors now include Blue / Amber, Grayscale and High Contrast choices for each appearance.
The enhanced target is 7:1, with a 4.5:1 standard floor, explicit document/link colors, named swatches and
non-color link/header/highlight cues. System Increase Contrast selects a separate enhanced palette without
replacing normal choices. Tests preserve legacy custom palettes. Native WebKit computed-color checks pass
for all three presets in light and dark. Phone and tablet each pass four affected cases, including font,
spacing/table and palette persistence without Done. All 213 Core and 178 renderer tests, four native builds,
repository and source checks pass. Standards and limits are in specs/monoleaf.accessible-appearance.md.

About now uses the actual Monoleaf icon on Mac, iPhone and iPad. The title uses American Typewriter Bold,
a slab-serif family that matches the icon's style. Version and revision details use primary native text.
The phone screenshot confirms the title, artwork and metadata fit. Both mobile About tests and all builds pass.

The exact signed build 178 lifecycle gate caught a restoration conflict before packaging completion. Choosing
a complete newer history record also replaced an explicit tab's zoom and offset. The restore policy now merges
only newer preferences into the tab snapshot. A focused regression reproduces the conflict before the repair.
Per-tab positions and grants remain authoritative. Candidate 178 is rejected and was not uploaded or installed.

The corrected restore policy passes the full native lifecycle suite, including explicit-tab position precedence.
All 214 Core and 178 renderer cases and all four builds pass. Source formatting and repository checks pass.
A replacement clean-source candidate will supersede rejected build 178.

A clean GitHub runner exposed a missing renderer dependency installation before the root application build.
The Build workflow now runs the existing locked npm install command for src/monoleaf/renderer. A clean install
and all 178 renderer tests pass. Repository checks pass. No dependency versions or workflow permissions change.

## 10 December 2026: Table guidance clipping

The owner reports clipped contrast help at the bottom of Settings > Tables. Native CUA inspection reproduces
the full paragraph beneath the action bar at the Mac scroll limit. Settings now lays out NavigationSplitView
and its footer as separate VStack children. Table help rows use their complete wrapped height. A synthetic
Mac instance shows the entire paragraph above the footer. The owner's app and preferences stay untouched.
The fresh phone test run passes the visibility regression and About navigation. The initial cached test run
executed zero cases and is not treated as acceptance. The matching tablet run is in progress. All component
tests/builds and source/repository checks pass. Build 179 passed its signed suites before this new layout report.
A fresh candidate will include the clipping correction.

The tablet footer visibility check passes. About navigation also passes after the test helper scrolls the split
sidebar instead of assuming that an offscreen category means compact navigation. The native acceptance set
now covers five distinct phone and five tablet cases. Final clean-source build 181 includes all fixes. All four
exact signed Mac suites, original/extracted signatures, ZIP integrity, installer signing, symbols and renderer
source checks pass. The receipt records hashes in specs/monoleaf.settings-candidate181.json. Signed universal
iOS export also verifies. No upload, submission, notarization or replacement of installed owner apps occurred.

## 10 December 2026: Direct toolbar appearance

A shared native sun/moon control now toggles Light/Dark with one primary action. Its secondary menu retains
System, Light and Dark. Mac and expanded iPad use top toolbars. Compact phones use the bottom toolbar.
The existing appearance-mode setting stays shared with Settings. A failing native absent-control case precedes
the change. Two small iPhone and two tablet cases pass, including persistence and existing quick-action fit.
Native Mac CUA verifies direct toggles and the System menu, then restores the original System choice. All
214 Core/178 renderer tests and four native builds pass. An unrelated busy large-phone simulator launch is
not counted as product acceptance. Post-export cleanup, library layout, sidebar text labels and CodeQL health
are separately requested follow-on work. Existing owner scheme edits remain untouched.

## 10 December 2026: CodeQL configuration health

GitHub managed default setup remains unchanged. The latest pushed head 4adfb6b passes Swift,
JavaScript/TypeScript and Actions analyses with empty error/warning fields. The aggregate CodeQL check and
repository test/package job pass. The earlier missing-Swift-category warning reflected a pending scan,
not a checked-in configuration error. Historical failures remain intact. Default-branch security rescan
after merge remains separate under issue 134. Receipt: specs/monoleaf.codeql-health.json.

## 10 December 2026: Reversible post-export cleanup

Settings > Annotations and current-file export options share Always, Ask every time and Never. Never preserves
existing behavior. The session write service captures raw app data before resolving export locations. Only a
successful current-source write can prompt or clear selected fields. One conditional SQLite transaction rejects
concurrent edits before deletion. Copies and failed writes keep data. Ordered drafts and Undo remain available.
Nine cleanup Core cases pass, including notes typed during cleanup and concurrent saved changes. The native
Mac review suite passes eight actual-write cleanup contracts. Policy persistence passes on small iPhone and
iPad. All 223 Core/178 renderer tests, four native builds, style and repository checks pass. The first new
write-boundary regression fails before the service exists. Receipt: specs/monoleaf.export-cleanup.json.

## 10 December 2026: Keep sidebar labels readable

Files, Contents, Links and History remain text. The full native segmented control is used when it fits.
Narrow sidebars use two rows of native text buttons with a checkmark and selected accessibility trait.
Native Mac CUA confirms the two-row presentation. Phone and tablet tests select every named control.
All native builds and source/repository checks pass. Receipt: specs/monoleaf.sidebar-text.json.

## 10 December 2026: Native Start and library layout

Captured the current synthetic Start, Files and Workspaces screens before editing. Bounded Start content,
existing icon artwork, horizontal opening actions, workspace folder cards and clear file rows replace the
path-heavy presentation. A searchable native folder-card popover/sheet replaces the workspace menu. Saved
data badges, full-path hover/copy actions, bounded paging, tab restoration and search remain available.
The first native card tap fails because List exposes a full-row hit area. Moving grids into a scroll container
fixes the actual hit area without relaxing the assertion. Six tablet/five small-phone cases pass in total.
The iPad-only comparison case skips on phone. Light comparison screens and dark picker screens on both sizes
were inspected. All 223 Core/178 renderer tests, four native builds, style and repository checks pass.
Receipts and local image IDs are in specs/monoleaf.library-layout.json and its review document.

## 10 December 2026: Clean-source candidate 187

Signed Mac App Store, Developer ID and universal iPhone/iPad exports verify from clean source 9e910fe.
All four exact signed Mac suites pass, including the eight actual-write export cleanup contracts. The first
signed run used a repository screenshot output path outside the app sandbox. Returning JSON through stdout
and keeping PNGs in app-owned temporary storage corrects the harness without changing entitlements.
Original/extracted signatures, installer signing, ZIP integrity, matching symbols and renderer source verify.
The local Mac test ZIP and mobile IPA are recorded in specs/monoleaf.reading-polish-candidate187.json.
No upload, submission, notarization or installed owner app replacement occurred. Physical acceptance and
remaining provider/hardware/store-asset gates remain separate. Issues 141–144 are closed as verified work.

## 11 December 2026: Merge the verified PR and use main directly

The owner asked whether the open PR should merge and authorized direct commits to main for now.
PR #135 was the only open PR. Its exact head 5cd7fdf passed test-and-package, CodeQL Swift,
JavaScript/TypeScript, Actions and the aggregate CodeQL check. It had no conflicts or review comments.
The PR was marked ready and merged as 5a087c42e30fadd0a9c3db936a7b35018a702f4c.
The local checkout now uses main. The existing owner Xcode UI-test scheme edit remains byte-for-byte unchanged.
ADDITIONAL.md records the direct-main preference. This merge does not upload or publish build 187.
Default-branch security rescans and remaining physical/provider/hardware acceptance remain separate gates.

## 11 December 2026: Repeated settings reset in installed build 187

The owner reports that settings still do not persist or reload. Reopened issue 136 and withheld release
acceptance. The running app is installed build 187 without temporary flags. CUA confirms a new-process
restart retains the observed font choices on Start. A separate attempt to quit with Settings open did not
confirm a new process and is not counted as acceptance. Original line-number/font choices were restored.
An automatic review blocked a stale control click identified as Reset. No reset occurred. Fresh controls
provided a safe continuation. No personal document text or note data was needed for diagnosis.

New failing native contracts reproduce stale Start settings, passive dismissal overwriting defaults, and
defaults failing to load when history cannot open. Done now dismisses without re-saving untouched values.
Start refreshes current defaults when Settings opens. App defaults load independently of history storage.
The native review now passes all seven settings checks. Two separate native processes pass six checks
for complete app/document settings and reading positions. Three real mobile relaunch cases pass on each
phone/tablet size. All 223 Core/178 renderer tests, four builds and style/repository checks pass.
Existing per-file settings semantics remain unchanged. The owner's precise reset context is still pending,
so issue 136 remains open. No owner app replacement or upload occurred. Evidence: monoleaf.settings-relaunch.json.

## 11 December 2026: Signed settings verification build 191

Clean-source e9f6313 Mac Developer ID/App Store and universal iOS exports verify. The exact signed Mac
app passes the native review, lifecycle and artifact suites and both separate-process settings phases.
The independent presentation check fails for light/dark filename capture while every other Boolean
appearance check passes. The fixed coordinate sample may be layout-dependent. An attempted own-window
accessibility-frame lookup also failed and was not accepted. Its patch and diagnostics remain local.
The baseline test stays failed and is tracked in issue 145. It is not waived or called a passing release gate.

Build 191 is a settings verification build. Original/extracted signatures, CRCs, installer signing, symbols
and embedded renderer source pass. The receipt preserves the failed suite and pending owner acceptance.
Issue 136 stays open because the installed 187 Start-only font restart did not reproduce every reported
reset path. Existing per-file precedence remains unchanged and the owner's exact context is pending.
No installed owner app was replaced and nothing was uploaded, submitted or notarized.

## 11 December 2026: Owner accepts settings and reports thin borders/window placement

Owner input: "ok. Here are the exact settings I changed: Fonts) Changed notes and annotations fonts. Tables) Enabled first column emphasis, changed border width to 0.5px and changed its color to Teal. Changed header row background to Green and text to Blue. Text Size) Changed character spacing to 0.02em and line width. Annotations) Set clear exported data opton to Ask Every Time. Of all these settings, border size for tables didn't take effect at all. Everything else changed correctly and when I quite and restarted, they were preserved too. But, I found another bug too: window position and size is not remembered. Should we offer an option for that? I know I asked you to start the app maximized; that's OK for the first time but if the user ever changes size or location, we should preserve and load that next time. WDYT?"

Closed persistence issue 136 with the owner's exact acceptance. Reproduced border issue 146 in actual
WebKit: enhanced contrast renders requested 0.5 and 0 px as 2 px. Remove only the silent width minimum.
Enhanced colors and semantic/non-color cues remain. New cascade and virtual-boundary tests pass. Native
WebKit now renders 0.5, 0 and 3 exactly at 2x, retains Teal, and keeps document identity. Full review,
223 Core/179 renderer tests, four native builds and source/repository checks pass.
Native window restoration is tracked separately in 147. Issue 145 remains a release blocker.

## 11 December 2026: Native window placement

Window placement now uses AppKit saved frames. With no saved regular frame, the window maximizes within
the usable display. Native move/resize events save visible selected regular windows. Subsequent launches
restore size and position and constrain unavailable-display positions to a current display. Presentation,
native full-screen transitions, minimized state and temporary smoke/demo windows do not replace owner placement.
No extra preference is needed for this default behavior.

The unchanged always-maximized behavior fails the native round-trip regression. Five native checks now pass,
including a shown restored window and presentation exclusion. Two fresh processes also restore the shown
window's frame exactly while retaining app/file preferences and reading position. An initial synthetic cleanup
crash came from a raw NSWindow release-on-close ownership conflict. The fixture now uses Swift ownership,
and fresh runs pass. All 223 Core/179 renderer tests, four builds and source/repository checks pass.
Evidence: specs/monoleaf.window-placement.json. Issue 145 remains an independent release blocker.

## 11 December 2026: Signed border/window test build 194

Clean source a5783b1 produces signed Mac Developer ID/App Store exports and the iPhone/iPad IPA.
All four exact signed Mac suites pass on this run, including presentation. Thin-border samples render
0.5, 0 and 3 px exactly at 2x. Eight checks across two separate signed processes pass, including shown
window size/position, app defaults, file settings and reading position. CRCs, original/extracted signatures,
installer signature, symbols and embedded renderer source verify. Issues 136, 146 and 147 are closed.

The earlier filename screenshot failure is intermittent. Its cause remains unresolved under open issue 145.
This passing run does not close that issue or waive the remaining release gates. Mobile settings UI evidence
comes from build 191, not a new physical 194 run. The signed test ZIP is under ReleaseCandidate/1.1.0-194.
No owner app replacement, upload, submission, notarization or deployment occurred.

## 11 December 2026: Independent window restoration choices

The owner corrects the previous automatic choice: offer Restore Last Window Position and Restore Last Window
Size. Both default off, so ordinary launches maximize after a user resizes or moves a window. The controls
belong to app-wide Mac Settings > Reading layout and stay separate from file overrides and reader resets.
Issue 148 supersedes the automatic behavior in 147. Size only centers saved dimensions on the main display.
Position only maximizes on the remembered display. Both on restore the saved frame within a current display.

A native failing regression demonstrates that the prior code restores saved geometry with no opt-in. New
Core contracts cover all four persistent combinations and synchronization across settings sessions. Native
acceptance covers the default, independent modes, full restoration, presentation and missing displays. The
centered-size test exposed AppKit rounding an origin from 551.5 to 551 points. It requires exact dimensions
and allows at most half a point of centering error. This preserves the intended centered native behavior.

All eight native window cases and nine separate-process checks pass. Full validation passes 227 Core and
179 renderer tests, four native builds, source style and repository checks. The owner scheme edit remains
unchanged. Prepare a clean signed Mac test build after the source commit. Store release gates stay separate.

Clean source 5d79620 produces signed Mac test build 196. All four exact signed suites pass, along with all
eight window cases and nine separate-process checks. ZIP integrity, original/extracted signatures, installer
signing, symbols and renderer source verify. Issue 148 is closed. No new mobile archive or physical testing
was performed for the Mac-only controls. No upload, notarization, submission or owner app replacement occurred.
Receipt: specs/monoleaf.window-options-candidate196.json. The previous intermittent capture issue 145 stays open.

## 11 December 2026: Restore file/workspace sidebars

The owner accepts build 196, then reports that both sidebars must be reopened after quit. Save each pane's
open/closed state and selected tab. Folder documents share the workspace layout. Standalone files retain
independent layouts. Remember Sidebar Layout is an app-wide option under Reading layout, enabled by default.

A new separate-process regression fails on the old implementation. Optional timestamped layout values now
travel through existing history, tab and workspace payloads without changing Markdown or schema versions.
Newer layout checkpoints replace stale snapshots independently of reading position and appearance. Mobile
temporary sheet dismissal and inactive-tab hiding keep the durable layout. A stale native inspector callback
also reproduced a cross-file leak. The binding now rejects old document/requested-state completions.

All ten native sidebar cases and ten checks across two processes pass. Two focused UI cases pass without
skips on each small iPhone and iPad simulator. The older tab test needed stable selector identifiers because
menus and file rows share labels. Synthetic tests also needed shared reading storage and canonical temp paths.
Full verification passes 235 Core/179 renderer tests, four native builds, source style and repository checks.
The owner's scheme edit remains unchanged. Issue 149 tracks completion separately from store publication.
Clean signed packaging follows. No owner app replacement, upload, notarization or submission occurred.

## 11 December 2026: Signed sidebar test build 198

Clean source 505acc8 produces signed Mac Developer ID/App Store and iPhone/iPad exports. All four exact
signed Mac suites pass, including all ten sidebar cases. Ten checks across separate processes also pass.
Archive CRCs, original/extracted signatures, installer signature, matching symbols and renderer source
verify on both platforms. The Mac test ZIP is under ReleaseCandidate/1.1.0-198. Issue 149 is closed.
Receipt: specs/monoleaf.sidebar-candidate198.json. Physical mobile acceptance was not repeated. No owner
app replacement, upload, notarization, submission or deployment occurred. Issue 145 remains separate.

## 11 December 2026: Remember preferred sidebar widths

The owner requests width restoration and explicitly allows regular widths or collapse when space is limited,
without losing the preferred sizes. Optional widths now accompany existing file/workspace/tab layout metadata.
Remember Sidebar Layout includes widths. Automatic resize/presentation does not replace user preferences.
A pure budget policy uses regular widths before temporary collapse. Wider windows recover the saved layout.

Native probes use public arranged panes and user-resize notifications without replacing delegates or intercepting
input. Resize writes debounce for 150 ms and flush on context switch or close. Native restoration waits for
presentation/layout to settle. UIKit viewport changes preserve requested layout across compact/regular modes.

Prototype runs crashed with invalid raw-subview divider indexes and synthetic framework-wide notifications.
The corrected probe indexes arrangedSubviews and the test exercises only the app receiver. A decorative-view
regression and automatic-resize negative case pass. Native inspector presentation readiness and divider-edge
coordinates are covered by actual width checks. Earlier failures remain evidence, not acceptance.

All nine native width cases, the workspace width switch, and eleven checks across two processes pass. Each
phone/tablet simulator passes two focused UI cases without skips. Full checks pass 242 Core/179 renderer tests,
four builds, source style and repository contracts. Owner scheme edit remains unchanged. Issue 150 tracks the
fix. Clean signed local packaging follows. No owner app replacement, upload, notarization or submission occurs.

## 11 December 2026: Signed preferred-width test build 200

Clean source afe922f produces signed Mac and iPhone/iPad exports. Review and artifact suites pass. All eleven
signed separate-process checks pass, including both widths, app/file settings and window placement. Signatures,
ZIP/IPA CRCs, installer signing, symbols and source metadata verify. Mac lifecycle and presentation suites time
out before detailed reports. A lifecycle retry also times out. The desktop subsequently reports locked through
a read-only CoreGraphics session query. Retain all failures and leave the signed window checks pending an
unlocked desktop. No failure is waived or counted as passing. The owner was asked to unlock through the UI.

Issue 150's implementation is verified by nine native source width cases, workspace and process checks, all
platform builds and phone/tablet UI regressions. Its closure is separate from pending release acceptance in
28/65 and the existing intermittent screenshot check 145. Build 200's test ZIP is ready for local inspection.
No owner app replacement, upload, notarization, submission, deployment or security-setting change occurred.
Receipt: specs/monoleaf.sidebar-widths-candidate200.json.

## 11 December 2026: Resumed build 200 sidebar acceptance

The owner requests continuation and reports unified Back/Forward and same-file export usability issues.
Resumed exact signed lifecycle succeeds, including all actual width cases. Presentation reaches its normal
checks and fails only the known light/dark filename-contrast samples under issue 145. Earlier timeout reports
remain preserved. Strict package verification and all eleven signed process checks pass. No uploads, owner
app replacement or security-setting changes occurred. Finish this sidebar handoff before the new tasks.

## 11 December 2026: Unified reading-location navigation

The owner requests one Back/Forward trail for sections and files. Implement a bounded256-stop history per
tab. Scrolling changes the current stop, linked tabs inherit independent trails, and in-file traversal
keeps the renderer. Capture immediate departure positions and suppress history during restoration. Failed
opens keep the old epoch/history. Red Core/bridge/initial-fragment cases precede fixes. Nine native
navigation cases, two UI cases per phone/iPad, 248Core/181renderer/fourbuilds/style/repository pass.
No owner app replacement or publication. Issue151 evidence: specs/monoleaf.navigation-history.json.

## 11 December 2026: Direct current-file export

The owner reports repeated Save/overwrite steps for current-file export. Persisted reader bookmarks were
read-only, and denied writes used NSSavePanel. Keep reading grants read-only. Retain optional per-file
writeBookmark only after successful explicit write-back. Merge newer grants into stale tab snapshots and
limit resolved grants to the same canonical source. Denied Mac writes now authorize the existing file
through NSOpenPanel. Copies/sidecars keep Save. Legacy/roundtrip/restoration contracts fail before the
implementation. 253Core/181renderer/fourbuilds/native-review/style/repository pass. Synthetic app-owned
files prove export/persistence behavior, not external Powerbox/provider authorization. Preserve that
acceptance distinction under24. No owner replacement or publication. Evidence: specs/monoleaf.current-file-export.json.

## 11 December 2026: Combined signed navigation/export build 203

Clean source28f6007 exports Mac DeveloperID/store and mobile store artifacts. Original/extracted signing,
CRCs, installer, symbols and embedded source verify. Exact signed review/export, artifact and eleven
process checks pass. Lifecycle/presentation fail after the desktop locks. A read-only CoreGraphics query
confirms lock. Preserve all failures and request an unlocked desktop. No waiver or release-readiness claim.
Implementation151/152 are closed independently. A temporary artifact-path substitution typo was corrected
by moving the new archive into the repo's local artifacts folder and removing only the empty typo folders.
No owner app replacement, upload, notarization, submission, deployment or security change occurred.
Receipt: specs/monoleaf.navigation-export-candidate203.json.

## 11 December 2026: Preserve explicit export access across active tabs

Final review finds a different active tab can overwrite retained writeBookmark with nil when it checkpoints
newer reader-only metadata. A real SQLite regression fails. Merge the existing approved grant inside the
existing atomic history replacement after freshness/deletion checks. A new explicit grant wins. This
keeps normal reading access unchanged. 254Core/181renderer/fourbuilds/style/repository pass. Signed build203
remains historical and must be superseded for this correction. Desktop lock still prevents signed UI checks.

## 11 December 2026: Signed combined test build 204

Clean sourced1cef3b includes cross-tab preservation. Mac and iPhone/iPad exports verify original/extracted
signing, CRCs, installer, symbols and embedded source. Exact signed review/export, artifact and eleven
process checks pass. Source verification is254Core/181renderer/fourbuilds plus focused navigation UI on
phone/iPad. The desktop still reports locked, so lifecycle/presentation are not repeated or counted as
passed. Keep203's earlier failures preserved and request unlock once. No installed owner app replacement,
upload, notarization, submission, deployment or security change. Receipt: specs/monoleaf.navigation-export-candidate204.json.

## 12 December 2026: Authorized1.1.0 Store uploads and draft preparation

The owner accepts functional behavior and requests all Monoleaf platform updates and review submission.
Both preserved clean-source d1cef3b build204 archives upload successfully after Xcode account refresh.
Apple processing and both selected builds are verified. Both1.1.0 drafts use manual release and existing
private contact. Published Data Not Collected remains unchanged. Public support/privacy return200 using
a browser user agent. Replace four Mac, two medium-phone, one large-phone and two iPad screenshots with
inspected current captures. Exact signed Mac lifecycle passes. Filename145 remains. Release Simulator
Files/notes tests pass2perphone/tablet plus1largephone, with UIKitToolbar warnings retained. No physical
mobile/TestFlight retest is claimed. Browser automation recovers from timeouts and shared-tab changes.
The App Store Connect session expires during the owner pause before review submission. Ask owner sign-in
and preserve exact progress without claiming submission. Receipt: specs/monoleaf.update110-submission204.json.

## 12 December 2026: Both Monoleaf updates submitted for App Review

The owner restores the expired Store session and pauses competing Chrome automation. Verify saved iOS
1.1.0 build204 and manual release. Submit the ready iOS draft. Apple confirms1ItemSubmitted and Waiting
forReview at8:16AMAsia/Kolkata, submission521b3ebf-2ff2-4968-96b1-03eabd0ebf60. Verify saved Mac build204,
four current screenshots and manual release. Add and submit the Mac draft. Apple confirms1ItemSubmitted
and WaitingforReview at8:18AM, submission3228b0f5-a8ed-4934-a459-9524dd0124c0. Both remote buildIDs and
review URLs are recorded in specs/monoleaf.update110-submission204.json. No approval or public1.1.0release
is claimed. Release107 remains open for review outcome and manual release. Owner Xcode scheme preserved.

## 12 December 2026: Route About through Settings

The owner reports a collapsed standalone About window and requests the same Settings route as Help.
File bug153. Add native regressions first. Five About cases fail before the production change, while
Help passes. Route both menu actions through one private Settings-category helper. Remove the unused
standalone window builder and controller dictionary. All six checks and full lifecycle pass, including
actual sheet dimensions, switching an existing sheet and no-window startup. 254 Core, 181 renderer,
four builds, style and repository checks pass. A test-helper extraction then passes active ARM build
and full lifecycle again. Preserve the owner scheme and both submitted build204 artifacts. Prepare a
clean signed Mac test build without cancelling review, uploading or replacing the submission.

## 12 December 2026: Signed About fix build 207

Commit and push source6c5c502, then use a clean detached worktree. Archive/export Mac1.1.0 build207
with both Developer ID and App Store signing. All six exact About/Help checks, full lifecycle,
review/export, artifact-copy and separate-process settings checks pass. Original/extracted signing,
ZIP CRC, installer signing, matching ARM/Intel symbols, version and renderer source verify. Record
specs/monoleaf.about-settings-candidate207.json. Close153 independently of Store publication. No mobile
implementation change, upload, review cancellation, replacement submission, notarization or installed
owner app replacement. Both submitted204 artifacts remain unchanged.

## 12 December 2026: Complete exported annotation and notes boxes

The owner requests complete outlined entries for inline and end-section exports, including persisted
appearance options. File154, add failing Core and renderer tests, then wrap entire entries in portable
Markdown blockquotes. Generated markers remain outside boxes. Add bounded fractional border width and
four adaptive palette roles under Annotations. Source context ignores generated headings. Native
diagnostics find the inline Notes heading differs from footer Notes. Add a failing regression and
recognize both. All28geometry checks pass in real WebKit, across two layouts and two modes. 258Core,
187renderer, fourbuilds, style/repository and two-process settings pass. Preserve legacy export replacement,
source-line translation and literal comments. Old exports gain boxes on re-export. Other viewers choose
their own quotation appearance. Optional numbering53 follows. The first-use export permission can be
necessary because reader grants are read-only. Ask whether approval repeats before changing permissions.
No Store upload, submission replacement, installed owner app replacement or security change.

## 12 December 2026: Optional automatic section gutter numbers

Activate deferred53 at the owner request. Add failing renderer and persistence tests first. Compute
heading numbers once during parsing, skip a sole document title and generated headings, compress
skipped levels and continue authored numeric sequences without duplicate labels. Mount display-only
labels in the existing non-selectable gutter, independent of source lines. Cache maximum label width.
259Core/195renderer/fourbuilds, native WebKit geometry/copy and two-process settings pass. Two targeted
Settings tests pass on each phone/iPad Simulator. Retain initial Release temporary-fixture errors,
runner preflight failures and test gesture/popup-type corrections. No product persistence workaround.
The owner confirms every export asks for file permission and export choices reset. File155/156. Cleanup
Ask concerns only local reading-data removal. An isolated sandbox probe receives approval for a synthetic
external file during a computer-control timeout. Its saved bookmark supports repeated atomic writes in
fresh processes, including stale resolution. Platform access can persist. Investigate actual app routing.
No Store upload, submission replacement, installed owner app replacement or security-setting change.

## 12 December 2026: Preserve export dialog choices

156: replace temporary dialog defaults with bindings to existing reader preference persistence. Retain
content, metadata, placement and destination. Quick current-file/copy menu actions reuse the saved
options. dataOnly remains derived, mobile maps unavailable current-file writes to copies, and partial
records/future enum values keep safe defaults. Red persistence tests precede implementation. 263Core,
195renderer, four builds, full native review and two-process settings pass. One actual export-dialog
cancel/reopen/relaunch UI case passes on each phone/iPad. Source style/repository pass. Close156
independently of publication. The isolated sandbox probe also prepares a read-only synthetic bookmark
for actual reader authorization regression155. No Store upload, owner replacement or security change.

## 12 December 2026: Reuse durable export permission in older tabs

155: isolate a signed QA application and one synthetic external file. The CUA picker call times out for
almost three hours, but the probe subsequently reports that the expected file was selected and written.
Verify the stored sandbox bookmark in fresh probe processes without another picker. Add an actual reader
regression gated to the separate QA identity. Approved exports work, but a tab with a nil in-memory grant
fails Cocoa513 despite a durable history grant. Only then change exportURL to consult latest durable
state and memory, validating the exact granted file and current source/destination. The regression turns
green. Fresh read-only access denies writing before approval is applied, stale-tab recovery passes, and
two exports in a fresh process pass with cleanup Ask. Refresh the read-only test control after replacements
and save restart state after all writes. Do not mislabel an already approved restored file as unapproved.
Refactor test helpers and repeat. 263Core/195renderer/fourbuilds/regularNativeReview/style/repository pass.
No normal owner app metadata/content, cloud provider data or system security settings were changed. The
QA identity is distinct from canonical distribution. Keep external provider/canonical gates under24.
Prepare a clean signed candidate next. No upload, notarization, submission replacement or owner replacement.

## 12 December 2026: Clean signed reading/export candidate 212

Archive clean sourcea4da674 for Mac and iPhone/iPad. Export Developer ID and both local Store artifacts.
Original/extracted signatures, CRCs, installer, architectures, matching symbols, source/version and the
exported IPA distribution profile verify. Correct the verifier to inspect the exported profile rather
than the archive development profile. Exact signed review/export, artifact/copy and two-process
settings pass. Lifecycle fails with file-unavailable during the locked desktop. Preserve the original
attempt and read-only lock flag. Ask owner unlock and keep the gate pending, not waived. Source QA
external grant evidence remains distinct from canonical/provider acceptance. Source263Core/195renderer/
fourbuilds and three targeted UI cases per phone/iPad pass. Neither installed app nor submitted204
artifacts change. No upload, notarization or submission replacement. Receipt:
specs/monoleaf.reading-export-candidate212.json.


## 12 December 2026: Rendered hover previews

The owner reported raw Markdown, visible comments, and clipped preview content. They requested scrolling, resizing,
saved default dimensions, remembered last size, and temporary fitting on smaller screens. Issue #157 tracks this work.

Reuse the existing Markdown parser, worker and sanitizer. Keep the read bounded to a local 16 KiB preamble and cap rendered
blocks/output. Hide complete and truncated comments and front matter. Show images as descriptions and diagrams as source
without fetching resources on hover. Add independently scrolling content, an accessible pointer/keyboard resize control,
and app-wide default width/height, remember-last-size, and reset controls under Settings > Navigation. Reject stale replies,
retain nested-link base paths and native access checks, isolate preview selection, and avoid changing the reader index.
Validation and remaining limits are recorded in specs/monoleaf.hover-preview.json. Existing Store submissions remain separate.

Clean source c6c4042 produced signed universal Mac test build 214. Preview and separate-process settings checks pass.
Original/extracted signatures, ZIP integrity, embedded source, architectures and symbols match. The sandbox denied the
optional screenshot write to the external Evidence folder. That attempt is preserved. Signed review passed without the
optional output. The inspected unsigned source snapshot is labeled separately. No Store upload, notarization, new mobile
archive or owner-app replacement occurred. The candidate receipt records the exact checks and remaining scope.


## 12 December 2026: Section numbers in Contents

The owner requested the automatic document section numbers in a matching gutter in the left Contents pane.
Pass the existing heading token numbers through the outline index and optional native NavigationEntry field.
A shared native label reserves an aligned, bounded number column while titles wrap and retain hierarchy.
Reuse the existing automatic-section-number setting. The document title and artifact rows keep blank slots.
Authored numbering, source text and jump targets remain unchanged. Cache the column sample when the outline changes.
Full numbers remain in accessible labels. Issue #158 follows #53. Validation is recorded separately from publication.

The final checks pass: 266 Core tests, 204 renderer tests, four platform builds, Mac review/index compatibility,
and one native UI case on each iPhone/iPad simulator. Screenshots confirm aligned numbers and wrapped headings.
The mobile test now opens a dedicated automatic-heading fixture. Existing Scroll.md headings are authored Section N
prefixes and correctly suppress duplicate labels. A zero-test incremental retry was not counted as passing.
The source scheme edit remains untouched. A clean signed Mac candidate follows without changing Store submissions.

Clean source fe6a14e produced signed universal Mac test build 216. Exact signed Contents/index review, preview
regressions and separate-process settings pass. ZIP integrity, original/extracted signatures, embedded source,
architectures and debug symbols match. Inspected phone/iPad Debug test captures are labeled separately in Evidence.
The new candidate is local, not notarized or uploaded. Existing Store submissions, mobile archives and owner apps remain unchanged.


## 12 December 2026: Verify all platforms and replace the pending build

The owner accepts the Contents gutter and authorizes final checks across iOS, macOS and iPadOS. If checks pass,
remove the old pending build and submit the current build instead. Freeze accepted product source fe6a14e,
version 1.1.0 build 216, across Mac and universal iOS. Preserve prior artifacts and the unrelated owner scheme edit.
Prepare the replacement completely before withdrawing an existing review. Keep manual public release, existing
privacy/contact and Outcrop Inc. Request browser sign-in and unavailable physical devices while independent checks run.
Track actual outcomes in issue #159 under #107 and specs/monoleaf.replace204.json. No website deployment is included.


## 12 December 2026: Complete build 216 QA and repair mobile test selectors

The owner confirmed both devices awake and refreshed the Outcrop Xcode account. Frozen source fe6a14e
passes 266 Core tests, 204 renderer tests, four native builds, runtime audit and signed Mac review,
lifecycle, artifact and presentation checks. The complete mobile suite executes 61 cases per device.
Initial unexpected failures trace to ambiguous labels and offscreen lazy Settings controls. Repair only
the UI tests using existing identifiers and bounded detail-column scrolling. All failed journeys pass
on equivalent retests. Keep the original failures and known expected failures/skips in the receipt.
Release Files/Notes checks pass two cases per simulator after the test helper respects the restored pane.
Physical iPhone and iPad each pass four signed Debug cases from the same product source.

The native benchmark passes render, search, jump and viewport checks with synthetic 1 MiB and 10 MiB
fixtures in a separately identified QA copy of the exact Release executable. The app sandbox remains
enabled. Original release artifacts remain unchanged. Preserve failed fixture/setup attempts and do
not count the M5 Pro64GB host as reference-machine or energy acceptance. Validated Mac/iOS216 packages
have matching symbols, versions, renderer source and signatures. Both CLI upload attempts fail account
access even after refresh. Organizer recognizes the account and starts the Mac upload. Old submissions
remain unchanged until both uploads finish and Apple processes the builds.


## 12 December 2026: Replace both pending Store builds with216

The owner confirmed App Store Connect selected and Chrome available. Both216 uploads succeed through
Xcode Organizer. Apple lists both build216 versions as Ready to Submit. The prior Mac204 entered In
Review before cancellation. Cancel both prior submissions and confirm Removed. Attach build216 to
each platform. Preserve private contact and existing privacy/pricing. Update accurate platform
descriptions, What's New and build216 review notes. Existing default-reading screenshots remain
accurate and are retained after current-capture comparison. Set manual release explicitly on both
versions because live UI showed Automatic, despite the previous receipt. Save and verify both choices.

Submit macOS at22:39IST and iOS at22:42IST. Both replacement submission details show build216 and
Waiting for Review. IDs and links are in specs/monoleaf.replace204.json. Prior204 submissions show
Removed. No published app, historical build, installed owner app or security setting changed. No
notarization or public release occurred. Close completed submission task159 and test-harness160, while
parent107 retains Apple approval/public-release work and separate coverage issues remain open.


## 13 December 2026: Publication, issue audit and launch drafts

The owner requests: "great. check the status of issues on teh repo and close any that are done please."
Read all15 live open issues and their relevant evidence. Completed feature/submission tasks are already
closed. Dependabot has zero open alerts. CodeQL has one open bad-tag-filter finding in a renderer test
assertion, not a confirmed production sanitizer defect. Fresh main scans run without configuration errors.
Preserve security128/134 and incomplete provider/hardware/tooling/investigation issues.

The owner then confirms: "ok. the apps are approved and distributed. update the website if needed. then,
let's working on a short and sweet linkedin post and a hacker news showhn post. I want to highlight the
why first followed by the tool itsefl. Use the guidelines in LANGUAGE.md to writei t and then I can edit further."

Apple's current public lookup confirms1.1.0, Outcrop Inc and Free, released12December18:44:39UTC.
Cached public search HTML still shows older copy and is not treated as the current version source.
The live website still claims remote images are blocked. Update product/support/privacy copy to describe
optional source-site downloads, offline cache, previews, Contents numbering and export behavior. Existing
platform links, screenshot provenance, analytics and native privacy boundaries remain unchanged. Website
tests/build/generated-site validation and lint pass. Deploy the committed site through the explicit
Cloudflare command under the owner's request, then verify live pages. Social drafts remain unpublished.
Issue161 tracks this work. The unrelated owner scheme edit remains untouched.


## 13 December 2026: Live website and editable launch posts

Website source b5ecbba deploys successfully through the maintained explicit command. Cloudflare version
32a02423-9067-4a94-bca5-8a1a39e430c5 serves the product, support and privacy changes. All five checked
URLs return200. Both hostnames agree. Current version wording, remote controls, privacy source-request
disclosure, offline caching and three canonical platform download links pass live checks.

Prepare LinkedIn and Show HN drafts in src/monoleaf/AppStore/LAUNCH-POSTS.md. Each explains reading
specifications and taking notes without changing source before describing Monoleaf. Keep claims tied
to implemented features and omit unsupported speed rankings or reference-machine claims. Follow
instructions/LANGUAGE.md and current Show HN guidance. Neither draft is posted.

Refresh stale issue1/8/65/107 and tooling/security summaries using current evidence. Close107 now that
the owner and public Apple lookup confirm distribution. Keep security128/134 open for the remaining
CodeQL finding in a test assertion. Keep145 open despite current presentation passing because its earlier
intermittent failure lacks an established cause. Incomplete acceptance and direct download remain open.
Close161 after committing verified drafts and publication records. Remaining issue counts are checked live.

## 13 December 2026 — Public repository documentation

The owner asked whether the root documents and links still describe Rapid.
The owner then clarified that Composure is on hold and should stay out of the public app list.

The root README now introduces Monoleaf and CropPrint and links to their store pages, guides, and source.
The build table uses each app's iOS command because the root command also invokes a Mac-only component.
The maintainer guides distinguish the full build from individual app builds. Earlier setup records remain dated.
The Monoleaf guide now reflects the published version, remote loading, and optional cleanup after export.
Repository tests passed with one Python skip. No product code, build routing, or website deployment changed.
The separate live support page still has two identical Monoleaf IDs and no former-name anchor.

## 15 December 2026 — Monoleaf mobile sharing

> I found some bugs in the Monoleaf app when using it on iPhone & iPad. In the "Share" dialog, Monoleaf does not appear as an option to select or set as default for Markdown files, especially viewed on the web. I couldn't add it either. So, I had to copy the Raw markdown URL from say, gitHub and open via the "Open URL" button i the app. That's inconvenient ...

The previous browser action required a user-created shortcut. The mobile app now includes a Share extension.
It passes the confirmed link or file copy to Monoleaf when the reader becomes active.
The reader accepts GitHub file pages and applies existing remote loading settings.
Files uses a separate Markdown registration. The shortcut remains available for immediate launch.
See specs/monoleaf.status.md for simulator evidence, release requirements and verification limits.

## 16 December 2026 — Pause Composure in shared workflows

> sorry were there any problems durign this run/

The Monoleaf tests passed. The full run stopped in ComposureModelsTests.

> Composure is paused for now. Don't run its tests or builds or anything as part of other projects. Note it and comment any calls into its scripts out.

Disabled the Composure profile and commented out the direct test call. Shared builds, cleanup, style checks,
and Python and Bats test discovery now exclude the paused project. The active suite and root iOS build passed.
No Composure code ran during this change. Its earlier test crash remains unresolved.

## 16 December 2026 — Verify Monoleaf sharing and prepare the mobile patch

> ok. have we fixed the bug I pointed out with Monoleaf?

> well iphone is connected; you can verify on it.

> also in Chrome, I have logged into app store conncet if you want to make the submissions once done.

> is everything done? are you just wiating for the iphone and ipad to connect?

The Share fix passed on both simulators. App Store Connect showed iOS 1.1.0 build 216.
Prepared iOS 1.1.1 and a separate development app to protect the installed copy.
See specs/monoleaf.status.md for device results and submission status.

## 17 December 2026 — Mobile candidate 225 and device verification

> the iphone is connected

> Retry now. I will approve on the iPhone.

Xcode Organizer exported the signed iPhone and iPad package from clean commit d11ad26.
The signed simulator tests passed on both device classes. The iPhone first required device authentication.
Its Share menu had separate More controls for actions and apps. The development test uses the app row.
See specs/monoleaf.mobile-release-candidate225.json for the exact package checks and device results.

## 17 December 2026 — Physical iPhone retry

> try the iphone again

The iPhone 12 mini passed the Safari test in Monoleaf QA. The Share app row needed two swipes.
The reader opened the GitHub README and retained First.md. The test did not use a shortcut or copy a raw URL.
See specs/monoleaf.mobile-release-candidate225.json for the separate Files check and release limits.

## 17 December 2026 — Retry Files on the unlocked iPhone

> phone is unlocked, test again

The signed QA test reached the Guide.md menu. The recording showed that the gesture did not select Get Info.
The phone locked before the test could read Always Open With. The earlier Safari result remains valid.

> Ready. I will tap Get Info.

> done

The owner opened Get Info for Guide.md. The iPhone showed Monoleaf as the current app.
The first tap missed the picker. A focused test tapped the arrow beside Always Open With.
Files listed Monoleaf and Monoleaf QA. No selection changed. The iPad Air remained locked.

## 17 December 2026 — Physical iPad verification and submission hold

> ipad is also connected and unlocked

> done

> Unlocked, with Get Info open

> Both Monoleaf and Monoleaf QA

Safari sharing passed on the iPad Air. The GitHub README opened and First.md stayed open.
The owner and a focused test confirmed both apps under Always Open With for Guide.md. No selection changed.

> I have one more feature to add so may be wait for that instead?

Xcode Organizer confirmed validation and upload of version 1.1.1 build 225.
The new version form was canceled before creation. Submission is on hold for the next feature.

## 17–18 December 2026 — Display-only section numbering

> Somebody has asked for really two features: 1) Many agent generated markdown files have automatic section numbering schemes inside the document. For example, 1, 1.1, 1.2, 1.2.1 and so on. In fact, we also do this in Monoleaf where we can toggle section numbering if we want. A customer asked for the opposite: they want an option to strip section numbering out of the markdown file when viewing. In particular, the section numbering format might be quite different from a standard one, and the markdown file shoudl not be edited. So this is purely a display affordance. 2) The second feature is to do automatic section numbering from a vareity of format combinations. For example, Title is nevered numbered, but Heading 1 is a capital letter, while Heading 2 is a Roman number while Heading 3 is always a arabic numeral and so on which is a custom numbering format. But built in formats might use standard forms like A, A.1 and so on. Antyhing that looks like an Appendix might use Appendix A and so on (only if detected). And the kicker: we have to do all this statically without any LLM at runtime. This stuff has been configurable via settings too. Doable?

> Right. What will happen when I add an annotation? I hope the original section numbering won't change right?

> looks good. go ahead.

Implemented independent hiding and generation controls under Reading layout. The worker uses local patterns and heading sequences.
The reader and Contents share a display outline. Original heading IDs, quotation positions and export text remain independent.
The annotation tests include a number that disappears from view and returns when the original display is restored.
App Review remains on hold. The uploaded build 225 predates these changes. See specs/monoleaf.status.md and issue #162.

## 18 December 2026 — Verify numbering on the physical iPad

> well ipad is connected and unlocked

Monoleaf QA build 231 ran on the iPad Air. Mixed numbering and persistence across relaunch passed.
The first navigation check timed out waiting for the sample heading. The unchanged test passed on retry.
The App Store version and the submission hold remain unchanged.

## 18 December 2026 — Section number placement

> Ah ... a couple of issues I saw while seeing this run: 1) the font/size/color/location of the generated section numbers does not match the document. In fact, I was expecting it would be inline in the displayed document . 2) the way it is displayed in the gutter, it looks right justified so nested sections grow leftward. For example:                1
>                                                                       1.1
>                                                                     1.1.1
>
> whiel I might have expected:
>
>                                                                     1
>                                                                     1.1
>                                                                     1.1.1
>
> Does that make sense?

> great. go for it.

Inline is now the default placement. Generated numbers use the heading style in the reader.
The optional gutter aligns section numbers to the left. The preview and Contents share the same layout.
Saved placement choices and source line alignment stay intact. See issue #163 and specs/monoleaf.status.md.

## 18 December 2026 — Retry placement checks on the physical iPad

> try ipad again

Monoleaf QA build 232 ran on the iPad Air. The first run passed the placement and preview check.
All three checks passed together on retry, including Contents navigation and replacement numbering.
Physical iPhone checks remain open under #164.

## 18 December 2026 — Verify placement on the physical iPhone

> ok iphoneis connected

> Unlocked and ready

Two authentication attempts ended before testing. Monoleaf QA build 232 then passed all three iPhone 12 mini checks.
The screenshots show inline heading styles and left-aligned numbers. The sixth decimal preview label uses an ellipsis.
Both physical devices passed the placement checks. App Review remains on hold.

## 19 December 2026 — Signed Mac build for local use

> ok what's next?

> are we ready to submit?

> is there a buid on that I can use on this mac to try?

> no need, just get me a regular signe dbuild I can put into APplication snad use

Prepared the regular Developer ID build 235 from 08d9784. Verified the archive, ZIP and extracted app.
The extracted app passed the Mac review. The installed copy remains unchanged. No notarization or submission occurred.

## 19 December 2026 — Shared Monoleaf release version

> confused a bit though: you decided to create a 1.1.1-225 build and a 1.1.0-235 build? Shouldnt' all apps follow the smae numbering scheme? I know hta twe did 1.1.1-225 which had hte open in MOnoleaf fixes for ipads & iphones but I would have thought we would then want to continue to build on that to add the new numbering feature? So I would have expected 1.1.1-235 instead. We should be consistent in numbering right?

> yes, do that.

The Mac target retained the earlier version after the mobile patch. All products now inherit 1.1.1 build 235.
The build checks reject conflicting settings before signing. App Review remains on hold.

## 19 December 2026 — Reading Library after an update

> Interesting. When I open the new Monoleaf, it claims no reading dat is avalble. Does every update lose prior reading data?

When both storage folders exist, Monoleaf protects both and refuses to open either one.
The library now explains the conflict. It shows an empty result only after a successful query.
Synthetic tests cover both the error and recovery. No automatic merge or deletion was added.

## 20 December 2026 — Document selection boundaries

> Ok. Good. That seems to work very well. One final bug: when I select text, I see that the gutters and sides are also getting selected. Shouldn't only the visible document frame content be selected? See ~/Pictures/monoleaf-select.png for what I mean.

Reproduced the issue in Mac WebKit using synthetic paragraphs and a list.
The screen layout now confines selection to the document content. Generated labels and controls stay outside native selection.
Verified both reading layouts, copy and annotations. All Monoleaf products use 1.1.1 build 236.

## 20 December 2026 — Monoleaf 1.1.1 submission

> looks great. go ahead nad submit to the app store.

Submitted build 236 for macOS and iOS, including iPadOS. Apple listed both submissions as Waiting for Review.
Both use manual release. Xcode Organizer validated the mobile build after the upload reported an analyzer warning.

## 20 December 2026 — Separate Outcrop website

> great. now, we have this outcrop website under the src/web folder which has so far been tied to the apple device apps we have been production. I think it is time to separate that website out and make it its own standalone repository. I have created a new repositroy fro this with its own instructions. Update this repo so that the website is now under ~/Work/pvk2007/website/ with the source fro the website placed under ~/Work/pvk2007/website/src/web/. Write a note in that repository about what the website does etc which I can use to set that repository up and integrate the website code in. Update this repository to no longer build or include the website code.

Moved the site to the website repository in local commit 527edde. WEBSITE_HANDOFF.md covers setup and integration.
A clean clone produced the same output apart from footer build metadata.
Removed website operations from Rapid and verified the active tests and unsigned Mac and mobile builds.
The move left hosting and app support URLs unchanged.

## 21 December 2026 — Monoleaf 1.1.1 release

> the 1.1.1 build 236 version of Monoleaf app is now live on the app store. You can close the tracking issue.

Closed issue #168 as completed and linked the submission and test records.
Recorded the owner confirmation and Apple's public version in specs/monoleaf.publication111.json.

## 22 December 2026 — Monoleaf comment attachment

> ouch. i found a new bug after this release when commenting on a file. The first comment attaches correctly. However, the second & subsequent comments are always marked unattached. So something is seriously wrong.

> The highlight is missing

Tracked #169 under #5. Reproduced missing highlights in formatted lists and false warnings for offscreen comments.
Aligned selection text and document indexing. Added recovery checks for older list comments.
The native Mac test verified three comments, reload, navigation and export locations on a synthetic file.
The owner’s file and mobile runtime remain unverified. No release or installation occurred.

## 23 December 2026 — Signed Mac test build

> is there a signed build I can test on my mac?

The installed build 236 predates the comment fix. Prepared Monoleaf 1.1.1 build 237 in an isolated checkout.
Verified the Outcrop signature, ZIP, debug symbols and extracted app's Mac review for #169.
The test copy shares the installed app's reading data. No installation, notarization or upload occurred.

## 24 December 2026 — Monoleaf 1.1.2 preparation

> everything works. can you start preparing the update for the app store please?

Recorded Mac test acceptance and opened #170 under #8. Set version 1.1.2 build 238 across platforms.
Updated both listing drafts and reviewer instructions. Verified repository checks and unsigned builds before signing.
Prepared local Mac and universal iOS archives and signed exports from clean commit 23f8b91.
Verified that both exports contain the renderer scripts tested in build 237. Mac comment checks passed.
Start selection failed once and passed twice. Xcode needs newer components for mobile tests.
Recorded the remaining checks in specs/monoleaf.candidate238.json. Nothing was uploaded or submitted to Apple.

> done with xcode.

Verified Xcode setup. The signed Mac archive passed its third consecutive lifecycle rerun.
Three standard annotation tests and a separate formatted list test passed on both mobile simulators.
Checked the screenshots after relaunch and verified the original signed package checksums.

> yes go ahead.

The owner approved the Mac and universal iOS uploads for validation and TestFlight.
Verified the package checksums, signatures, provisioning and source before upload.
Apple rejected the first Mac package because some files were readable only by root.
Xcode used standard file permissions on the retry from the same archive. Both uploads succeeded.
App Store Connect showed Monoleaf 1.1.2 build 238 processing on both platforms.
Apple then marked both uploads Complete. TestFlight showed Ready to Submit on both platforms.
Neither build had testers assigned. No tester invitations, review submissions or releases occurred.

> submit for review since these are just small bug fixes

Submitted Monoleaf 1.1.2 build 238 for Mac, iPhone and iPad without a separate TestFlight round.
Both versions retain the existing screenshots and use the new release notes and review steps.
App Store Connect confirmed one item per platform. Both show Waiting for Review and require manual release.

## 29 December 2026

> The "recent" history is full but the "workspaces" drop down shows nothing.

Reproduced the empty workspace list when one folder referred to a document outside that folder.
Kept the folder and its settings. Added tests for a new process, malformed records and Reading Library pages.

Verified the signed Mac test build 239 after extracting its ZIP. The installed app remains unchanged.

> so each app would have marketing/<app name>/ folder with its materials.

Prepared the Monoleaf launch kit under `marketing/monoleaf/`. The videos use original music, synthetic narration and example screenshots.
The Product Hunt listing and social posts remain drafts.

> looks good. can you submit the mac, iphoen & ipad updates to the app store please? given that this is broken in mac, it probably is broken on iphoen and ipad too.

Prepared Monoleaf 1.1.3 build 240 from d28bd2f for macOS and universal iOS. Verified both signed archives and local exports.
Xcode confirmed both uploads. App Store Connect showed both builds processing. The two drafts use manual release.

> can you submit the mac built for review

Submitted Monoleaf 1.1.3 build 240 for Mac on 31 December 2026. Apple confirmed Waiting for Review.
The iPhone and iPad version submitted on 29 December showed Ready for Distribution. Mac release remains manual.
