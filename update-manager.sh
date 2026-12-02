#!/bin/bash
# Installs the VPS Makefiles: ~/Makefile (every project at once) and the same
# Makefile in each ~/projects/<project>/ (gitignored there).
#
#   ./update-manager.sh           from this clone (what deploy/deploy.sh runs)
#   curl -fsSL https://raw.githubusercontent.com/estvv/vps-manager-estv/main/update-manager.sh | bash
#                                 from GitHub, without a clone
set -euo pipefail

CYAN='\033[36m'
GREEN='\033[32m'
YELLOW='\033[33m'
RED='\033[31m'
RESET='\033[0m'

RAW="https://raw.githubusercontent.com/estvv/vps-manager-estv/main"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" 2>/dev/null && pwd || true)"
PROJECTS_DIR="${PROJECTS_DIR:-$HOME/projects}"

# fetch <path in repo> <destination>: from this clone when there is one.
fetch() {
  if [[ -n "$HERE" && -f "$HERE/$1" ]]; then
    cp "$HERE/$1" "$2"
  else
    curl -fsSL -o "$2" "$RAW/$1"
  fi
}

echo -e "[1/2] Main ${YELLOW}Makefile${RESET} → $HOME/Makefile"
fetch main/Makefile "$HOME/Makefile" || { echo -e "${RED}Unable${RESET} to get main/Makefile."; exit 1; }

echo -e "[2/2] Project ${YELLOW}Makefile${RESET}s in $PROJECTS_DIR"
for dir in "$PROJECTS_DIR"/*/; do
  [[ -d "$dir" ]] || continue
  if fetch subfolders/Makefile "${dir}Makefile"; then
    echo -e "   ${GREEN}✓${RESET} ${CYAN}$(basename "$dir")${RESET}"
  else
    echo -e "   ${RED}✗${RESET} ${CYAN}$(basename "$dir")${RESET}"
  fi
done

echo -e "\nMakefiles ${GREEN}updated${RESET}."
