<!-- SPDX-FileCopyrightText: 2026 Outcrop Inc -->
<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- File GUID: b404ba57-47d5-43e7-9f4f-a6c495d7a425 -->
<!-- AGENT: Publish the verified Monoleaf App Store availability on the website. -->

# Published App Store link

The owner reports publication and requests the website update.
Verify the public App Store listing, publisher and supported platforms before adding its exact URL.
Update src/web/site.config.json as the canonical status and download-link source.
Update site/apps/monoleaf/index.html, site/llms.txt and README.md under src/web.
Replace review notices and add the product download action through the existing template token.
No pattern required. No code interface, schema, styling or deployment configuration changes.

First update src/web/test/monoleaf-publication.test.mjs and observe failures against the old site.
Then update the static content and run website tests, lint, markup, smoke and repository checks.
Commit and push the source. Deploy through the existing explicit Cloudflare command.
Verify both live domains and the product download anchor.
Record results in specs/monoleaf.app-store-website-deployment.json, specs/monomark.issues.json,
specs/monomark.status.md, PROJECT.md, CONVERSATION.md and agentknowledge/history.jsonl.
Keep historical submission receipts and unrelated native owner edits unchanged.
