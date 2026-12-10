<!-- SPDX-FileCopyrightText: 2026 Outcrop Inc -->
<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- File GUID: 25c9b2f4-762e-4234-ab7a-e357e7ca67e6 -->
<!-- AGENT: Dependency and code-scanning remediation without release or account changes. -->

# Repository security remediation

The owner requests fixes for repository code-scanning, security and dependency alerts after Monoleaf preparation.
The live default-branch baseline is 37 dependency alerts, eight code-scanning alerts and zero open secret-scanning
alerts. Only alert metadata was retrieved. Raw secret values are outside this work. Current branches and paths
must be verified because one CodeQL location uses the earlier Monoleaf source path.

No pattern required - simple function/class suffices. Keep build tools and benchmark packages outside native
application runtimes. Preserve hashed Python pins. Use least-privilege workflow tokens. Publication, account
permissions, key rotation, default-branch merging and alert dismissal are separate from local source remediation.

## Files and interfaces

1. Update src/web/package.json and package-lock.json to patched compatible development dependencies.
   Run the official npm audit before and after, locked installs, website checks and lint.
2. Update scripts/composure_benchmark.requirements.txt with patched filelock and transformers wheels, preserving
   the locked closure and hash verification. Verify metadata/advisories, resolution, imports and synthetic benchmark
   unit tests. Do not download models, collect personal data or claim new reference-machine performance evidence.
3. Add explicit default contents: read permissions in .github/workflows/build.yml, app-store.yml and release.yml.
   Limit the release job's contents: write grant to its GitHub release publication. Add a repeatable repository test
   for workflow permission boundaries, using the existing test infrastructure.
4. Replace substring-only website delivery/discovery assertions in src/web/scripts/check-site.mjs and
   src/web/test/monoleaf-publication.test.mjs with parsed URL/CSP or exact structured records. Add adversarial
   regression cases in existing website tests and a small pure validation helper if needed.
5. Review src/monoleaf/renderer/src/sanitizer.mjs against CodeQL's old path. Remove incomplete regex-based HTML
   stripping in favor of the existing DOMPurify boundary if needed. Verify malicious nested/style payloads, valid
   diagram rendering, allowed local SVG references and all renderer regressions. Record a mitigated or stale finding
   accurately rather than treating every alert as an exploitable vulnerability.
6. Record baseline, fixed source, tests and limitations in specs/repository.security-remediation.json, status,
   CONVERSATION.md, CHANGELOG.md and agentknowledge/history.jsonl. Track epic > tasks in GitHub.
   Preserve owner-edited Xcode schemes. Commit and push each verified logical step.

## Validation and release boundaries

Use failing audit results and failing behavior/policy tests before implementation. Run appropriate unit, static,
build and packaging checks for each change. Build/sign updated Monoleaf artifacts again only if bundled runtime
source changes. Keep alerts pending on GitHub until a default-branch rescan verifies the fix. Do not claim that
branch commits cleared default-branch alerts. Prepare a concrete reviewable merge/rescan handoff if needed.
No website deployment, App Store upload/submission, or OS security setting changes are part of remediation.

Exact added test/helper paths: test/test_workflow_permissions.py validates explicit workflow token maps.
src/web/scripts/artifact-urls.mjs exports hasExactURL(text, expected) and cspAllows(headers, directive, source).
src/web/test/artifact-urls.test.mjs tests URL tokens and effective root CSP records. Existing
src/web/test/monoleaf-publication.test.mjs owns real generated-artifact rejection cases so its build fixture
stays isolated from concurrent test-file execution. Existing sanitizer tests provide the diagram payload checks.
