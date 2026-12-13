<!-- SPDX-FileCopyrightText: 2026 Outcrop Inc -->
<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- File GUID: 6dc045fd-70c2-4b03-bfa1-3c32d08d68ac -->
<!-- AGENT: Published release, website correction, issue audit and editable launch drafts. -->

# Monoleaf 1.1 publication follow-through

The owner confirms approval and distribution, requests website updates if needed, and asks for short
LinkedIn and Show HN drafts that explain the reason before the tool. The prior issue audit remains in scope.
Use instructions/LANGUAGE.md. Do not post social drafts. Preserve the owner's Xcode scheme edit.

No pattern required. This is static content and operational record work. No application code or API changes.

1. Check Apple's public release lookup and the live website. Keep cached web-search results distinct from
   the current lookup. Read current renderer/release behavior before changing claims.
2. Update src/web/site/apps/monoleaf/index.html, site/support/index.html and site/privacy/index.html.
   Explain optional remote downloads and caching, saved previews, Contents numbering and reading-data exports.
   Keep canonical platform links, analytics separation and screenshot provenance unchanged.
3. Run existing website tests, generated-site validation, lint and repository checks. This reversible copy
   update needs no new tests that mirror its text. Commit verified website source, then deploy through
   the maintained explicit Cloudflare command and inspect live HTML and all platform download links.
4. Create src/monoleaf/AppStore/LAUNCH-POSTS.md with editable LinkedIn and Show HN drafts. Use why-first
   prose, accurate feature claims, the public product/App Store/source links and no unsupported speed claims.
5. Refresh specs/monoleaf.issue-audit.md/json and issues.json. Keep the remaining CodeQL finding, provider,
   hardware, accessibility and direct-download checks open. Close #107 after publication confirmation.
   Refresh parent #1/#8 and current-candidate #65 summaries without erasing historical evidence.
6. Record public-release and deployed-version evidence in specs/monoleaf.publication110.json. Update
   src/monoleaf/AppStore/README.md/metadata.json, specs/monoleaf.status.md, specs/README.md, PROJECT.md,
   CONVERSATION.md and append agentknowledge/history.jsonl. Record the CodeQL scan outcome separately in
   specs/repository.security-remediation.json. Preserve original submission receipts and unrelated files.
7. Commit and push verified records directly to main. Close the website/draft task after live validation.
