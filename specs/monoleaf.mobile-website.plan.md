<!-- SPDX-FileCopyrightText: 2026 Outcrop Inc -->
<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- File GUID: 0907c482-0efb-4824-9565-293a6c99c230 -->
<!-- AGENT: Mobile website publication plan and validation boundary. -->

# Monoleaf mobile website update

Update the existing catalog and guide for Mac, iPhone and iPad after the mobile submission.
Keep App Store review pending and withhold download links until release.
The owner explicitly authorizes website publication and the Git push.

No pattern required. Static content and the existing generator suffice.
No public code interface, schema, route or deployment configuration changes.

Modify site.config.json, site/apps/monoleaf/index.html, site/support/index.html,
site/privacy/index.html, site/llms.txt, test/monoleaf-publication.test.mjs and README.md under src/web.
Add four unchanged public Release133 JPEG captures under site/assets/apps/monoleaf/.
Reuse the existing responsive screenshot grid. Label mobile Simulator captures explicitly.
Explain Files, adaptive navigation, local notes and mobile export destinations.
Preserve platform differences for Mac export into the current document.

First run publication tests against the old site to verify the missing mobile content.
Then update the content and verify the full website, markup, links, lint and repository checks.
Commit and push the source. Publish through the existing explicit deploy command.
Verify live pages, review status and image hashes through HTTPS.
Record the result in monoleaf.mobile-website-deployment.json, monomark.issues.json,
monomark.status.md, CONVERSATION.md and agentknowledge/history.jsonl.
Keep the owner-edited native Mac test scheme unchanged.
