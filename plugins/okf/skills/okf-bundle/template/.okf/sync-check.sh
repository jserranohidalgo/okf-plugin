#!/bin/sh
# Is this clone in step with its remote? Run at the start of a session and
# again after the checkpoint commit.
#
#   sh .okf/sync-check.sh
#
# For this bundle, and for each sibling clone listed in `.okf/siblings`, says in
# one line how many commits it is ahead of and behind its upstream and whether
# it has uncommitted changes, then what to do about it.
#
# It changes exactly one thing, and only when nothing can be lost: this bundle
# is fast-forwarded when its tree is clean and it is only behind. Everything
# else is reported and left alone — a diverged clone is a merge, and a merge is
# a decision. Siblings are never touched.
#
# `.okf/siblings` is optional: one path per line, relative to the bundle root,
# `#` for comments. Use it for clones this bundle is read against (a model, a
# shared library), whose drift would mislead a session as surely as its own.
#
# Never fails: with no network, no remote or no upstream it says so and exits 0,
# so it is safe to wire into a harness's session-start hook.
#
# Why it exists: a clone that is worked in without being pulled first drifts
# without a symptom. Two sessions on two machines each commit, each number the
# next file `18`, and nobody notices until the histories are days apart.

ROOT=$(git rev-parse --show-toplevel 2>/dev/null) || { echo "sync-check: not a git repository"; exit 0; }
cd "$ROOT" || exit 0
SSH='ssh -o ConnectTimeout=6 -o BatchMode=yes'

check() {  # check DIR NAME [ff]
  dir=$1; name=$2; ff=${3:-}
  git -C "$dir" rev-parse --git-dir >/dev/null 2>&1 || { echo "$name: no clone at $dir"; return; }
  branch=$(git -C "$dir" rev-parse --abbrev-ref HEAD 2>/dev/null)
  if ! git -C "$dir" rev-parse --verify --quiet '@{u}' >/dev/null 2>&1; then
    echo "$name ($branch): no upstream branch — nothing to compare against"
    return
  fi
  if GIT_SSH_COMMAND="$SSH" GIT_TERMINAL_PROMPT=0 git -C "$dir" fetch --quiet 2>/dev/null; then stale=""
  else stale=" (fetch failed: compared against the last fetch)"; fi
  behind=$(git -C "$dir" rev-list --count 'HEAD..@{u}' 2>/dev/null || echo 0)
  ahead=$(git -C "$dir" rev-list --count '@{u}..HEAD' 2>/dev/null || echo 0)
  dirty=$(git -C "$dir" status --porcelain 2>/dev/null | wc -l | tr -d ' ')

  if [ "$behind" = 0 ] && [ "$ahead" = 0 ]; then msg="$name ($branch): in step with its remote"
  else msg="$name ($branch): $behind behind, $ahead ahead of its remote"; fi
  [ "$dirty" != 0 ] && msg="$msg; $dirty uncommitted change(s)"
  echo "$msg$stale"

  if [ "$behind" != 0 ] && [ "$ahead" = 0 ] && [ "$dirty" = 0 ] && [ "$ff" = ff ]; then
    if git -C "$dir" merge --ff-only --quiet '@{u}' 2>/dev/null; then echo "  -> fast-forwarded ($behind commits)"
    else echo "  -> could not fast-forward: pull by hand before working"; fi
  elif [ "$behind" != 0 ] && [ "$ahead" != 0 ]; then
    echo "  -> DIVERGED: integrate the remote before doing any work (rebase or merge), and"
    echo "     check first for files both sides added under the same name"
  elif [ "$behind" != 0 ]; then
    echo "  -> pull before working (not done here: uncommitted changes, or a sibling clone)"
  elif [ "$ahead" != 0 ]; then
    echo "  -> not pushed: push, or the next clone starts from a stale remote"
  fi
}

check "$ROOT" "bundle" ff

if [ -f .okf/siblings ]; then
  while IFS= read -r line || [ -n "$line" ]; do
    line=${line%%#*}
    line=$(printf '%s' "$line" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')
    [ -n "$line" ] && check "$ROOT/$line" "sibling $line"
  done < .okf/siblings
fi
exit 0
