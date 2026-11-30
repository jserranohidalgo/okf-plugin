#!/bin/sh
# Install OKF machinery into this clone. Safe to re-run.
#
#   sh .okf/install.sh                          # the git hook only
#   sh .okf/install.sh --harness=claude,gemini  # hook + those harness pointers
#   sh .okf/install.sh --harness=all            # hook + every known pointer
#
# Harnesses: claude · codex · copilot · cursor · gemini
# The pointers are one-liners that defer to AGENTS.md, which holds the content.
set -eu

ROOT=$(git rev-parse --show-toplevel)
cd "$ROOT"

HARNESS=""
for arg in "$@"; do
  case "$arg" in
    --harness=*) HARNESS=${arg#--harness=} ;;
    -h|--help) awk 'NR>1 && /^#/ {sub(/^# ?/, ""); print; next} NR>1 {exit}' "$0"; exit 0 ;;
    *) echo "install: unknown argument: $arg" >&2; exit 2 ;;
  esac
done

# --- the provenance hook ---------------------------------------------------

SRC=".okf/hooks/pre-commit"
DEST=".git/hooks/pre-commit"

[ -f "$SRC" ] || { echo "install: $SRC not found" >&2; exit 1; }
chmod +x "$SRC"
[ -f .okf/sync-check.sh ] && chmod +x .okf/sync-check.sh

if [ -e "$DEST" ] && [ ! -L "$DEST" ]; then
  echo "install: $DEST already exists and is not a symlink — leaving it alone." >&2
  echo "         Merge $SRC into it manually if you need both." >&2
  exit 1
fi

ln -sf "../../$SRC" "$DEST"
echo "installed: $DEST -> ../../$SRC"

# --- harness pointers ------------------------------------------------------

POINTER="See AGENTS.md for how to work in this repository: the repository-wide OKF knowledge bundle, the Roadmap/ToDo steering convention, and the analyze-once workflow. Read it before making changes."

keep() {  # keep FILE — refuse to clobber, report either way
  if [ -e "$1" ] || [ -L "$1" ]; then
    echo "kept:      $1 (already present)"
    return 1
  fi
  return 0
}

install_harness() {
  case "$1" in
    claude)
      if keep CLAUDE.md; then
        printf 'See @AGENTS.md for how to work in this repository (the repository-wide OKF knowledge bundle, the Roadmap/ToDo steering convention, and the analyze-once workflow).\n' > CLAUDE.md
        echo "created:   CLAUDE.md"
      fi
      # AGENTS.md rules out harness memory; this switches Claude Code's off for the project.
      # And it runs the remote check at session start, so a stale clone is seen before any work.
      mkdir -p .claude
      if [ ! -e .claude/settings.json ]; then
        cat > .claude/settings.json <<'JSON'
{
  "autoMemoryEnabled": false,
  "hooks": {
    "SessionStart": [
      {
        "hooks": [
          { "type": "command", "command": "sh \"$CLAUDE_PROJECT_DIR/.okf/sync-check.sh\"", "timeout": 60 }
        ]
      }
    ]
  }
}
JSON
        echo "created:   .claude/settings.json (auto-memory off, sync-check at session start)"
      else
        if grep -q '"autoMemoryEnabled"' .claude/settings.json; then
          echo "kept:      .claude/settings.json (already sets autoMemoryEnabled)"
        else
          echo "notice:    .claude/settings.json exists — add \"autoMemoryEnabled\": false to it by hand"
        fi
        if grep -q 'sync-check.sh' .claude/settings.json; then
          echo "kept:      .claude/settings.json (already runs sync-check.sh)"
        else
          echo "notice:    .claude/settings.json exists — add a SessionStart hook running: sh \"\$CLAUDE_PROJECT_DIR/.okf/sync-check.sh\""
        fi
      fi
      ;;
    codex)
      echo "codex:     reads AGENTS.md natively — nothing to install."
      ;;
    copilot)
      mkdir -p .github
      keep .github/copilot-instructions.md || return 0
      printf '%s\n' "$POINTER" > .github/copilot-instructions.md
      echo "created:   .github/copilot-instructions.md"
      ;;
    cursor)
      mkdir -p .cursor/rules
      keep .cursor/rules/okf.mdc || return 0
      { printf -- '---\ndescription: How to work in this repository\nalwaysApply: true\n---\n\n'
        printf '%s\n' "$POINTER"; } > .cursor/rules/okf.mdc
      echo "created:   .cursor/rules/okf.mdc"
      ;;
    gemini)
      keep GEMINI.md || return 0
      ln -s AGENTS.md GEMINI.md
      echo "created:   GEMINI.md -> AGENTS.md (symlink; commit it)"
      ;;
    *)
      echo "install: unknown harness: $1 (claude codex copilot cursor gemini)" >&2
      return 1
      ;;
  esac
}

[ -z "$HARNESS" ] && exit 0
[ "$HARNESS" = "all" ] && HARNESS="claude,codex,copilot,cursor,gemini"

[ -f AGENTS.md ] || echo "install: warning — no AGENTS.md at the repo root for these pointers to defer to." >&2

echo "$HARNESS" | tr ',' '\n' | while IFS= read -r h; do
  [ -n "$h" ] && install_harness "$h"
done
