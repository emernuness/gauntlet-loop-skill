#!/usr/bin/env bash
#
# Gauntlet Loop Skill installer
#
# Method by Matt Shumer: https://somethingbig.ai/gauntlet-loop
#
# Usage:
#   ./install.sh                 install for every agent detected on this machine
#   ./install.sh --claude        ~/.claude/skills    (Claude Code)
#   ./install.sh --cursor        ~/.cursor/skills    (Cursor)
#   ./install.sh --codex         ~/.codex/skills     (Codex CLI)
#   ./install.sh --copilot       ~/.copilot/skills   (GitHub Copilot / VS Code)
#   ./install.sh --agents        ~/.agents/skills    (shared open-standard location)
#   ./install.sh --all           every location above
#   ./install.sh --project       ./.claude/skills in the current directory
#   ./install.sh --project --cursor    ./.cursor/skills in the current directory
#
# Flags can be combined. --force overwrites without asking.

set -euo pipefail

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/gauntlet-loop"
SKILL_NAME="gauntlet-loop"

if [ ! -f "$SRC/SKILL.md" ]; then
  echo "error: gauntlet-loop/SKILL.md not found next to this script." >&2
  echo "run install.sh from inside the cloned repository." >&2
  exit 1
fi

PROJECT=0
FORCE=0
TARGETS=()

for arg in "$@"; do
  case "$arg" in
    --project) PROJECT=1 ;;
    --force|-f) FORCE=1 ;;
    --claude)  TARGETS+=("claude") ;;
    --cursor)  TARGETS+=("cursor") ;;
    --codex)   TARGETS+=("codex") ;;
    --copilot) TARGETS+=("copilot") ;;
    --agents)  TARGETS+=("agents") ;;
    --all)     TARGETS+=("claude" "cursor" "codex" "copilot" "agents") ;;
    -h|--help)
      sed -n '/^# Gauntlet Loop Skill installer/,/^# Flags can be combined/p' \
        "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
      exit 0 ;;
    *)
      echo "error: unknown option '$arg'. run --help." >&2
      exit 1 ;;
  esac
done

# Where each agent looks for skills.
dir_for() {
  case "$1" in
    claude)  [ "$PROJECT" = 1 ] && echo ".claude/skills"  || echo "$HOME/.claude/skills" ;;
    cursor)  [ "$PROJECT" = 1 ] && echo ".cursor/skills"  || echo "$HOME/.cursor/skills" ;;
    codex)   [ "$PROJECT" = 1 ] && echo ".codex/skills"   || echo "$HOME/.codex/skills" ;;
    copilot) [ "$PROJECT" = 1 ] && echo ".github/skills"  || echo "$HOME/.copilot/skills" ;;
    agents)  [ "$PROJECT" = 1 ] && echo ".agents/skills"  || echo "$HOME/.agents/skills" ;;
  esac
}

label_for() {
  case "$1" in
    claude)  echo "Claude Code" ;;
    cursor)  echo "Cursor" ;;
    codex)   echo "Codex CLI" ;;
    copilot) echo "GitHub Copilot / VS Code" ;;
    agents)  echo "open-standard agents" ;;
  esac
}

# No explicit target: install where the tool already exists, project mode
# defaults to Claude Code.
if [ ${#TARGETS[@]} -eq 0 ]; then
  if [ "$PROJECT" = 1 ]; then
    TARGETS=("claude")
  else
    for t in claude cursor codex copilot agents; do
      base="$(dirname "$(dir_for "$t")")"
      [ -d "$base" ] && TARGETS+=("$t")
    done
    if [ ${#TARGETS[@]} -eq 0 ]; then
      echo "no agent directory found in your home folder."
      echo "pick one explicitly, for example:  ./install.sh --claude"
      exit 1
    fi
  fi
fi

installed=0

for target in "${TARGETS[@]}"; do
  DEST="$(dir_for "$target")"

  if [ -d "$DEST/$SKILL_NAME" ]; then
    if [ "$FORCE" = 1 ]; then
      rm -rf "$DEST/$SKILL_NAME"
    elif [ ! -t 0 ]; then
      echo "skipped $(label_for "$target"): already installed at $DEST."
      echo "  re-run with --force to overwrite."
      continue
    else
      printf "%s already installed at %s. overwrite? [y/N] " "$SKILL_NAME" "$DEST"
      read -r answer || answer=""
      case "$answer" in
        [yY]) rm -rf "$DEST/$SKILL_NAME" ;;
        *) echo "skipped $(label_for "$target")."; continue ;;
      esac
    fi
  fi

  mkdir -p "$DEST"
  cp -r "$SRC" "$DEST/"
  echo "installed -> $DEST/$SKILL_NAME  ($(label_for "$target"))"
  installed=$((installed + 1))
done

if [ "$installed" -eq 0 ]; then
  echo "nothing installed."
  exit 0
fi

echo
echo "restart your agent so it picks the skill up."
echo "then just ask for something ambitious. no special prompt needed."
