<!-- SPDX-FileCopyrightText: 2026 Outcrop Inc -->
<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- File GUID: 4b4dbe3c-7cd5-42a6-b8e2-91b8a4d88dcb -->
<!-- AGENT: Standards, palette choices and verification limits for accessible reading. -->

# Accessible reader appearance

Monoleaf offers separate light and dark color choices. Standard retains the existing appearance. Blue / Amber
avoids red–green pairs. Grayscale removes hue distinctions. High Contrast uses black and white ink and paper,
plus neutral table bands. Each accessible preset enables enhanced text contrast. Users can change individual
colors or reset either appearance independently. Existing custom choices remain readable and still decode.

## Measurable targets

[Apple's color guidance](https://developer.apple.com/design/human-interface-guidelines/color) recommends
sufficient contrast, appearance variants and cues that do not depend on color. The reader uses the following
WCAG 2.2 criteria as measurable guidance. These checks do not establish full application conformance.

- [1.4.3 Contrast Minimum](https://www.w3.org/WAI/WCAG22/Understanding/contrast-minimum.html):
  normal reader text targets at least 4.5:1, without relying on the large-text exception.
- [1.4.6 Contrast Enhanced](https://www.w3.org/WAI/WCAG22/Understanding/contrast-enhanced.html):
  enhanced reader text targets at least 7:1. Ratios are not rounded before comparison.
- [1.4.1 Use of Color](https://www.w3.org/WAI/WCAG22/Understanding/use-of-color.html):
  links retain underlines. Table headers retain semantic header cells and weight. Enhanced highlights retain
  outlines and underlines. Swatches have text labels. Color is not the only indication of these roles.
- [1.4.12 Text Spacing](https://www.w3.org/WAI/WCAG22/Understanding/text-spacing.html):
  the reader supports adjustable line and character spacing. The criterion concerns preserving content when
  spacing changes. It does not require a specific default font or spacing value.

## Implementation

Core resolves bounded sRGB swatches and checks relative luminance. Unreadable text choices fall back to black
or white. Body text, links, headings, captions and equations consider document, callout and table surfaces.
Each table region has its own ink/surface pair. Borders consider all adjacent table surfaces. The native
preview shows resolved colors. System Increase Contrast selects a separately resolved 7:1 palette without
changing the saved normal palette. System preference changes update the active renderer without reparsing.

Enhanced mode uses document ink for code tokens, while keyword weight and comment italics remain. It also
strengthens enabled table borders. User-disabled interior or exterior borders remain disabled. Reader colors
do not rewrite author Mermaid/SVG colors or raster images. Those artifacts need separate author review.

## Verification and limits

Tests cover light/dark presets, every table region, arbitrary swatch pairs, legacy decoding, persistence and
live contrast-preference changes. Native WebKit checks compare actual computed colors for document, heading,
math, table and callout content. Native UI tests check settings controls and relaunch on phone and tablet.
Reading clarity also depends on font metrics, content, device display, vision and user preference. Blue / Amber
is an option, not a claim that one palette suits every color-vision condition. Physical assistive-technology
acceptance remains a separate release gate. No VoiceOver or operating-system security setting is changed.
