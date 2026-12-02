#!/usr/bin/env bash
# Copies the shared CI/CD files into estv projects (the same files everywhere).
#
#   ./sync-templates.sh ../notes-estv ../todo-estv …
#   ./sync-templates.sh --gitignore ../caddy-estv …   only the shared .gitignore
#                                                     (services without CI/CD)
#
# A project needs deploy/project.sh first (see templates/project.example.sh).
# Files a project lists in KEEP_FILES (in its deploy/project.sh) are left alone.
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
T="$HERE/templates"

copy() { # copy <template> <repo> <path>
  local src="$1" repo="$2" dest="$3" keep
  for keep in "${KEEP_FILES[@]}"; do [[ "$keep" == "$dest" ]] && { echo "  = $dest (gardé)"; return; }; done
  mkdir -p "$(dirname "$repo/$dest")"
  if [[ -f "$repo/$dest" ]] && cmp -s "$src" "$repo/$dest"; then return; fi
  cp "$src" "$repo/$dest"
  echo "  ✓ $dest"
}

gitignore() { # replaces the shared block, keeps the project's own lines
  local file="$1/.gitignore" tmp
  tmp="$(mktemp)"
  if [[ -f "$file" ]]; then
    awk '/^# >>> estv/{skip=1} !skip{print} /^# <<< estv/{skip=0}' "$file" | sed -e :a -e '/^\n*$/{$d;N;ba' -e '}' > "$tmp.own"
  else
    : > "$tmp.own"
  fi
  # The project's own lines, minus those the shared block already covers
  # (same pattern, with or without leading/trailing slash).
  awk 'NR==FNR { if ($0 !~ /^#/ && $0 != "") { k=$0; gsub(/^\/|\/$/, "", k); seen[k]=1 } next }
       $0 == "# Project" { next }
       { k=$0; gsub(/^\/|\/$/, "", k); if (!(k in seen)) print }' "$T/gitignore" "$tmp.own" \
    | sed -e :a -e '/^\n*$/{$d;N;ba' -e '}' | cat -s > "$tmp.rest"
  { cat "$T/gitignore"; if grep -q '[^[:space:]]' "$tmp.rest"; then printf '\n# Project\n'; sed '/./,$!d' "$tmp.rest"; fi; } > "$tmp"
  if ! cmp -s "$tmp" "$file" 2>/dev/null; then cp "$tmp" "$file"; echo "  ✓ .gitignore"; fi
  rm -f "$tmp" "$tmp.own" "$tmp.rest"
}

ONLY_GITIGNORE=0
[[ "${1:-}" == --gitignore ]] && { ONLY_GITIGNORE=1; shift; }

for repo in "$@"; do
  repo="$(cd "$repo" && pwd)"
  echo "▸ $(basename "$repo")"
  if (( ONLY_GITIGNORE )); then
    gitignore "$repo"
    continue
  fi
  [[ -f "$repo/deploy/project.sh" ]] || { echo "  ✗ deploy/project.sh manque : copie templates/project.example.sh"; continue; }
  KEEP_FILES=()
  # shellcheck source=/dev/null
  source "$repo/deploy/project.sh"
  copy "$T/deploy/deploy.sh" "$repo" deploy/deploy.sh
  copy "$T/deploy/setup.sh" "$repo" deploy/setup.sh
  copy "$T/deploy/restore.sh" "$repo" deploy/restore.sh
  copy "$T/github/deploy.yml" "$repo" .github/workflows/deploy.yml
  copy "$T/docs/DEPLOY.md" "$repo" docs/DEPLOY.md
  chmod +x "$repo"/deploy/*.sh
  gitignore "$repo"
  if git -C "$repo" rev-parse >/dev/null 2>&1; then
    tracked="$(git -C "$repo" ls-files -ci --exclude-standard)"
    [[ -z "$tracked" ]] || { echo "  ⚠ suivis par git mais ignorés désormais (git rm --cached) :"; printf '    %s\n' $tracked; }
  fi
done
