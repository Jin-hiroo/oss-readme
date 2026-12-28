#!/usr/bin/env bash
# Fetch every badge image in a README and fail if any of them renders an error.
# usage: check_badges.sh [README.md]
# Checks img.shields.io badges (reads the SVG <title>, e.g. "version: repo not found")
# and GitHub Actions badge.svg URLs (HTTP status).
set -uo pipefail

readme="${1:-README.md}"
if [[ ! -f "$readme" ]]; then
  echo "no such file: $readme" >&2
  exit 2
fi

# shields.io error messages ("repo not found", "invalid", "inaccessible", ...)
bad='not found|invalid|inaccessible|unknown|error|no releases|missing|unable|bad request|rate limit'

urls=$(grep -oE 'https://(img\.shields\.io/[^) "<>]+|github\.com/[^) "<>]+/badge\.svg[^) "<>]*)' "$readme" \
  | sed 's/&amp;/\&/g' | sort -u)

if [[ -z "$urls" ]]; then
  echo "no badges found in $readme"
  exit 0
fi

fail=0
while IFS= read -r url; do
  if [[ "$url" == https://img.shields.io/* ]]; then
    title=$(curl -fsS --max-time 20 "$url" | grep -o '<title>[^<]*</title>' | sed -E 's/<\/?title>//g')
    if [[ -z "$title" ]]; then
      printf 'FAIL  %s\n      (no response or no <title>)\n' "$url"
      fail=1
    elif grep -qiE "$bad" <<<"$title"; then
      printf 'FAIL  %s\n      renders: %s\n' "$url" "$title"
      fail=1
    else
      printf 'ok    %s\n' "$title"
    fi
  else
    code=$(curl -s -o /dev/null -w '%{http_code}' --max-time 20 "$url")
    if [[ "$code" == 200 ]]; then
      printf 'ok    %s\n' "$url"
    else
      printf 'FAIL  %s\n      HTTP %s (workflow missing, or private repo)\n' "$url" "$code"
      fail=1
    fi
  fi
done <<<"$urls"

exit $fail
