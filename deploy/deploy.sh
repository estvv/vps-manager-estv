#!/usr/bin/env bash
# Deploys one commit of main on the VPS: the clone moves to it, then
# update-manager.sh installs the Makefiles. Same guards as the projects'
# deploy/deploy.sh (forced command of the deploy key: a commit, nothing else).
#   deploy/deploy.sh [commit]   (default: latest main)
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
log() { printf '▸ %s\n' "$*"; }
die() { printf '✗ %s\n' "$*" >&2; exit 1; }

cd "$REPO"
exec 9>"${TMPDIR:-/tmp}/vps-manager-estv-deploy.lock"
flock -w 600 9 || die 'Un autre déploiement est en cours.'

asked="${SSH_ORIGINAL_COMMAND:-${1:-}}"
[[ -z "$asked" || "$asked" =~ ^[0-9a-f]{40}$ ]] || die 'Commande refusée : un commit est attendu.'
[[ "$(git branch --show-current)" == main ]] || die "Le dépôt du VPS n'est pas sur main."
[[ -z "$(git status --porcelain --untracked-files=no)" ]] || die "Des fichiers suivis ont été modifiés sur le VPS : à régler à la main (git status)."

git fetch --quiet origin main
target="${asked:-$(git rev-parse FETCH_HEAD)}"
git merge-base --is-ancestor "$target" FETCH_HEAD 2>/dev/null || die "Le commit ${target:0:7} n'est pas sur main."
git merge-base --is-ancestor HEAD FETCH_HEAD || die 'Le VPS a des commits absents de GitHub : à régler à la main.'
if git merge-base --is-ancestor "$target" HEAD && [[ "$target" != "$(git rev-parse HEAD)" ]]; then
  log "Une version plus récente est déjà en place ($(git rev-parse --short HEAD))."
  exit 0
fi

git reset --keep --quiet "$target"
log "Version ${target:0:7} : $(git log -1 --format=%s)"
"$REPO/update-manager.sh"
