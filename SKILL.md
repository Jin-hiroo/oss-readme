---
name: oss-readme
description: Write or overhaul the README of an open-source (or soon-to-be-public) repository so it has a one-line tagline, badges that actually render, real screenshots or photos, a feature overview, a one-line install, minimal usage, and links to deeper docs. Use this whenever the user asks to create, rewrite, polish or "make OSS-ready" a README, to add badges, screenshots, install or usage sections, or to prepare a repo to go public, even if they only mention one of those pieces (e.g. "add badges to the README", "READMEにスクショとインストール方法を追加して", "make the README look like a real open-source project").
---

# OSS README

A good open-source README lets a stranger answer three questions in under a minute: *what is
this*, *does it really work* (show me), and *how do I run it*. It also has to render correctly
on GitHub on the day people see it. Broken badges and cut-off screenshots read as "abandoned".

## Workflow

1. **Read before writing.** Existing README, package manifest (name, version, license,
   `engines`, `packageManager`), LICENSE/NOTICE, `docs/`, CONTRIBUTING/SECURITY, deploy config,
   and the repo's visibility and homepage:
   `gh repo view --json visibility,description,homepageUrl`. Keep everything that is still
   true. Restructure the top of the README and leave deeper technical sections (development,
   self-hosting, device testing) below it rather than deleting them.
2. **Verify every claim against the code.** Features, supported platforms, paper/file formats,
   versions. If the docs say something is untested, say so ("experimental", "not yet
   device-tested"). An overclaiming README costs more trust than a modest one.
3. **Draft the top section** in the order below.
4. **Visuals.** See `references/visuals.md` for capture recipes and layout.
5. **Badges.** See `references/badges.md`. Run `scripts/check_badges.sh README.md` and fix
   anything it flags. Do not ship a badge that currently renders an error.
6. **Render check.** Run `scripts/render_readme.sh` and *look at the PNG*: badges on one line,
   images not overflowing or cut off, captions under the right images.
7. **Ship.** Branch, commit README and images together, open a PR. Before pushing a follow-up
   to an existing PR, run `gh pr view <n> --json state`: maintainers often merge fast, and
   commits pushed to a merged branch never reach `main`. If it's merged, branch from
   `origin/main` and open a new PR.

Match the repo's existing README language. If the user writes to you in another language, that
doesn't change the README's language.

## Section order (top of the README)

1. **Title + one-line tagline**, in bold. What it does, for whom, in one sentence. Prefer a
   concrete promise over a category label:
   "Turn any 3D-printed object into an AR exhibit: print a paper mat, scan a QR code, see labels
   on the real object." beats "An AR platform for exhibitions."
2. **Badges.** One line, only ones that are true and render (build/deploy status, license,
   version, key runtime). No download counts unless the project is actually distributed.
3. **Quick links.** Live app · Demo · Docs · Contributing · Security, whichever exist.
4. **Hero visual.** The project doing its job in the real world: a photo or screenshot of the
   *outcome*, not the settings screen. Add a caption saying what the reader is looking at, and
   translate any non-English text that appears in the image.
5. **Supporting screenshots** (2–3 in one row) of the *same* example as the hero, so the
   reader can follow one story from input to result.
6. **Features / Overview.** One or two sentences on the problem, then 5–8 bullets shaped
   "**Benefit.** How it's achieved." Lead with what the user gets, then the mechanism.
7. **Installation.** A requirements line (runtime, package manager), then a one-liner:
   - library: `npm install x` / `pip install x` / `cargo add x`
   - app: `git clone <url> && cd <dir> && <install>`
   Say what configuration is needed, and what still works without it.
8. **Usage.** The smallest thing that works: one command, or a 5–15 line code example, then
   numbered steps to the first success. Link to the full docs or API reference instead of
   copying them here.
9. Then the existing deeper sections (Development commands, Deployment/Self-hosting, …) and
   **License** with links to LICENSE and NOTICE.

## Lessons that came from real user corrections

- **Badges that need the GitHub API break on private repos.** shields.io's `github/*` badges
  render "repo not found" until the repo is public. If the repo is private, use static badges,
  or a check that doesn't depend on the repo, such as `website?url=` for the live site. Saying
  "it will fix itself once public" isn't good enough: the user looks at it now.
- **Default to still images.** GIFs are heavy, hard to read and easy to get wrong. Add a GIF
  or video only if the user asks for one.
- **Use one real showcase consistently.** Demo fixtures (a cube, a "tripod" sample, lorem
  ipsum) look like placeholders. If the user has a real project built with the tool, use it
  for every visual, even if that means asking them to sign in or send photos.
- **Real-world results need real photos.** For output you can't capture yourself (AR on a
  phone, hardware, printed objects, physical installs), ask the user for photos rather than
  rendering a fake. If a simulation is ever used, label it as one in the caption.
- **Look at every image before using it.** Check that tall content (A3 pages, long forms)
  isn't cut off by the viewport, that text is sharp at 2×, and that nothing private is
  visible.
- **User-supplied photos:** check for EXIF/GPS, scan the background for personal
  information, give them descriptive file names, and move them into `docs/images/`.

## Bundled files

- `references/visuals.md`: Playwright capture recipes (desktop and phone, full page,
  authenticated pages, not inflating production metrics), image sizing, EXIF check, and the
  HTML for an image row that doesn't overflow.
- `references/badges.md`: badge cookbook showing which shields.io endpoints work on private
  repos, with static fallbacks and escaping rules.
- `scripts/check_badges.sh [README.md]`: fetches every shields.io and `badge.svg` image in
  the README and fails if any renders an error.
- `scripts/render_readme.sh [README.md] [out.png] [owner/repo]`: renders the README the way
  GitHub does (Markdown API, `mode: markdown`) and screenshots it so you can check the layout.
