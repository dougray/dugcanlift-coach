#!/usr/bin/env bash
#
# Deploy LIFT Coach to https://www.dugcanlift.com/coach/
#
# Copies coach/ into the dugcanlift-site working copy, runs the site's tests on
# it, and pushes only if they pass. Runs from your machine over SSH, using the
# same key every other push to that repo has used — no CI, no tokens, nothing
# stored on GitHub.
#
#   ./deploy.sh              deploy
#   ./deploy.sh --dry-run    show what would change, touch nothing
#
set -euo pipefail

SITE="${SITE_REPO:-$HOME/Projects/dugcanlift-site}"
SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/coach/"
DRY=""
[ "${1:-}" = "--dry-run" ] && DRY="--dry-run"

[ -d "$SITE/.git" ] || { echo "no site repo at $SITE (set SITE_REPO)" >&2; exit 1; }

# Refuse to deploy on top of edits you haven't dealt with — the rsync below
# deletes, and unstaged work in coach/ would go with it.
if [ -n "$(git -C "$SITE" status --porcelain coach)" ]; then
  echo "site's coach/ has uncommitted changes; commit or discard them first" >&2
  git -C "$SITE" status --short coach >&2
  exit 1
fi

echo "==> syncing site"
git -C "$SITE" pull --rebase --quiet

# Up to the commit, only the site's working copy changes. If anything fails in
# between, coach/ is put back, so the check above does not trip on a half deploy
# next time. It was clean a moment ago, so nothing of yours is in it.
restore() {
  local status=$?
  [ "$status" -eq 0 ] && return
  git -C "$SITE" reset -q -- coach
  git -C "$SITE" checkout -q -- coach
  git -C "$SITE" clean -qfd coach
  echo "==> not deployed; site's coach/ is as it was" >&2
}
[ -n "$DRY" ] || trap restore EXIT

echo "==> copying coach/"
# --delete so a file removed here is removed there; without it the site keeps
# serving shell files this repo no longer has, and the service worker caches
# them.
rsync -a --delete $DRY --itemize-changes "$SRC" "$SITE/coach/"

if [ -n "$DRY" ]; then
  echo "==> dry run, nothing changed"
  exit 0
fi

# A commit whose push failed last time still has to go out, though the copy now
# matches it, so "nothing changed" is not enough to stop on.
changed="$(git -C "$SITE" status --porcelain coach)"
unpushed="$(git -C "$SITE" log --oneline '@{upstream}..HEAD' -- coach)"

if [ -z "$changed" ] && [ -z "$unpushed" ]; then
  echo "==> already up to date, nothing to deploy"
  exit 0
fi

# What the site's CI runs, on what is about to be pushed. A push to the site's
# main publishes, so CI finding a failure afterwards is too late.
echo "==> testing the site (needs node; the first run downloads the food database)"
(
  cd "$SITE"
  node script/fetch-branded-foods.mjs
  node --test --test-reporter=dot lift/*.test.mjs
  node --test --test-reporter=dot coach/*.test.mjs
)

VERSION="$(git -C "$(dirname "$SRC")" rev-parse --short HEAD)"
if [ -n "$changed" ]; then
  git -C "$SITE" add coach
  git -C "$SITE" commit -q -m "Deploy LIFT Coach $VERSION"
fi
trap - EXIT
if ! git -C "$SITE" push --quiet; then
  echo "==> not deployed: the push failed. The commit is kept in $SITE;" >&2
  echo "    run ./deploy.sh again to push it." >&2
  exit 1
fi

echo "==> deployed $VERSION"
echo "    GitHub Pages takes a minute: https://www.dugcanlift.com/coach/"
