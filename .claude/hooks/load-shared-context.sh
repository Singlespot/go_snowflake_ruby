#!/bin/sh
# Claude Code SessionStart and SubagentStart hook: load one shared context
# index into the session or the subagent, or warn that its repository is not
# cloned.
#
# Context is a chain: project -> ecosystem context (kura-context,
# atlas-context) -> tech-context; a project with no ecosystem context links to
# tech-context directly. Each repository runs this hook once per link of its
# chain, and the hook hands Claude that link's CONTEXT.md.
#
# Why a hook and not `@../<name>/CONTEXT.md` in CLAUDE.md: Claude Code loads a
# CLAUDE.md import from outside the project only once the person has approved
# external imports for that project, and skips it without a word otherwise —
# also when the repository is not cloned, and from a worktree under
# .claude/worktrees/, which has no siblings. Measured 2026-11-19: kura and
# atlas-tracking-api never loaded their ecosystem index, clone present.
#
# CANONICAL COPY: Singlespot/tech-context, scripts/load-shared-context.sh.
# Every repository carries its own copy in .claude/hooks/, because the hook
# has to run precisely when tech-context is absent. Edit the canonical copy,
# then propagate it (README.md, "Wiring a repository").
#
# Usage, one hook command per link, in the project's .claude/settings.json:
#   sh "$CLAUDE_PROJECT_DIR/.claude/hooks/load-shared-context.sh" tech-context
# and under SubagentStart, which needs its own entry because a subagent gets
# none of what SessionStart loads (measured 2026-12-16, Claude Code 2.1.332),
# except a fork, which inherits it and which the matcher leaves out:
#   sh "$CLAUDE_PROJECT_DIR/.claude/hooks/load-shared-context.sh" tech-context SubagentStart
#
# Usage by hand, on an index being edited, in any worktree of its repository:
#   sh ~/src/tech-context/scripts/load-shared-context.sh --check [CONTEXT.md]
# prints its size, the room this hook has for it and the margin left; exits 1
# when the margin is under $margin_min, 2 when it cannot measure.
#
# One link per command because Claude Code caps a hook's additionalContext at
# 10,000 characters: past that, Claude gets a 2 KB preview and a file path
# instead. The cap is per command (measured), so each index gets its own; an
# index too long for what the cap leaves after this hook's own header is
# loaded in whole lines up to it, with the path to read the rest and a warning
# to the user that it was cut. Hook commands run in parallel: links arrive in
# no guaranteed order.
#
# As a hook, prints Claude Code hook JSON and always exits 0: loading context
# must never get in the way of a session. Only --check exits otherwise, and a
# hook never reaches it: it passes a repository name there.

cap=9800 # characters per hook string, under Claude Code's 10,000 with a margin
# What --check asks to keep free, in bytes: two or three more entries, or the
# sentences the header gains on a stray branch or an outdated copy of this hook.
margin_min=500

# Set by whoever started Claude Code from a git hook, they would make every
# git -C below answer for that repository instead of the one it names.
unset GIT_DIR GIT_WORK_TREE GIT_COMMON_DIR

# The main clone a path belongs to, empty when git does not see one.
main_clone() {
  common=$(git -C "$1" rev-parse --path-format=absolute --git-common-dir 2>/dev/null)
  case $common in
    */.git) (cd "$(dirname "$common")" 2>/dev/null && pwd -P) ;;
  esac
}

# Everything is counted in bytes: a character never takes more UTF-16 code
# units, the unit Claude Code measures the cap in, than it takes UTF-8 bytes,
# so a byte count never undercounts.
bytes() { printf '%s' "$1" | wc -c | tr -d ' '; }

# Sets the paths, the header and the truncation note of the index of $1, whose
# main clone is $2. The hook and --check both go through here, and through
# set_room, so that the room exists in one place only.
set_index() {
  name=$1 dir=$2 index=$2/CONTEXT.md
  header="Shared context index of $name, loaded by a hook from $index. Relative links in it resolve against $dir/. It is a separate repository: if a decision depends on it, check the checkout is current (git -C \"$dir\" pull --ff-only)."
  note="[Index truncated: $name/CONTEXT.md is over the inline limit. Read the whole of $index before relying on it.]"
}

# Room left for the index: the cap, minus the header, the note and the blank
# lines between them.
set_room() { room=$((cap - $(bytes "$header") - $(bytes "$note") - 4)); }

if [ "$1" = --check ]; then
  file=${2:-CONTEXT.md}
  if [ ! -f "$file" ] || [ ! -r "$file" ]; then
    echo "cannot read $file" >&2
    exit 2
  fi
  clone=$(main_clone "$(dirname "$file")")
  if [ -z "$clone" ]; then
    echo "$file is not in a git clone: the room depends on the clone's path" >&2
    exit 2
  fi
  # The hook reads the main clone, so its path counts, not the worktree's.
  set_index "$(basename "$clone")" "$clone"
  set_room
  size=$(wc -c < "$file" | tr -d ' ')
  margin=$((room - size))
  echo "$file: $size bytes, room for $room as $index, margin $margin (minimum $margin_min)"
  [ "$margin" -ge "$margin_min" ]
  exit
fi

[ -n "$1" ] || exit 0
event=${2:-SessionStart}
project=${CLAUDE_PROJECT_DIR:-$PWD}

# Siblings are looked for next to the main clone, not next to this checkout:
# a worktree under .claude/worktrees/ has no siblings of its own.
clone=$(main_clone "$project")
base=$(cd "$(dirname "${clone:-$project}")" 2>/dev/null && pwd -P) || exit 0
set_index "$1" "${base%/}/$1"

# JSON string body from stdin: drop control characters other than tab and
# newline (carriage returns included), escape backslashes, quotes and tabs,
# join lines with \n. Portable to BSD and GNU tr/sed/awk.
tab=$(printf '\t')
json() {
  LC_ALL=C tr -d '\000-\010\013-\037' |
    sed -e 's/\\/\\\\/g' -e 's/"/\\"/g' -e "s/$tab/\\\\t/g" |
    awk '{ printf "%s%s", sep, $0; sep = "\\n" }'
}

emit() { # $1 systemMessage (may be empty), $2 additionalContext, both raw text
  printf '{'
  # The user is warned once, at the start of the session, not per subagent.
  [ -n "$1" ] && [ "$event" = SessionStart ] &&
    printf '"systemMessage":"%s",' "$(printf '%s\n' "$1" | json)"
  printf '"hookSpecificOutput":{"hookEventName":"%s","additionalContext":"%s"}}\n' \
    "$(printf '%s\n' "$event" | json)" "$(printf '%s\n' "$2" | json)"
  exit 0
}

# What Claude is told when a link is unusable: generic, because the same
# script serves every link and only the index knows what its repo covers.
missing="so its index is not loaded and Claude does not know the conventions and decisions it carries."
unusable="$missing Before relying on Singlespot-wide or ecosystem conventions, or when the user asks about them, first tell the user that this context is missing and give them the command:"
# A subagent cannot talk to the user, whom the session has already warned.
[ "$event" = SubagentStart ] &&
  unusable="$missing If your work depends on Singlespot-wide or ecosystem conventions, say in your report that this context was missing. Do not run it yourself, but pass on the command that fixes it:"

# A project whose parent is the filesystem root is mounted alone, as in a dev
# container: nothing can be cloned beside it, so there is nothing to ask for.
if [ "$base" = / ] && [ ! -d "$dir" ]; then
  emit '' "The shared context repository $name is not available in this environment, where the project is mounted alone, $missing If a decision depends on them, say so; do not offer to clone it here."
fi

clone="git clone git@github.com:Singlespot/$name.git \"$dir\""
if [ ! -d "$dir" ]; then
  emit "Shared context not cloned: $name. Claude is working without the conventions it carries. Clone it next to this repository:
  $clone" \
    "The shared context repository $name is not cloned at $dir, $unusable $clone"
fi

# Empty when git fails, and then never equal: a directory nobody can enter
# must not pass for a clone.
top=$(git -C "$dir" rev-parse --show-toplevel 2>/dev/null)
if [ -z "$top" ] || [ "$top" != "$(cd "$dir" 2>/dev/null && pwd -P)" ]; then
  why="not a clone, not accessible, or refused by safe.directory"
  trust="git config --global --add safe.directory \"$dir\""
  emit "Shared context unusable: git does not see $dir as a clone of $name ($why). If it is not a clone, move it aside, then clone:
  $clone
If it is a clone owned by another account you trust to run code as you (its git configuration runs at every session once trusted):
  $trust" \
    "git does not see $dir as a clone of $name ($why), $unusable $clone (if $dir is not a clone, move it aside first) or, if it is a clone owned by another account they trust to run code as them (its git configuration then runs at every session): $trust"
fi

# The index comes from the working tree, whatever is checked out there. The full
# ref, because the short name becomes heads/main when a tag is called main too.
branch=$(git -C "$dir" symbolic-ref -q HEAD 2>/dev/null)
branch=${branch#refs/heads/}
default=$(git -C "$dir" symbolic-ref -q refs/remotes/origin/HEAD 2>/dev/null)
default=${default#refs/remotes/origin/}
default=${default:-main}
stray=
[ "$branch" = "$default" ] || stray=${branch:-a detached HEAD}

if [ ! -f "$index" ]; then
  pull="git -C \"$dir\" pull --ff-only"
  if [ -n "$stray" ]; then
    pull="git -C \"$dir\" switch $default && $pull"
    emit "Shared context unusable: the clone of $name is on $stray, which has no CONTEXT.md. Put it back on $default:
  $pull" \
      "The shared context repository $name is cloned at $dir but on $stray, which has no CONTEXT.md, $unusable $pull"
  fi
  emit "Shared context out of date: $name has no CONTEXT.md yet. Update it:
  $pull" \
    "The shared context repository $name is cloned at $dir but too old to have a CONTEXT.md, $unusable $pull"
fi

if [ ! -r "$index" ]; then
  fix="chmod u+r \"$index\""
  emit "Shared context unusable: $index cannot be read. Check its owner and permissions:
  $fix" \
    "$index cannot be read, $unusable $fix"
fi

# Said only off the default branch, so that the usual header, and the room, stay
# the same.
if [ -n "$stray" ]; then
  header="$header That clone is on $stray, not on $default: this index may be unmerged or outdated."
fi

# A copy of this hook that no longer matches the canonical one is out of date
# (or the canonical clone is): said once per session, with the tech-context
# link. Compared with origin/main as last fetched, not with the working tree,
# which a branch that edits the hook would make every repository differ from.
if [ "$name" = tech-context ] && [ "$event" = SessionStart ]; then
  want=$(git -C "$dir" rev-parse -q --verify origin/main:scripts/load-shared-context.sh 2>/dev/null)
  have=$(git hash-object "$0" 2>/dev/null)
  if [ -n "$want" ] && [ -n "$have" ] && [ "$want" != "$have" ]; then
    header="$header This repository's copy of the hook, $0, differs from scripts/load-shared-context.sh on tech-context's main: the copy is out of date, or the clone has not been fetched since it changed. Mention it to the user if they work on this repository's Claude Code setup."
  fi
fi

set_room
size=$(wc -c < "$index" | tr -d ' ')
if [ "$size" -le "$room" ]; then
  emit '' "$header

$(cat "$index")"
fi

# Over the room: load whole lines up to it, say where the rest is, and warn the
# user. Claude is told by additionalContext, which only it reads; an index that
# silently arrives two thirds loaded is exactly the failure this branch is here
# to report, so it goes out on systemMessage too, as the unusable-link cases
# above do. It costs the index nothing: the cap applies to each field on its
# own, measured 2026-11-24 on a SessionStart hook -- a systemMessage of 599
# characters beside an additionalContext of 9,700 arrives whole, while a single
# field of 12,000 is replaced by a file path and a 2 KB preview. So this branch
# loads exactly what it loaded before the warning existed.
warn="Shared context index truncated: $name/CONTEXT.md is $size bytes, $((size - room)) over the $room a session can inline. Claude got its first lines only; the rest never reaches it. Tighten the index to one line per entry:
  $index"
emit "$warn" "$header

$(LC_ALL=C awk -v room="$room" '{ n += length($0) + 1; if (n > room) exit; print }' "$index")

$note"
