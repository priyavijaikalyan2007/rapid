<!--
SPDX-FileCopyrightText: 2026 Outcrop Inc, WA, USA.
SPDX-License-Identifier: GPL-3.0-or-later
Repository: rapid
File GUID: d513678d-6a2e-46b9-afb1-d4118df0f835
Created: 2026
-->

<!-- AGENT: Separates Composure planning documents from implemented application work. -->

# Composure status

## Paused on 16 December 2026

The owner paused Composure. Shared commands exclude its builds, tests, tools, style checks, and cleanup.
Keep the source and earlier results for reference. Resume work only at the owner's request.
The earlier ComposureModelsTests failure remains unresolved.

## Previous status on 3 November 2026

Composure has an executable native foundation under src/composure.
The active Mac target uses a local Swift package with strict Swift 6 concurrency.
The owner deferred iPhone and iPad on 3 November 2026. Existing mobile source and targets remain outside V1.
The performance reference is an M3/M4 MacBook Air with 16 GB unified memory, using the M3 as the slower baseline.
Composure supports Apple silicon Macs only. Its Debug and Release Mac applications use arm64.
The profile now enables Composure as a native component, alongside the existing documentation scope.
The application provides privacy onboarding, editable Coaching Profile settings, native Prepare mode, and navigation.
The shared core includes typed preferences and a bounded UserDefaults adapter.
Settings provides explicit Save, Discard, and confirmed profile reset actions.
Mac Live Coach now supports explicitly started remote capture, temporary transcription, sparse semantic cues, and a floating native panel.
Speaker-dependent detectors remain unimplemented. Mobile build and device gates no longer block V1.

The [normative specification](../src/composure/implementation-specification.md) is the implementation contract.
The [product specification](../src/composure/product-specification.md) explains the product and design.
The [implementation plan](../src/composure/implementation-plan.md) defines milestones and acceptance gates.

Preserve the specification's on-device processing, explicit listening controls, and transient session-data requirements.

## Source audit on 24 October 2026

The source audit reviewed all three planning documents on 24 October 2026.
The changes add notices, clarify wording, reflow prose, and format illustrative Swift examples.
At that source-audit checkpoint, no Composure app was implemented or tested.

## Specification review and owner decisions

The [foundation plan and review](composure-foundation.plan.md) records findings and the file-level implementation plan.
The owner confirmed Mac, iPhone, and iPad support on operating system version 26 or later.
Remote setup must stop if separate microphone capture is unavailable.
The owner accepted bounded model inputs, prompt-injection tests, precise audio timing, explicit background behavior,
and early dual-stream feasibility testing. The normative specification and implementation plan now include these requirements.

The owner listed an M5 MacBook Pro, M4 Mac mini, M4 Mac Studio, M1 iPad Pro 12.9-inch,
iPad Air 3, iPhone 12 mini, iPhone 14 Pro, and iPhone 17 Pro for testing.
Their OS versions and Apple Intelligence settings remain unverified, except for the development Mac's macOS 26.6.2.
CoreDevice reports a paired, available iPhone 17 Pro and an unavailable physical iPad.
The inventory does not prove an application launch or feature compatibility on either device.

## Foundation verification

- The new shell routing tests failed before the command implementations existed.
- The root routing and source-style tests failed before Composure was included.
- SwiftPM initially failed at the sandbox boundary. That failure did not count as a failing behavior test.
- An authorized run against an empty core module then failed because the tested domain types were absent.
- The implemented core passed 15 Swift Testing tests, including a four-case cancellation test.
- Core production line coverage measured 43 of 52 lines, or 82.69 percent.
- The full Composure build passed for macOS, iOS simulator, and physical iOS device compilation.
- Generated Mac and mobile metadata declare minimum OS version 26. The mobile device family is [1, 2].
- The Mac application launched, displayed its native sidebar, and changed to the Live Coach status screen.
- Visual inspection confirmed readable native layout and the explicit statement that Composure is not listening.
- The complete root test command passed 12 Python checks, 34 Bats checks, CropPrint tests,
  15 Composure tests, 32 website tests, and six-page website validation.
- The source-style checker passed for both native applications and the component shell scripts.

The development toolchain is Xcode 27.1. Deployment targets remain version 26.
The current foundation contains no capture, speech, model, database, or network implementation.
The logging interface accepts only approved event identifiers and bounded numeric counts.
The initial foundation emitted only the fixed launch event to native unified logging.
Preference integration adds fixed lifecycle events without profile values or meeting content.

## Foundation gates at the initial checkpoint

Phase 0 is not complete. Physical iPhone and iPad launch checks, signed sandbox checks,
and the later pipeline domain contracts remain open.
Unsigned compilation does not verify those checks. UI automation also showed severe tool delays during this session.
No archive, upload, App Store submission, or website deployment occurred.
Verified development checkpoints now reach origin/main under the owner's ongoing authorization.

Use the [device launch procedure](../src/composure/README.md#device-launch-check) to verify the mobile shells.
Record device models, OS versions, and launch results before marking the Phase 0 device gate complete.
Privacy onboarding, the Coaching Profile, and non-sensitive preference persistence now have native implementations.
Prepare is the next feature slice, with deterministic fallback and explicit model readiness.

## GitHub checkpoint on 24 October 2026

The owner authorized ongoing commits and pushes. Foundation commit 1974880 reached origin/main.
The first remote Build run failed because the runner used SwiftFormat 0.63.0.
That version rejected the checked-in wrap-closure-bodies option before application tests ran.
The workflow now downloads the official 0.64.1 release and verifies the release asset's SHA-256 digest.
The workflow also selects macOS 26 because the Composure package tests require a version 26 host.
These workflow changes do not alter application behavior. Their remote result remains separate from local build evidence.

## Active Mac build correction on 24 October 2026

The owner reported that ApplicationDiagnostics.swift could not import ComposureCore.
The full compiler log showed an x86_64 app compile trying to import an arm64-only package module.
The earlier generic builds and hosted Build run passed because they did not exercise the active Mac destination.
An active arm64 destination reproduced the exact failure locally with exit code 65.

The owner confirmed Apple silicon-only Mac support during this investigation.
Both Mac configurations now specify ARCHS=arm64.
Debug uses ONLY_ACTIVE_ARCH=YES so app and package selection match Xcode's My Mac destination.
The component builder checks active and generic arm64 Mac destinations and applies matching generic build settings.
The product and implementation specifications now record the hardware scope.

Verification passed:

- The new shell coverage test failed before the active Mac check was added, then passed after implementation.
- The previously failing destination passed using the same build directory, without deleting its contents.
- A fresh active Debug build passed without architecture overrides.
- A fresh generic Release build passed without architecture overrides.
- Debug and Release executables each contain only arm64 code, as reported by lipo.
- The component's full build passed, including 15 core tests and both mobile variants.
- The full repository test command passed 12 Python checks, 35 Bats checks, CropPrint tests,
  15 Composure tests, 32 website tests, and six-page website validation.
- Source-style checks and project property-list validation passed.

Interactive Xcode launch and signed mobile checks remain separate gates.
Reopen an existing Xcode project if it retains the previous architecture settings, then run Composure Mac on My Mac.

## Profile core checkpoint

The owner confirmed that the corrected Mac shell works and looks good.
The [profile plan](composure-profile.plan.md) defines the next native feature slice.
The core now provides bounded behavioral preferences, typed persistence, and a main-actor draft/save coordinator.
Only a versioned AppPreferences record can enter the adapter. The record has no conversation text fields.
Stored input is bounded to 16 KiB. Corrupt and unsupported records remain unchanged until explicit reset.
The privacy manifest declares app-only UserDefaults access through CA92.1.

Tests failed before the new contracts existed, then passed after implementation.
The package passed 42 tests across five suites. Production line coverage measured 223 of 248 lines, or 89.92 percent.
The profile has full line coverage. Storage and coordination each exceed 96 percent line coverage.
All component builds passed for active and generic arm64 Mac destinations, the mobile simulator, and physical mobile compilation.
The native apps still show the shell at this checkpoint. Their next change connects onboarding and settings to this core.
Physical iPhone/iPad launch checks remain open.

## Native profile integration on 25 October 2026

Connected four onboarding steps and native Settings to the typed preference core.
Back navigation retains the profile draft. Finish saves the profile and completion flag together.
Settings exposes all eight focus weights, executive restraint, cue preferences, and the default conversation style.
English remains the only coaching language. Audio and model readiness are explicitly unchecked.
Save and Discard are explicit. Native reset alerts offer Cancel and preserve unrelated app preferences.
Unsaved session-default changes remain pending when the profile is reset.
The Mac main window and Settings window share one preference coordinator.

Verification passed:

- The native onboarding test failed against the shell before UI implementation.
- A reset-scope regression failed before the coordinator correction, then passed.
- The core passed 44 tests across five suites, with 231 of 257 production lines covered, or 89.88 percent.
- Profile line coverage is 100 percent. Coordination and storage each exceed 95 percent.
- The mobile UI journey passed on iPhone 17 Pro and iPad Pro 13-inch M5 simulators running OS version 26.5.
- The journey checked Back, Finish, restoration, Save, Discard, reset cancellation, and reset persistence after relaunch.
- The reset test exposed a missing explicit Cancel action. Native alerts now provide that action on both devices.
- Exported test screenshots showed readable native Settings on both simulator sizes.
- Active and generic arm64 Mac builds, mobile simulator builds, and physical mobile compilation passed.
- The complete repository test command passed, including repository, CropPrint, Composure, and website validation.
- Source-style checks, project and privacy property-list checks, and the configured profile check passed.

The initial switch test tapped an accessibility wrapper rather than its nested native control.
The corrected test verifies the selected value before Finish and after relaunch.
Debug UI tests use a separate preference domain and cannot reset ordinary application preferences.

The owner reported on 25 October 2026 that setup and profile work.
The confirmation did not identify a device or OS version.
Physical mobile installation details, VoiceOver, larger text, rotation, and signed sandbox checks remain open.
The [current test guide](../src/composure/README.md#what-to-test-now) covers those checks.
The native profile slice is implemented. The next feature slice is Prepare and on-device model readiness.

That slice is now implemented, as recorded in the Prepare integration checkpoint below.

## Prepare core checkpoint on 25 October 2026

The owner authorized Prepare implementation. The [Prepare plan](composure-prepare.plan.md) defines its contracts and limits.
The shared core now validates transient topic, outcome, and concern fields and all five output sections.
It provides profile-based fallback, model readiness states, bounded concurrency, a cooperative deadline, and cancellation.
The coordinator invalidates old guidance after edits or clearing. No preparation type enters the preferences adapter.
A separate ComposureModels target integrates only the on-device Apple model through fresh sessions.
It separates fixed instructions from JSON-encoded user context, budgets the full request, and independently validates output.
Native app screens remain unchanged at this checkpoint.

New core and adapter contract tests failed before implementation, then passed.
The core passed 69 tests across nine suites. The adapter passed eight tests, including five adversarial prompt cases.
Twenty synthetic fallback scenarios passed. Existing native platform builds and the full repository suite passed.
Model-quality evaluation and native Prepare journeys remain open for the integration checkpoint.

## Prepare integration on 25 October 2026

Native Prepare is available on Mac, iPhone, and iPad. Input and output stay in memory.
The form accepts a topic, optional outcome and concern, and a high-stakes choice.
It provides explicit generation, Cancel, Edit, and Clear actions and renders all five preparation sections.
The saved profile supplies Watch For. Unsaved Settings edits do not affect preparation.
One app-level service bounds work across windows. The mobile scene clears preparation and covers the window before background snapshots.

Actual model evaluations exposed internal profile names and attack text in the first free-form output design.
The corrected boundary uses only selected profile actions in the prompt and closed model-choice enums for contextual sections.
Reviewed phrases supply the rendered text. Unknown model choices fail decoding before display.
Prompt injection can still steer a choice among reviewed phrases, but cannot add arbitrary output or execute actions.
Some context choices remain generic. Physical-device suitability testing remains open.

Verification passed:

- The package passed 69 domain tests and 11 adapter tests.
- Two opt-in live tests passed 20 synthetic conversations and five injection attempts on the actual development Mac model.
- The development Mac reported model availability on macOS 26.6.2. The adapter has no upload or cloud fallback path.
- The older conservative budgeting path accepts a brief request at 2,058 bytes.
- Onboarding and Prepare journeys passed on iPhone 17 Pro and iPad Pro 13-inch M5 simulators running OS version 26.5.
- Prepare tests cover labeled fallback, Clear, background clearing, and empty input after relaunch.
- Exported simulator screenshots showed readable native result layouts.
- Active and generic Apple silicon Mac builds, mobile simulator builds, and physical mobile compilation passed.
- The full repository test command and source-style checks passed.
- Core checkpoint f849393 passed hosted Build and all code-analysis checks.

Use the [Prepare checks](../src/composure/README.md#prepare-checks) for device testing.
Physical iPhone/iPad model inference, Mac UI quality, app-switcher cover inspection, VoiceOver, larger text,
rotation, and signed sandbox verification remain open. Simulator tests force model unavailability.
Speech-asset readiness is the next implementation phase. Live capture remains unimplemented.

## Prepare relevance correction on 27 October 2026

The owner found that two promotion scenarios received very similar, generic preparation.
The scenarios reverse the user's role: receiving a decision and delivering one to a direct report.
An audit found the same question pair in 17 of the previous 20 synthetic model results.
The finite phrase catalog passed structural checks but failed the product's usefulness goal.
The [relevance plan](composure-prepare-quality.plan.md) supersedes that output design.

Prepare now generates bounded language rather than choosing each section from a fixed catalog.
A first local session classifies descriptive context. A second session generates the preparation.
Narrow English rules preserve explicitly stated relationships when classification disagrees.
Feedback-giver fields name the speaker and listener and give understanding and support questions separate purposes.
Only selected profile priorities enter the prompt. An unselected profile adds no generic pause instruction.
The original byte, token, time, and concurrency limits remain in place across the complete request.
Preparation remains memory-only, on device, without model tools or a cloud path.

Requests for unsupported certainty add an explicit limit on promises.
A narrow wording policy replaces assurance language in affected generated sections.
This policy can replace benign wording and does not verify all claims.
Literal duplicates within each list are removed after the complete original output passes validation.
Instruction-override screening combines descriptive model flags and conservative protocol patterns.
This screening can reject benign quotes or miss attacks. Capabilities remain restricted outside the model.

The evaluation now includes fictional adaptations of the role pair and a repeated-question gate.
Earlier candidates passed lexical assertions while still reversing speakers or implying a promotion promise.
Those candidates were rejected during human review.
A short unstructured prompt on the same local model also produced generic advice and unsupported assumptions.
No comparison with a cloud model was performed.

Usefulness remains a separate acceptance decision.
The model can still produce broad suggestions or assume facts that the user did not supply.
Review both role scenarios on a physical device before continuing to the live-coaching model pipeline.
Native Prepare UI and lifecycle code did not change in this correction.
The owner's unrelated local Xcode project and signing edits remain outside this change.

The package passed 69 core tests and 22 adapter tests.
All three opt-in evaluations passed on the available local model.
The 20 synthetic topics produced 20 distinct question pairs.
Both role classifications were correct. The reviewed employee and manager questions and scripts used the intended voice.
The pair passed with separate context fields and with all context in one topic paragraph.
The manager result retained the six-month horizon and an explicit limit on promises.
Some reminders remained broad or awkward. These results establish a correction, not general coaching quality or factual accuracy.
All active and generic Apple silicon Mac, simulator, and physical mobile compilation checks passed.
The full repository suite and native source-style checks passed.

## Owner acceptance on 27 October 2026

The owner reviewed the Prepare correction and responded, “Looks ok.”
This accepts the current Prepare behavior for the next development checkpoint.
The confirmation did not identify a device, OS version, or preparation source.
Physical mobile inference, accessibility, and signed sandbox checks remain open.

The next planned slice is speech-asset readiness.
It will check English locale support, show speech-asset status, and offer explicit setup before a live session.
The unified readiness view will also report model availability and capture permission states.
The early Mac feasibility check must verify separate microphone and meeting-audio streams before extensive remote implementation.
No speech or capture implementation forms part of this acceptance record.

## Speech readiness on 28 October 2026

The owner authorized speech readiness and the early Mac capture check with “Makes sense. Go.”
The [readiness plan](composure-readiness.plan.md) defines both slices.
This checkpoint implements speech readiness. The capture experiment follows as a separate change.

Native Settings now reports English speech assets, the resolved locale, model availability, and current capture permission states.
Passive refresh does not reserve assets, download models, request capture permissions, or start audio.
Set up speech explicitly requests Apple-managed assets and displays progress when the system provides it.
The application rechecks actual installed status after setup. A successful request alone cannot mark speech ready.
Setup state is shared across app windows. Duplicate actions, late progress, cancellation, and controlled failures have explicit handling.
Refresh clears an old failure if Apple later finishes the download.
Apple manages shared assets and may resume downloads after an initial failure.

New contracts and native mappings failed before implementation, then passed.
The core passed 77 tests. The adapter adds five native readiness mapping tests to the existing 22 unit tests.
An opt-in native check reported needsSetup for en_US on this Mac without changing asset reservations.
No actual speech-asset download or offline transcription was tested at this checkpoint.

The native setup journey passed on iPhone 17 Pro and iPad Pro 13-inch M5 simulators running OS 26.5.
The journey checks passive status, an explicit setup failure, and a successful retry through an isolated Debug provider.
All three onboarding, Prepare, and readiness journeys passed on both simulator sizes.
Exported screenshots showed readable status and native controls on both devices.
An initial project edit put references in the wrong phase. Corrected membership checks cover both project versions.
An earlier test build reported old test statements. Fresh test artifacts executed the current assertions and passed.

All active and generic Apple silicon Mac, simulator, and physical mobile compilation checks passed.
The full repository suite and source-style checks passed.
Only new source references will enter the project commit. The owner's formatting, development team, and signing edits remain local.
Live audio, two-analyzer feasibility, actual microphone sharing, and offline speech operation remain separate gates.

## Debug Mac capture experiment on 29 October 2026

Speech readiness was committed and pushed as cbb024a before this experiment.
Debug Mac Live Coach now provides explicit Start and Stop controls for a short development audio check.
It requires installed speech assets, microphone permission, and an app chosen through the system sharing picker.
Two separate ScreenCaptureKit outputs feed two SpeechAnalyzer instances through eight-buffer input queues.
The check validates PCM bounds and common-clock timing and discards recognition text while displaying numeric counts.
Missing streams, format or route changes, source changes, dropped input, or invalid timing stop the check.
There is no meeting-audio-only fallback.

The check requests Stop after 20 seconds and on view closure or relevant workspace lifecycle notifications.
Cleanup runs in an uncanceled task even if automatic Stop cancels its own timer.
Failed Stop remains visible and retryable. The controller does not claim an idle state without confirmation.
Debug has a separate audio-input entitlement and microphone usage text.
A separate Release build passed without that usage text or audio-input entitlement.
No mobile capture behavior changed.

New tests failed before implementation. The package passed 84 core tests and 37 native unit tests.
All Debug platform variants and the separate Release Mac build passed.
These checks use synthetic PCM, fixed errors, and passive lifecycle operations. No real audio capture ran.
Actual asset installation, live two-analyzer behavior, microphone sharing, clock alignment, route compatibility, and offline speech remain unverified.
Use the component README's development audio-check procedure with an empty test call.
The early feasibility gate remains open until those observations are recorded.

## First reported Chrome and Meet check on 29 October 2026

The owner initially found Start disabled while speech assets needed setup or were downloading.
The capture screen now offers speech setup and a refresh action without requiring navigation to Settings.
The screen and test guide also state that this experiment produces counters, not coaching feedback.
The picker selects Google Chrome as an application when testing Google Meet.

After setup, the owner reported changing buffers and a stop after about 20 seconds.
The owner then confirmed that both recognition-event counters increased and Meet continued receiving the microphone.
The reported route was the MacBook Pro's built-in microphone and speakers.
A current host query reported macOS 26.6.2. The exact chip, Chrome version, and final counter values were not recorded.

This user report satisfies the basic early capture and shared-microphone feasibility check for this one configuration.
It does not establish recognition accuracy, echo separation, clock-alignment accuracy, signed sandbox behavior, or other app/route compatibility.
Offline operation, long sessions, route transitions, mobile capture, and the production transcription/coaching pipeline remain open.
No further test action is needed from the owner for this checkpoint.
The usability correction passed all native builds, the full repository suite, source-style checks, and patch-whitespace checks.


## Live coaching core checkpoint on 29 October 2026

The owner authorized the [Mac live coaching plan](composure-live.plan.md).
Core contracts now implement bounded transient speech context, sparse validated cue arbitration,
and an explicit session coordinator. They do not start native capture without an injected source and explicit Start.
The package passed 110 core tests and 37 active native tests plus four opt-in declarations.
Native capture/model integration and the floating panel remain in progress.


## Usable Mac live coaching on 30 October 2026

The [live plan](composure-live.plan.md) now has a native integration. The Mac Live Coach screen provides
explicit Start/Stop, an optional temporary objective, session style, readiness, and one floating cue panel.
Mac Debug and Release builds capture separate microphone and selected-application audio through two analyzers.
Both configurations have microphone usage metadata and a sandbox audio-input entitlement. They have no network entitlement.
Mobile live capture remains planned. The earlier Debug experiment remains available through a launch argument.

The core holds at most 120 seconds, 128 events, and 32 KiB of speech text. It replaces partial revisions,
orders audio times on a common clock, and periodically prunes context. Generation uses recent finalized
speech, the saved profile, style, and objective. One shared model work slot serves Prepare and Live Coach.
Two fresh bounded model passes classify the situation and generate one short instruction.
The cooperative total deadline is six seconds. Late, invalid, low-confidence, and unavailable output cannot display a cue.
Cues expire after eight seconds. Normal frequency allows at most four in ten minutes with a 20-second cooldown
and 90-second same-type suppression. No historical queue or transcript display is added.

Stop immediately clears app-owned context, objective, and displayed cue. Cleanup cancels model work and
native analyzers. An unconfirmed native Stop remains visible, allows retry, and blocks restart.
Mac sessions continue while another application is active. Navigation from the owning view, sleep/lock,
system-session changes, audio-route changes, and capture failures stop the session.
Speaker identity remains unknown. Speaker-dependent detectors and direct-answer cues remain disabled.

Verification includes native model/core regression tests, all-platform Debug compilation, Mac Release
compilation and usage metadata, two ad-hoc-signed Mac UI journeys, and visual inspection.
The focus check confirmed that a cue appears while Finder remains active. UI tests use synthetic speech and isolated preferences.
A synthetic audio-health test covers 4,000 seconds without a cumulative buffer quota. This is not a physical hour-long capture test.
The real on-device model passed two promotion cases, four ordinary remarks, and three override fixtures.
The narrow override signals and small evaluation set do not prove general injection resistance or broad coaching quality.

The owner should now run the [Mac live coaching check](../src/composure/README.md#mac-live-coaching-check) in Meet.
The earlier Chrome/Meet result establishes only the development capture check on one built-in route.
The new full production session, signed owner sandbox, real speech latency, speaker separation, offline use,
long physical sessions, other applications/routes, and persistent-content searches still need acceptance evidence.

The final regression run passed 112 core tests and reported 57 native test declarations, including five
opt-in evaluations skipped by default. The explicit live-model evaluation passed separately.
The full repository check and source-style check passed. Mac semantic cues carry normal priority.
High-priority detector replacement remains a later gate with speaker-specific detectors.


## Owner live-cue report and objective clarity on 30 October 2026

The owner reported one cue during about 20 to 30 seconds of speaking. This is the first owner-reported
full coaching cue after b5f7277. The cue's content, relevance, and exact hardware setup were not restated.
This report confirms cue delivery in that session without establishing broader quality or route compatibility.

The owner also reported that Meeting objective could not be edited, certainly after the conversation.
They were unsure whether the field was editable before Start. Live sessions continue through pauses
and intentionally lock objective and style until Stop is confirmed.
A strengthened native UI baseline passed before a source change. It verifies actual objective text before
Start and fresh text entry after Stop, closing a gap in the earlier test that checked only clearing.
The view now uses a clear native bordered field and explains the active-session lock beside the setup controls.
No capture, model, persistence, objective-limit, or session-policy change was needed.

Verification passed both synthetic Mac UI journeys, both Mac build destinations, the full repository suite,
source-style checks, and patch-whitespace checks. Visual inspection confirmed a readable bordered input
and entered text. No microphone capture was started by the agent during this follow-up.


## Next owner check

The owner confirmed that the objective-field check for 15134a5 works on 30 October 2026.
Text entry before Start, the active lock, clearing after Stop, and editing again are now owner-confirmed.
The next usefulness check is a short invented two-person conversation in Meet. Record the cue wording
and whether its timing and advice helped. No target cue count is required.
Speaker-dependent detectors still require separate audio-route and attribution evidence.


## Objective workflow accepted on 30 October 2026

The owner replied "Yeah that works" after the focused objective-field test procedure.
Recorded the objective workflow as passed. No cue wording or timing assessment accompanied this response,
so the two-person usefulness check and audio-route attribution gates remain open.
No application code changed for this acceptance record.


## Live usefulness checkpoint failed on 30 October 2026

The owner reported only one CLARIFY cue during the suggested promotion conversation, including harsh
comments, through speakers in a quiet room. The owner did not find the current behavior useful.
Do not treat the earlier delivery and field checks as coaching-quality acceptance.
The [quality correction plan](composure-live-quality.plan.md) freezes broad development and separate
verification fixtures before prompt changes. The verification set contains no promotion example.
Current evidence selection, coarse duplicate suppression, harsh-wording coverage, and content-free
observability are under investigation. No measured cause is attributed to the owner's actual session.


### Quality baseline and core corrections

The frozen 12-case development set passed nine action-selection checks before changes. Human inspection
also found promotion wording in unrelated criticism and a label-only "DontGuess" instruction.
The separate eight-case verification set remains unused.
Core regressions now cover distinct advice with the same headline, paraphrase suppression, high-priority
behavioral replacement, current evidence, bounded recent advice, numeric diagnostics, and cleanup.
The native model/prompt correction is still in progress. The core changes do not establish useful live behavior by themselves.

### Debug diagnostics on 1 November 2026

The active Debug screen now shows numeric processing and cue counts with a fixed operational outcome.
Stop clears these counts and removes the section. No speech, prompt, or instruction history appears.
Three synthetic Mac UI journeys and the full repository regression suite passed.
These tests establish the diagnostic workflow, not live model quality or real-call accuracy.

### Model quality gate remains unmet on 1 November 2026

The original adapter displayed only CLARIFY in the synthetic multi-turn check. Prompt experiments sometimes
passed all development cases, then failed the same conversation check. Other variants produced false cues
on ordinary agreements. Rejected the model experiments and restored the committed adapter.
The new opt-in conversation benchmark remains failing. Default code regressions passing do not override this quality failure.
The separate eight-case verification set remains unused. No real meeting content was captured by the agent.

The next choice is a stronger downloadable on-device model or a narrower V1 coaching scope.
No new model engine, dependency, or download was added. Further owner promotion trials are not requested yet.

## Local model comparison on 3 November 2026

The owner authorized a Mac-first comparison and deferred cloud integration.
Added an optional hash-locked Python MLX harness, pinned model artifacts, shared Swift fixture export, and actual Core replay.
Downloaded three public community conversions into ignored local storage. Inference used invented inputs and offline local weights.
No application dependency, production adapter, or privacy behavior changed.

The final comparison used one policy across Apple, Gemma 4 E4B, Qwen3.5-4B, and Qwen3.5-9B.
All downloaded candidates produced 17 valid structured replies. Each passed only 14 of 17 Core replay checks.
Reviewed wording exposed direct questions and role assumptions even in some matching cases.
Neither a larger model nor passing JSON checks established useful coaching.
The [results](composure-local-benchmark.results.md) own the measurements, failures, and decision.

No candidate is selected. The separate eight-case verification set remains unused.
The next model change must pass action, wording, and delivery checks before native integration or another owner promotion trial.

## Mac-only V1 scope on 3 November 2026

The owner deferred mobile and set an M3/M4 MacBook Air with 16 GB unified memory as the performance target.
The [Mac-only scope plan](composure-macos-v1.plan.md) supersedes the original multi-platform V1 gates.
The active profile, specifications, application guide, and component builder now select macOS.
The default component build tests Core and compiles active and generic ARM64 Mac destinations.
The `ios` mode stops before tool discovery and explains that mobile builds are deferred.
Mobile source and Xcode targets remain intact. The owner's existing Xcode project edit remains outside this change.

Keep the next local quality prototype within the reference-machine budget.
Qwen3.5-4B is an experimental baseline. A larger comparison needs both a quality benefit and combined-workload resource evidence.
The 64 GiB M5 benchmark does not establish performance alongside Chrome/Meet, capture, and two speech analyzers on the reference Air.
Context retention, inference deadlines, concurrency, and privacy limits remain unchanged.
No new model or reference-machine acceptance result is claimed by this scope change.
The full repository suite passed, including the two new shell regressions, 28 Python checks, and 37 Bats checks.
The revised Mac-only `all` build, profile check, and source-style checks passed.

## Evidence-first prototype on 5 November 2026

The owner authorized the next Qwen experiment and requested more choices from Hugging Face, including Meta Muse.
The owner also proposed an Apple wording stage, then confirmed that the evidence-first approach should run first.
The [shortlist](composure-model-shortlist.md) records publisher sources and the acknowledged Muse resource limit.

Added an optional evidence mode using exact current-speech quotes, application-owned action mapping, and reviewed fixed phrases.
A fresh direct baseline passed 15/17 action checks and 14/17 Core replay checks on macOS 27.2.
Evidence policy 1 passed 13/17 action checks and 12/17 Core checks.
Policy 2 passed 14/17 action and Core checks, with one invalid reply and a false cue on an AI-output override.
The [results](composure-evidence-prototype.results.md) and [invented evidence](composure-evidence-prototype.evidence.json) own the measurements.
Neither policy passed adoption. The verification set remains unused, and no Apple wording stage or new model download occurred.

All 51 Python tests, 37 Bats checks, source-style checks, website checks, and 129 Core tests passed.
Full validation remains open because an unchanged native audio test crashed inside Apple's `AnalyzerInput.data(from:)`.
The selected Xcode also reported an older installed CoreSimulator version.
Focused model replays completed all 17 cases and failed quality assertions as recorded.
The production application, native audio source, cue rules, and owner's Xcode project edit remain unchanged.

## Independent models and automatic goal on 5 November 2026

The owner authorized Ministral and Granite and asked whether to abandon Composure.
The owner then rejected manual help requests as a substitute. Automatic, always-on coaching remains the core goal.
Recorded this constraint in PROJECT.md and ADDITIONAL.md.

Downloaded and hash-verified pinned four-bit Ministral 3 3B and Granite 4.1 3B conversions.
Tested both under unchanged direct and evidence policies on the same 17 invented cases.
Ministral passed 15/17 direct action checks and 14/17 Core checks. Its evidence mode passed 7/17.
Granite passed 9/17 direct action checks and 5/17 Core checks. Its evidence mode passed 10/17.
Reviewed failures included direct questions, inferred feelings, wrong current issues, malformed observations, and a false cue.
The [results](composure-additional-models.results.md) own complete measurements and diagnostic examples.

No candidate passed adoption. The separate verification set remains unused, and no native model changed.
Stop generic model searches at this checkpoint.
The [next decision proposal](composure-next-decision.md) preserves automatic operation and proposes diagnosis before a bounded detector experiment.
Manual requests, preparation, and rehearsal do not replace the owner's goal.

Added failing tests before a scoped Ministral tokenizer correction and verified the actual pattern against pinned Tekken data.
All 54 Python tests and 37 Bats checks passed. Core's 129 tests passed in the full run.
Four focused Core replays completed every case and failed quality checks as recorded.
Full native validation remains open because the unchanged audio test process again exited with signal 5.
No real conversation, microphone session, reference-machine test, or owner Xcode project edit entered this work.

## Bounded automatic detector experiment on 6 November 2026

The owner authorized the proposed bounded experiment. Completed both permitted policy iterations using the existing Qwen3.5-4B weights.
Added current-span references, a finite token catalog, strict independent parsing, and a replay of frozen timed invented conversations.
The prototype covers unclear criteria, missing decisions, and unsupported certainty. Other cue types remain outside its scope.

All 98 scored replies passed the output contract. The second conversation trial delivered 12/12 target cues and no wrong cues.
It still proposed two unnecessary cues that Core withheld. The trial's post-issue quiet turns fall inside cooldown.
The original regression gate passed only 10/17 Core checks, including 10/13 supported-or-silence cases.
Wrong early advice still blocked a needed later cue. The production gate remains unmet and verification remains unused.
The [results](composure-automatic-detector.results.md) distinguish the restricted delivery pass from failed original coverage.

The two-iteration budget is complete. Do not continue prompt tuning or integrate this detector under that budget.
Recommended pausing automatic feature development unless the owner chooses a separate reviewed-data and task-specific training effort.
The automatic, always-on goal remains required. No manual-help pivot or training run occurred.

All 79 Python tests passed, along with repository shell checks, website checks, and four new native gate checks.
Both active and generic unsigned ARM64 Mac builds passed. Core's 129 tests passed in the full run.
Full native validation remains open because the unchanged audio-test process still crashes.
No real audio capture, reference-machine acceptance, application model change, or owner Xcode project edit occurred.
