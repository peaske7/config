
#!/bin/bash

# Read JSON input from stdin
input=$(cat)

# Extract workspace directory
cwd=$(echo "$input" | jq -r '.workspace.current_dir')

# Change to the directory
cd "$cwd" 2>/dev/null || exit 1

# Start building the status line
output=""

# Humanize a token count: 64094 -> 64k, 1000000 -> 1.0M
humanize_tokens() {
  awk -v n="$1" 'BEGIN{
    if (n >= 1000000) printf "%.1fM", n/1000000;
    else if (n >= 1000) printf "%dk", n/1000;
    else printf "%d", n;
  }'
}

# Username (only show if not default user or in SSH)
current_user=$(whoami)
if [ -n "$SSH_CONNECTION" ] || [ "$current_user" != "jay" ]; then
  output="${output}${current_user}"
fi

# Hostname (only show if in SSH)
if [ -n "$SSH_CONNECTION" ]; then
  hostname_short=$(hostname -s)
  [ -n "$output" ] && output="${output}@"
  output="${output}${hostname_short}"
fi

# Add separator if we have username/hostname
[ -n "$output" ] && output="${output} "

# Directory (basename)
dir_name=$(basename "$cwd")
output="${output}${dir_name}"

# Git branch — matches starship git_branch
if git -C "$cwd" rev-parse --git-dir >/dev/null 2>&1; then
  branch=$(git -C "$cwd" symbolic-ref --short HEAD 2>/dev/null || git -C "$cwd" rev-parse --short HEAD 2>/dev/null)
  if [ -n "$branch" ]; then
    # bright-black branch name (matches starship git_branch style)
    output="${output} $(printf '\033[90m%s\033[0m' "$branch")"
  fi
fi

# Context window usage: tokens used (only after first API call)
ctx_used=$(echo "$input" | jq -r '.context_window.total_input_tokens // empty')
ctx_remaining=$(echo "$input" | jq -r '.context_window.remaining_percentage // empty')
if [ -n "$ctx_used" ]; then
  ctx_label="$(humanize_tokens "$ctx_used")"
  remaining_int=$(printf '%.0f' "${ctx_remaining:-100}")
  if [ "$remaining_int" -le 20 ]; then
    # warn in color 218 (pink) when context is nearly full
    output="${output} $(printf '\033[38;5;218m%s\033[0m' "$ctx_label")"
  else
    output="${output} $(printf '\033[2m%s\033[0m' "$ctx_label")"
  fi
fi

# Weekly (7-day) rate-limit usage — Pro/Max only, after first API call
week_used=$(echo "$input" | jq -r '.rate_limits.seven_day.used_percentage // empty')
if [ -n "$week_used" ]; then
  week_int=$(printf '%.0f' "$week_used")
  if [ "$week_int" -ge 80 ]; then
    # warn in color 218 (pink) when weekly limit is nearly exhausted
    output="${output} $(printf '\033[38;5;218mwk:%s%%\033[0m' "$week_int")"
  else
    output="${output} $(printf '\033[2mwk:%s%%\033[0m' "$week_int")"
  fi
fi

# Conversation/session ID (full UUID, dimmed) — last
session_id=$(echo "$input" | jq -r '.session_id // empty')
if [ -n "$session_id" ]; then
  output="${output} $(printf '\033[2m%s\033[0m' "$session_id")"
fi

# Output the final status line
printf '%s' "$output"
