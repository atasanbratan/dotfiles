#!/usr/bin/env bash
# Update this repo from the live configs in $HOME, check them, then commit and push.
#   ./sync.sh             copy, check, commit, push
#   ./sync.sh --dry-run   copy and check only; shows what would be committed
#   ./sync.sh --add PATH  start tracking a new file from $HOME (e.g. .config/hypr/Scripts/new.sh)
# Commit message: SYNC_MSG="..." ./sync.sh   (default: "Sync configs <date>")
# Checks: hypr-lint (old Hyprland command format) and a secret scan of the added lines.
set -euo pipefail
cd "$(dirname "$0")"

GH_USER=atasanbratan      # repo owner; gh's default account is a different one
DRY=
case "${1:-}" in
  --dry-run) DRY=1 ;;
  --add) shift; for p in "$@"; do [[ $p == --dry-run ]] && { DRY=1; continue; }; mkdir -p "$(dirname "$p")"; cp -p "$HOME/$p" "$p"; git add "$p"; echo "tracking $p"; done ;;
esac

# 1. Copy every tracked file back from $HOME
while IFS= read -r -d '' f; do
  if [[ -f "$HOME/$f" ]]; then cp -p "$HOME/$f" "$f"; else echo "warning: $f no longer exists in \$HOME" >&2; fi
done < <(git ls-files -z .config .local)

if [[ -z $(git status --porcelain) ]]; then echo "Already up to date."; exit 0; fi
git add -N . && git --no-pager diff --stat HEAD

# 2. Old Hyprland command format
hypr_lint=$(command -v hypr-lint || echo .local/bin/hypr-lint)
"$hypr_lint" .config .local || { echo "Fix the lines above, then run sync again." >&2; exit 1; }

# 3. Secret scan on added lines only (the repo is public)
leaks=$(git diff -U0 HEAD -- . ':!sync.sh' | grep -E '^\+[^+]' | grep -nEi \
  'passw(or)?d|secret|token|api[_-]?key|BEGIN [A-Z ]*PRIVATE KEY|ghp_|github_pat_|sk-[A-Za-z0-9]{20}|[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[a-z]{2,}|\b([0-9]{1,3}\.){3}[0-9]{1,3}\b' \
  | grep -vE '127\.0\.0\.1|0\.0\.0\.0' || true)
if [[ -n $leaks ]]; then
  echo "Possible private data in the changes:" >&2; echo "$leaks" >&2
  echo "Check it. If it's fine, commit and push by hand (see the end of sync.sh)." >&2
  exit 1
fi

[[ -n $DRY ]] && { echo "Dry run: checks passed, nothing committed."; exit 0; }

# 4. Commit and push as the repo owner, then switch gh back
git add -A .
git commit -q -m "${SYNC_MSG:-Sync configs $(date +%Y-%m-%d)}"
prev=$(gh api user -q .login 2>/dev/null || true)
gh auth switch -h github.com -u "$GH_USER" >/dev/null
trap '[[ -n $prev && $prev != '"$GH_USER"' ]] && gh auth switch -h github.com -u "$prev" >/dev/null' EXIT
git push -q
echo "Pushed: $(git log -1 --oneline)"
