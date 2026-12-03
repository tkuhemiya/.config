#!/bin/bash
# Stands in for `rex` in leaf panes that Pi opens. leaf runs it because
# LEAF_REX names it.
#
# 1. leaf sends text to an agent with `rex block call -b <pane> write -`.
#    When <pane> is a Pi pane with an open leaf inbox, the text goes into the
#    inbox instead, and Pi lets the person choose what to send. Reviews from
#    `leaf plan` and `leaf review` (the S key) skip the inbox and go to Pi.
#    When the person closes a review without sending it, leaf's notice about
#    that is dropped, so it doesn't start the agent.
# 2. Rex panes don't get the environment of the program that opens them, so a
#    pane leaf opens with `rex split ... -- <command>` gets these settings
#    added in front of <command>.
# 3. Everything else goes to the real rex unchanged.
set -u

real=${PI_LEAF_REAL_REX:?PI_LEAF_REAL_REX names no rex}
inbox_root=${PI_LEAF_QUEUE_ROOT:-}

if [ "${1:-}" = block ] && [ "${2:-}" = call ] && [ -n "$inbox_root" ]; then
  args=("$@")
  target=""
  method=""
  for ((i = 2; i < ${#args[@]}; i++)); do
    case "${args[i]}" in
      -b) target=${args[i + 1]:-}; i=$((i + 1)) ;;
      -s) i=$((i + 1)) ;;
      *) [ -z "$method" ] && method=${args[i]} ;;
    esac
  done
  if [ "$method" = write ] && [ -n "$target" ]; then
    payload=$(cat)
    inbox="$inbox_root/${target//[^A-Za-z0-9_-]/_}"
    owner=$(cat "$inbox/owner.pid" 2>/dev/null || true)
    caller=$(ps -o args= -p "$PPID" 2>/dev/null || true)
    if [[ "$caller" =~ (^|/)leaf\ (plan|review)(\ |$) ]]; then
      [[ "$payload" == *"The review was closed without a verdict."* ]] && exit 0
    elif [ -n "$owner" ] && kill -0 "$owner" 2>/dev/null; then
      part=$(mktemp "$inbox/.part.XXXXXX") &&
        printf '%s' "$payload" >"$part" &&
        mv "$part" "$inbox/msg-$(date +%s)-$$.json" &&
        exit 0
      rm -f "$part"
    fi
    printf '%s' "$payload" | "$real" "$@"
    exit
  fi
fi

if [ "${1:-}" = split ]; then
  out=()
  added=0
  for arg in "$@"; do
    out+=("$arg")
    if [ "$arg" = -- ] && [ "$added" = 0 ]; then
      out+=(/usr/bin/env "LEAF_REX=$0" "PI_LEAF_REAL_REX=$real" "PI_LEAF_QUEUE_ROOT=$inbox_root")
      [ -n "${LEAF_AGENT_PANE:-}" ] && out+=("LEAF_AGENT_PANE=$LEAF_AGENT_PANE")
      added=1
    fi
  done
  exec "$real" "${out[@]}"
fi

exec "$real" "$@"
