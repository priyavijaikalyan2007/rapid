<!-- SPDX-FileCopyrightText: 2026 Outcrop Inc -->
<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- File GUID: eee189be-e777-44dc-93c8-47d7beb7ab94 -->
<!-- AGENT: Investigate the repeated installed-build settings reset report. -->

# Repeated settings reset investigation

The owner reports that settings still reset in installed build 187. The running executable is the installed
187 app without temporary/demo flags. Native CUA confirms that the selected font values survive a real
process quit/relaunch on Start. The report therefore remains open while document and multi-window paths
are checked. No personal document content or notes are needed for acceptance.

No pattern required - simple function/class suffices. Preserve the distinction between app defaults and
explicit per-file settings. Do not reset preferences, delete reading data, or overwrite the owner scheme edit.

1. Write failing native session contracts in ReviewSmoke.settingsPersistence for an existing Start session
   after another session changes defaults, passive Settings dismissal for an older document, and loading
   app defaults when the history store cannot initialize. Retain the current persistence/position checks.
2. ReaderSession exposes finishSettings() for dismissal only. Its showSettings observer reloads current app
   defaults for empty Start sessions before presentation. Open-document settings keep their explicit values.
3. ReaderSession.configureStore restores app defaults independently of history database initialization.
   ReaderSettings.Done calls finishSettings() and does not promote untouched settings to app defaults.
4. Verify through the real Mac process lifecycle using a synthetic isolated settings domain. Cover typography,
   line/character spacing, table appearance, palette and inspector choices. Retain mobile relaunch coverage.
5. Reopen the existing persistence bug, record exact evidence and limits, run component/style/repository checks,
   commit/push directly to main, and prepare a replacement local signed candidate only after verification.

Affected source: ReaderSession.swift, ReaderSession+Preferences.swift, ReaderSettings.swift, ReviewSmoke.swift,
native Settings acceptance tests as required, shared help if scope needs clarification, and application records.
User confirmation of the reset context is pending. Do not treat a passing Start-only case as acceptance of
all previously viewed document or multiple-window paths.

Separate-process acceptance uses Mac/ReviewSettingsRelaunchSmoke.swift, registered in the Mac target.
AppDelegate's existing smoke output route accepts write/verify modes plus a validated synthetic UUID.
A fresh process must read the entire preference object and file checkpoint written by the preceding process.
No owner preferences or notes enter these isolated domains. Do not add a synchronize call that could mask
a normal preference flush problem. Keep failure reports and synthetic stores for diagnosis.
