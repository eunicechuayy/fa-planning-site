# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

A one-page website for a financial planning firm, aimed at working professionals and families. The whole site is `index.html`: inline CSS, inline SVG and vanilla JavaScript. Google Fonts is the only external asset.

Keep it a single self-contained file with no frameworks or libraries, mobile-first and WCAG AA. Copy is calm, plain-language British English with no jargon.

## Commands

There is no build, lint or test tooling. Neither Node nor Python was installed when the site was built. `/lesson-push` publishes the project to GitHub and GitHub Pages; the workflow in `.github/workflows/deploy.yml` deploys only `index.html`, so add any new site asset to its collect step.

To preview, open `index.html` directly in a browser. In the Claude desktop Browser pane a directly opened file loads as a `data:` URL, which blocks the in-page links, so serve it over `http://localhost` to test navigation. The `site` entry in `.claude/launch.json` does this by running `.claude/serve.ps1`, which serves `index.html` on port 8765 (every path returns that one file, so extra files such as images need the script extended).

Verify changes by hand at phone, tablet and desktop widths. The layout breakpoints are 600px and 860px.

## How the file fits together

- **Configuration is split.** `BUSINESS_NAME` and `FORM_ACTION` are constants in a `<script>` in `<head>`, and colours are CSS variables in `:root`. `BUSINESS_NAME` only rewrites `[data-firm]` elements and the document title. The literal `[Your Firm Name]` also appears in the meta tags (link previews don't run JavaScript), and the title replacement searches for that exact string. The logo, favicon, hero shapes and `theme-color` hard-code their own colours.
- **JavaScript is progressive enhancement.** The bottom script adds `.js` to `<html>` (which enables the collapsible menu), adds `.reveal-ready` to `.reveal` elements, fills the `.stars` containers, and enables the submit button, which is `disabled` in the markup. Without JavaScript all content and navigation must stay usable and the form must not submit.
- **Form demo mode.** While `FORM_ACTION` is empty or contains `YOUR_FORM_ID`, nothing is sent and the success panel says so. Keep that message, so enquiries can't be lost unnoticed.
- **Adding a form field** that needs validation takes a control with an `id`, an `<id>-error` element referenced by `aria-describedby`, and an entry in the `rules` object. The `_gotcha` field is the spam honeypot (a name Formspree recognises).
- **Section ids** (`home`, `how-we-help`, `testimonials`, `enquiry`) are linked from the header nav, hero buttons and footer. `how-we-help` is a short strip added so the "How We Help" button has a target.

## Constraints

- White text on emerald `#13A579` fails AA. Emerald buttons use navy text, emerald text on light backgrounds uses `--emerald-dark`, and small emerald text on navy uses `--emerald-light`.
- Animation and smooth scrolling sit inside `prefers-reduced-motion` guards.
- The footer disclaimer is the owner's exact wording. Don't rephrase it.
- Testimonials, trust figures and contact details are placeholders (search for `REPLACE`). Don't present invented ones as real, and keep the "Placeholder testimonial" tags until real quotes are supplied.
