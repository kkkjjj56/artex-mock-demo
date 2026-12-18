#!/usr/bin/env bash
set -euo pipefail
release=$(gh api repos/RuoJi6/ARTEX/releases/latest --jq .tag_name)
[[ "$release" =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]]
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
git init -q "$tmp"
git -C "$tmp" fetch -q --depth=1 https://github.com/RuoJi6/ARTEX.git "refs/tags/$release"
commit=$(git -C "$tmp" rev-parse 'FETCH_HEAD^{commit}')
git -C "$tmp" archive --format=tar "$commit" web LICENSE | tar -xf - -C "$tmp"
test -f "$tmp/web/package-lock.json"
test -d "$tmp/web/src/lib/mock"
rm -rf web
mv "$tmp/web" web
cp "$tmp/LICENSE" LICENSE
printf '%s\n' '{"buildCommand":"NEXT_PUBLIC_MOCK=1 npm run build","installCommand":"npm ci","framework":"nextjs"}' > web/vercel.json
mkdir -p web/public
printf '{"tag":"%s","commit":"%s","mock":true}\n' "$release" "$commit" > web/public/demo-version.json
