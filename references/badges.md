# Badge cookbook (shields.io)

A badge is a claim. Only add ones that are true, mean something to a visitor, and render
*now*. Verify with `scripts/check_badges.sh README.md`.

## Does it work while the repo is private?

| Badge | URL (img.shields.io/…) | Private repo? | Notes |
| --- | --- | --- | --- |
| Static anything | `badge/<label>-<message>-<color>?logo=<simple-icons-slug>` | ✅ | Must be updated by hand when the value changes |
| Live site up | `website?url=<urlencoded>&label=live%20app&up_message=online&down_message=offline` | ✅ | The site itself must be publicly reachable |
| License | `github/license/OWNER/REPO` | ❌ | Use static `badge/license-Apache%202.0-blue` instead |
| Version from package.json | `github/package-json/v/OWNER/REPO` | ❌ | Static fallback: `badge/version-0.1.0-blue` |
| Dependency version | `github/package-json/dependency-version/OWNER/REPO/next` | ❌ | Static: `badge/Next.js-16-black?logo=nextdotjs` |
| Deployments | `github/deployments/OWNER/REPO/Production` | ❌ | Vercel/Netlify create GitHub deployments |
| Latest release | `github/v/release/OWNER/REPO` | ❌ | Only if releases exist |
| npm version / downloads | `npm/v/PKG`, `npm/dm/PKG` | ✅ | Only if published to npm |
| PyPI version / downloads | `pypi/v/PKG`, `pypi/dm/PKG` | ✅ | Only if published to PyPI |
| Release downloads | `github/downloads/OWNER/REPO/total` | ❌ | Only if releases carry assets |
| Node engines | `badge/node-%E2%89%A524-339933?logo=nodedotjs&logoColor=white` | ✅ | Static, from `engines.node` |

GitHub Actions also provides its own badge:
`https://github.com/OWNER/REPO/actions/workflows/<file>.yml/badge.svg`. Use it only if that
workflow exists. On private repos it isn't visible outside GitHub. If there is no CI, don't
invent a "build" badge: a deploy or "site up" badge is the honest substitute.

**No download counts for apps.** A web app that isn't distributed through a registry or as
releases has no downloads to show. Say so to the user instead of faking a metric.

## Escaping in static badges

- A `-` inside a label or message becomes `--`, and `_` becomes `__`.
- A space becomes `%20` (or `_`). Other characters are percent-encoded: `≥` is `%E2%89%A5`.
- Logos use the simple-icons slug: `nextdotjs`, `nodedotjs`, `vercel`, `typescript`,
  `python`, `rust`.

## Markdown

```md
[![Live app status](https://img.shields.io/website?url=https%3A%2F%2Fexample.app&label=live%20app&logo=vercel&up_message=online&down_message=offline)](https://example.app)
[![License: Apache 2.0](https://img.shields.io/badge/license-Apache%202.0-blue)](LICENSE)
[![Version 0.1.0](https://img.shields.io/badge/version-0.1.0-blue)](package.json)
```

Put each badge on its own source line, directly under the tagline. GitHub joins soft line
breaks, so the badges still render on one row. Give each badge alt text that states its claim.

## Verifying by hand

```bash
curl -s "https://img.shields.io/github/package-json/v/OWNER/REPO" | grep -o '<title>[^<]*</title>'
# <title>version: repo not found, branch not found, or package.json missing</title>  → broken
```
