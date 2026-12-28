# oss-readme

**An agent skill that writes READMEs for open-source projects, then checks that the badges and images actually render on GitHub.**

[![License: MIT](https://img.shields.io/badge/license-MIT-blue)](LICENSE)
[![Agent Skill](https://img.shields.io/badge/agent%20skill-SKILL.md-6e56cf)](SKILL.md)

[Skill instructions](SKILL.md) · [Badge cookbook](references/badges.md) · [Screenshot guide](references/visuals.md)

## Overview

Ask a coding agent for a README and you often get broken badges, placeholder screenshots and
features the code doesn't have. This skill gives the agent a workflow that covers those cases.

- **Claims you can stand behind.** The agent checks features, platforms and versions against
  the code, and labels untested things as untested.
- **A top section that explains itself.** Tagline, badges, links, hero image, features,
  install and usage, in a fixed order.
- **Badges that render today.** A cookbook lists which shields.io badges fail on private
  repos, with static replacements.
- **Real screenshots.** Playwright recipes for desktop, phone, WebGL and signed-in pages.
- **Safer photos.** Steps for finding and removing EXIF/GPS data before you commit an image.
- **A look before shipping.** A script renders the README through GitHub's Markdown API and
  saves screenshots for review.

## Installation

For Claude Code:

```bash
git clone https://github.com/Jin-hiroo/oss-readme.git ~/.claude/skills/oss-readme
```

For agents that read skills from `~/.agents/skills`, clone it there instead.

The instructions work on their own. The scripts need `bash` and `curl`; `render_readme.sh`
also needs `jq`, a signed-in [GitHub CLI](https://cli.github.com) and Node.js with Playwright's
Chromium (`npx playwright install chromium`).

## Usage

In your project, ask for what you want:

> Make this README look like a real open-source project.

or call the skill directly in Claude Code with `/oss-readme`.

You can also run the scripts yourself:

```bash
~/.claude/skills/oss-readme/scripts/check_badges.sh README.md
~/.claude/skills/oss-readme/scripts/render_readme.sh README.md /tmp/readme.png
```

`check_badges.sh` exits with an error if any badge is broken:

```text
ok    license: MIT
FAIL  …/github/package-json/v/OWNER/REPO
      renders: version: repo not found, branch not found, or package.json missing
```

## License

[MIT](LICENSE)
