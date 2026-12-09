<!-- SPDX-FileCopyrightText: 2026 Outcrop Inc -->
<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- File GUID: e74ddde5-ebbd-4822-8d78-251b8dfac72e -->
<!-- AGENT: Separate App Store actions for each Monoleaf platform. -->

# Platform download links

The owner requests separate iPhone, iPad and Mac links on the website.
Apple uses one listing ID. Public responses verify platform=iphone, platform=ipad and platform=mac select the matching view.
Keep the existing canonical listing URL and derive only the platform query parameter.

No pattern required. A pure appStoreLinks(app) function returns an array of label/url objects from validated metadata.
Add scripts/app-store-links.mjs and test/app-store-links.test.mjs under src/web.
Add optional appStorePlatforms to site.config.json and validate it in scripts/site-config.mjs.
Allow only a nonempty, unique list of iphone, ipad and mac values paired with a canonical listing URL.
Update scripts/build-site.mjs to render these links in the catalog and product template.
Update scripts/check-site.mjs to require every configured platform action in both outputs.
Update site/apps/monoleaf/index.html, test/site-config.test.mjs, test/monoleaf-publication.test.mjs and README.md.
Keep link construction separate from HTML rendering and escape each label and URL.
Preserve the existing single-link fallback for applications without platform selection.

Observe fail-first configuration and publication tests. Then implement the helper and shared rendering.
Run website, lint, smoke and repository checks. Commit, push and deploy through the existing command.
Verify all three labels and selected-platform links on both public domains and Apple's selected view.
Record evidence in monoleaf.platform-links-deployment.json, monomark.issues.json, monomark.status.md,
CONVERSATION.md and agentknowledge/history.jsonl. Preserve unrelated owner edits.
