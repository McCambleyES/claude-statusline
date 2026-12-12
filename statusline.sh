#!/bin/bash
# Two-line "vital signs" status line for Claude Code.
# Line 1: chat name, model, effort, context %, (tokens in context)
# Line 2: 5-hour and 7-day usage bars, directory · git branch
# Directory is shown relative to STATUSLINE_ROOT when it is set (for example ~/dev),
# otherwise as a path with ~ for your home folder.
ROOT="${STATUSLINE_ROOT/#\~/$HOME}"
input=$(cat)
# Keep the last input so field names can be checked.
printf '%s' "$input" > "$HOME/.claude/statusline-last.json"

j() { printf '%s' "$input" | /usr/bin/jq -r "$1 // empty" 2>/dev/null; }

dir=$(j '.workspace.current_dir // .cwd')
model=$(j '.model.display_name // .model.id')
pct=$(j '.context_window.used_percentage')
size=$(j '.context_window.context_window_size')
effort=$(j '.effort.level')
name=$(j '.session_name')
used=$(j '.context_window.current_usage | if type=="object" then ((.input_tokens//0)+(.cache_creation_input_tokens//0)+(.cache_read_input_tokens//0)) else empty end')
if [ -z "$used" ] && [ -n "$pct" ] && [ -n "$size" ]; then
  used=$(/usr/bin/jq -n "$pct*$size/100|round")
fi
five=$(j '.rate_limits.five_hour.used_percentage')
seven=$(j '.rate_limits.seven_day.used_percentage')

branch=""
if [ -n "$dir" ]; then
  branch=$(git -C "$dir" symbolic-ref --short HEAD 2>/dev/null || git -C "$dir" rev-parse --short HEAD 2>/dev/null)
fi

R=$'\e[0m'; DIM=$'\e[2m'; CYAN=$'\e[36m'; MAG=$'\e[35m'; GRN=$'\e[32m'; YEL=$'\e[33m'; RED=$'\e[31m'

# Colour by how full something is: green < 50, yellow < 80, red otherwise.
heat() { awk -v p="${1:-0}" 'BEGIN{ if (p<50) print "g"; else if (p<80) print "y"; else print "r" }'; }
col() { case $(heat "$1") in g) printf '%s' "$GRN";; y) printf '%s' "$YEL";; *) printf '%s' "$RED";; esac; }

bar() {
  local p=${1:-0} n filled="" empty="" i
  n=$(awk -v p="$p" 'BEGIN{ n=int(p/10+0.5); if(n>10)n=10; if(n<0)n=0; print n }')
  for ((i=0;i<n;i++)); do filled+="━"; done
  for ((i=n;i<10;i++)); do empty+="─"; done
  printf '%s%s%s%s%s' "$(col "$p")" "$filled" "$DIM" "$empty" "$R"
}

k() { awk -v n="${1:-0}" 'BEGIN{ if (n<1000) printf "%d", n; else { v=n/1000; if (v==int(v)) printf "%dk", v; else printf "%.1fk", v } }'; }

line1=()
[ -n "$name" ] && line1+=("${CYAN}${name}${R}")
[ -n "$model" ] && line1+=("${MAG}${model}${R}")
[ -n "$effort" ] && line1+=("${MAG}${effort}${R}")
[ -n "$pct" ] && line1+=("${DIM}$(awk -v p="$pct" 'BEGIN{printf "%.1f%%", p}')${R}")
[ -n "$used" ] && line1+=("${DIM}($(k "$used"))${R}")

line2=()
[ -n "$five" ] && line2+=("${DIM}5h${R} $(bar "$five")  ")
[ -n "$seven" ] && line2+=("${DIM}7d${R} $(bar "$seven")")
ROOT="${ROOT%/}"
loc="$dir"
if [ -n "$ROOT" ] && [ "$dir" = "$ROOT" ]; then loc="${ROOT##*/}"
elif [ -n "$ROOT" ] && [ "${dir#"$ROOT"/}" != "$dir" ]; then loc="${dir#"$ROOT"/}"
elif [ "$dir" = "$HOME" ] || [ "${dir#"$HOME"/}" != "$dir" ]; then loc="~${dir#"$HOME"}"
fi
[ -n "$branch" ] && loc="${loc:+$loc · }$branch"
[ -n "$loc" ] && line2+=("  ${DIM}${loc}${R}")

printf '%s\n' "${line1[*]:-no data yet}"
[ ${#line2[@]} -gt 0 ] && printf '%s\n' "${line2[*]}"
exit 0
