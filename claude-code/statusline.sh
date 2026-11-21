#!/usr/bin/env bash
# Claude Code status line script
# Reads JSON from stdin and prints a formatted status line

input=$(cat)

# Catppuccin Mocha ANSI colors
BLUE='\033[38;2;137;180;250m'
GREEN='\033[38;2;166;227;161m'
MAUVE='\033[38;2;203;166;247m'
YELLOW='\033[38;2;249;226;175m'
PEACH='\033[38;2;250;179;135m'
TEAL='\033[38;2;148;226;213m'
TEXT='\033[38;2;205;214;244m'
OVERLAY='\033[38;2;108;112;134m'
RESET='\033[0m'

# --- Working directory ---
cwd=$(echo "$input" | jq -r '.workspace.current_dir // .cwd // empty')
home_dir="$HOME"
display_dir="${cwd/#$home_dir/~}"

# --- Git branch ---
branch=""
if [ -n "$cwd" ]; then
  branch=$(git -C "$cwd" --no-optional-locks symbolic-ref --short HEAD 2>/dev/null)
fi

# --- Model ---
model=$(echo "$input" | jq -r '.model.display_name // empty')
if [ -z "$model" ]; then
  model_id=$(echo "$input" | jq -r '.model.id // empty')
  if echo "$model_id" | grep -qi "opus"; then
    model="Opus"
  elif echo "$model_id" | grep -qi "haiku"; then
    model="Haiku"
  else
    model="Sonnet"
  fi
fi

# --- Token usage ---
total_in=$(echo "$input" | jq -r '.context_window.total_input_tokens // 0')
total_out=$(echo "$input" | jq -r '.context_window.total_output_tokens // 0')
total_tokens=$(( total_in + total_out ))

if [ "$total_tokens" -ge 1000000 ]; then
  token_fmt=$(awk "BEGIN { printf \"%.1fM\", $total_tokens/1000000 }")
elif [ "$total_tokens" -ge 1000 ]; then
  token_fmt=$(awk "BEGIN { printf \"%.1fk\", $total_tokens/1000 }")
else
  token_fmt="${total_tokens}"
fi

# --- Context usage ---
ctx_used=$(echo "$input" | jq -r '.context_window.used_percentage // 0')
if [ "$ctx_used" = "null" ] || [ -z "$ctx_used" ]; then
  ctx_used="0"
fi

# Color context usage based on percentage
if [ "$ctx_used" -ge 80 ] 2>/dev/null; then
  CTX_COLOR="$PEACH"
elif [ "$ctx_used" -ge 50 ] 2>/dev/null; then
  CTX_COLOR="$YELLOW"
else
  CTX_COLOR="$GREEN"
fi

# --- Rate limit windows ---
# format_window <json key> <label>: sets win_fmt and WIN_COLOR for one of the
# subscription usage windows (.rate_limits.*). Both keys are absent for API-key,
# Bedrock and Vertex auth, and while a window's resets_at has passed.
format_window() {
  local key="$1" label="$2"
  local pct pct_int resets remaining rem_d rem_h rem_m

  pct=$(echo "$input" | jq -r ".rate_limits.${key}.used_percentage // empty")
  if [ -z "$pct" ]; then
    win_fmt="--% ${label}"
    WIN_COLOR="$OVERLAY"
    return
  fi

  pct_int=$(printf '%.0f' "$pct")
  win_fmt="${pct_int}% ${label}"

  resets=$(echo "$input" | jq -r ".rate_limits.${key}.resets_at // empty")
  if [ -n "$resets" ]; then
    remaining=$(( resets - $(date +%s) ))
    if [ "$remaining" -gt 0 ]; then
      rem_d=$(( remaining / 86400 ))
      rem_h=$(( (remaining % 86400) / 3600 ))
      rem_m=$(( (remaining % 3600) / 60 ))
      if [ "$rem_d" -gt 0 ]; then
        win_fmt+=" (${rem_d}d${rem_h}h)"
      else
        win_fmt+=" (${rem_h}h${rem_m}m)"
      fi
    fi
  fi

  # Color based on usage
  if [ "$pct_int" -ge 80 ]; then
    WIN_COLOR="$PEACH"
  elif [ "$pct_int" -ge 50 ]; then
    WIN_COLOR="$YELLOW"
  else
    WIN_COLOR="$GREEN"
  fi
}

format_window five_hour "5h"
five_h_fmt="$win_fmt"
FIVE_H_COLOR="$WIN_COLOR"

format_window seven_day "7d"
week_fmt="$win_fmt"
WEEK_COLOR="$WIN_COLOR"

# --- Conversation (session) id ---
session_id=$(echo "$input" | jq -r '.session_id // empty')
if [ -z "$session_id" ]; then
  transcript=$(echo "$input" | jq -r '.transcript_path // empty')
  [ -n "$transcript" ] && session_id=$(basename "$transcript" .jsonl)
fi

# --- Remote control ---
# Claude Code exports CLAUDE_CODE_BRIDGE_SESSION_ID into its own environment
# while the Remote Control bridge is live and unsets it when the bridge stops,
# so a child process like this one sees the current state. The per-session
# registry mirrors the same field, as a fallback if the variable is stripped.
remote_on=""
if [ -n "$CLAUDE_CODE_BRIDGE_SESSION_ID" ]; then
  remote_on=1
elif [ -n "$session_id" ]; then
  for state in "$HOME"/.claude/sessions/*.json; do
    [ -f "$state" ] || continue
    if jq -e --arg sid "$session_id" \
      'select(.sessionId == $sid) | .bridgeSessionId // empty' "$state" >/dev/null 2>&1; then
      remote_on=1
      break
    fi
  done
fi

if [ -n "$remote_on" ]; then
  remote_fmt="remote on"
  REMOTE_COLOR="$TEAL"
else
  remote_fmt="remote off"
  REMOTE_COLOR="$OVERLAY"
fi

# --- Assemble status line ---
# Line 1: folder, branch, model, 5h + 7d usage, context usage, token usage
# Line 2: conversation id, remote control state
status=""
status+="${BLUE}${display_dir}${RESET}"
[ -n "$branch" ] && status+=" ${OVERLAY}|${RESET} ${GREEN}${branch}${RESET}"
status+=" ${OVERLAY}|${RESET} ${MAUVE}${model}${RESET}"
status+=" ${OVERLAY}|${RESET} ${FIVE_H_COLOR}${five_h_fmt}${RESET}"
status+=" ${OVERLAY}|${RESET} ${WEEK_COLOR}${week_fmt}${RESET}"
status+=" ${OVERLAY}|${RESET} ${CTX_COLOR}${ctx_used}% ctx${RESET}"
status+=" ${OVERLAY}|${RESET} ${YELLOW}${token_fmt} tokens${RESET}"

line2=""
[ -n "$session_id" ] && line2+="${OVERLAY}conversation ${RESET}${TEXT}${session_id}${RESET} ${OVERLAY}|${RESET} "
line2+="${REMOTE_COLOR}${remote_fmt}${RESET}"
status+="\n${line2}"

printf '%b\n' "$status"
