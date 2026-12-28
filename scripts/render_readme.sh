#!/usr/bin/env bash
# Render a README the way GitHub does and screenshot it, to check badges and image layout.
# usage: render_readme.sh [README.md] [out.png] [owner/repo]
# Writes <out>.png (first screen) and <out>-full.png (whole page).
# Needs: gh (authenticated), jq, npx with Playwright (the project's, or downloads one).
set -euo pipefail

readme="${1:-README.md}"
out="${2:-/tmp/readme-render.png}"
repo="${3:-$(gh repo view --json nameWithOwner -q .nameWithOwner 2>/dev/null || true)}"

dir="$(cd "$(dirname "$readme")" && pwd)"
html="$(mktemp -d)/readme.html"

# Local path -> file:// URL. Git Bash on Windows needs file:///C:/..., not file:///c/...
file_url() {
  local p="$1"
  if command -v cygpath >/dev/null 2>&1; then
    p="$(cygpath -m "$p")" || return
    p="/$p"
  fi
  # characters that would otherwise end or change the URL path, or end the href attribute
  p="${p//\%/%25}"
  p="${p//\#/%23}"
  p="${p//\?/%3F}"
  p="${p//\"/%22}"
  printf 'file://%s' "$p"
}
base="$(file_url "$dir")/"
page="$(file_url "$html")"

# mode "markdown" is how GitHub renders README files; "gfm" (comment mode) turns every
# newline into <br> and makes badge rows and wrapped paragraphs look broken.
body="$(jq -n --rawfile t "$readme" --arg c "$repo" \
  '{text: $t, mode: "markdown"} + (if $c == "" then {} else {context: $c} end)' \
  | gh api -X POST markdown --input -)"

cat >"$html" <<EOF
<!doctype html><html><head><meta charset="utf-8"><base href="$base">
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/github-markdown-css/5.8.1/github-markdown-light.min.css">
<style>body{margin:0;background:#fff}.markdown-body{box-sizing:border-box;max-width:830px;margin:0 auto;padding:32px}</style>
</head><body><article class="markdown-body">$body</article></body></html>
EOF

shot() {
  # prefer the project's Playwright; fall back to a downloaded one
  (cd "$dir" && npx --no-install playwright screenshot "$@" 2>/dev/null) \
    || npx -y playwright@latest screenshot "$@"
}

shot --viewport-size "1000, 1400" --wait-for-timeout 3000 "$page" "$out"
shot --viewport-size "1000, 1400" --wait-for-timeout 3000 --full-page "$page" "${out%.png}-full.png"
echo "wrote $out and ${out%.png}-full.png (html: $html)"
