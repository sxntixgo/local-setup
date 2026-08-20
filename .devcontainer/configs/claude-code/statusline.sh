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

# --- Cost ---
cost=$(echo "$input" | jq -r '.cost.total_cost_usd // 0')
cost_fmt=$(awk "BEGIN { printf \"\$%.4f\", $cost }")

# --- Rate limits (5h session window) ---
five_h=$(echo "$input" | jq -r '.rate_limits.five_hour.used_percentage // empty')
five_h_resets=$(echo "$input" | jq -r '.rate_limits.five_hour.resets_at // empty')
if [ -n "$five_h" ]; then
  five_h_int=$(printf '%.0f' "$five_h")
  if [ -n "$five_h_resets" ] && [ "$five_h_resets" != "null" ]; then
    remaining=$(( five_h_resets - $(date +%s) ))
    if [ "$remaining" -gt 0 ]; then
      rem_h=$(( remaining / 3600 ))
      rem_m=$(( (remaining % 3600) / 60 ))
      five_h_fmt="${five_h_int}% 5h (${rem_h}h${rem_m}m)"
    else
      five_h_fmt="${five_h_int}% 5h"
    fi
  else
    five_h_fmt="${five_h_int}% 5h"
  fi

  # Color based on usage
  if [ "$five_h_int" -ge 80 ]; then
    FIVE_H_COLOR="$PEACH"
  elif [ "$five_h_int" -ge 50 ]; then
    FIVE_H_COLOR="$YELLOW"
  else
    FIVE_H_COLOR="$GREEN"
  fi
else
  five_h_fmt="--% 5h"
  FIVE_H_COLOR="$OVERLAY"
fi

# --- Timestamp ---
timestamp=$(date +%H:%M:%S)

# --- Conversation (session) id ---
session_id=$(echo "$input" | jq -r '.session_id // empty')
if [ -z "$session_id" ]; then
  transcript=$(echo "$input" | jq -r '.transcript_path // empty')
  [ -n "$transcript" ] && session_id=$(basename "$transcript" .jsonl)
fi

# --- Assemble status line ---
# Line 1: folder, branch, model, context usage, 5h usage, token usage, cost, time
# Line 2: conversation id
status=""
status+="${BLUE}${display_dir}${RESET}"
[ -n "$branch" ] && status+=" ${OVERLAY}|${RESET} ${GREEN}${branch}${RESET}"
status+=" ${OVERLAY}|${RESET} ${MAUVE}${model}${RESET}"
status+=" ${OVERLAY}|${RESET} ${CTX_COLOR}${ctx_used}% ctx${RESET}"
status+=" ${OVERLAY}|${RESET} ${FIVE_H_COLOR}${five_h_fmt}${RESET}"
status+=" ${OVERLAY}|${RESET} ${YELLOW}${token_fmt} tokens${RESET}"
status+=" ${OVERLAY}|${RESET} ${PEACH}${cost_fmt}${RESET}"
status+=" ${OVERLAY}|${RESET} ${TEAL}${timestamp}${RESET}"

[ -n "$session_id" ] && status+="\n${OVERLAY}conversation ${RESET}${TEXT}${session_id}${RESET}"

printf '%b\n' "$status"
