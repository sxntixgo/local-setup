#!/usr/bin/env bash
# Claude Code status line script
# Reads JSON from stdin and prints a formatted status line

input=$(cat)

# --- Git branch ---
cwd=$(echo "$input" | jq -r '.workspace.current_dir // .cwd // empty')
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

# --- Cost (from Claude Code's actual session cost) ---
cost=$(echo "$input" | jq -r '.cost.total_cost_usd // 0')
cost_fmt=$(awk "BEGIN { printf \"\$%.4f\", $cost }")

# --- Working directory ---
home_dir="$HOME"
display_dir="${cwd/#$home_dir/\~}"

# --- Timestamp ---
timestamp=$(date +%H:%M:%S)

# --- Assemble status line ---
parts=()
[ -n "$branch" ] && parts+=(" $branch")
parts+=(" $model")
parts+=(" ${token_fmt} tokens")
parts+=(" ${cost_fmt}")
parts+=(" ${display_dir}")
parts+=(" ${timestamp}")

# Join with separator
status=""
for part in "${parts[@]}"; do
  if [ -z "$status" ]; then
    status="$part"
  else
    status="$status  |$part"
  fi
done

printf "%s\n" "$status"
