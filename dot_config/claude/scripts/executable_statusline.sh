#!/bin/bash
# Claude Code のステータスライン。stdin で受け取る JSON から、コンテキスト・5 時間・7 日の使用率をバーで出す。
# JSON の項目: https://code.claude.com/docs/en/statusline
input=$(cat)
NOW=$(date +%s)

# --- ANSI カラー ---
CYAN='\033[36m' YELLOW='\033[33m' RED='\033[31m' GREEN='\033[32m'
MAGENTA='\033[35m' ORANGE='\033[38;5;208m' DIM='\033[2m' RESET='\033[0m'

# --- ユーティリティ関数 ---

color_for_pct() {
  if   [ "$1" -ge 90 ]; then printf '%b' "$RED"
  elif [ "$1" -ge 75 ]; then printf '%b' "$ORANGE"
  elif [ "$1" -ge 50 ]; then printf '%b' "$YELLOW"
  elif [ "$1" -ge 25 ]; then printf '%b' "$GREEN"
  else                       printf '%b' "$CYAN"; fi
}

# 20 文字のバー（1 文字 = 5%）。${bar:0:n} で切り出すと、UTF-8 でないロケールではバイト単位で切れて
# 文字化けするので、1 文字ずつ足す。
progress_bar() {
  local f=$(( ($1 + 2) / 5 )) i out=""
  [ "$f" -gt 20 ] && f=20
  [ "$f" -lt 0 ] && f=0
  for (( i = 0; i < 20; i++ )); do
    if [ "$i" -lt "$f" ]; then out+="█"; else out+="░"; fi
  done
  printf '%s' "$out"
}

# 値がまだ無いとき（最初の応答の前、サブスクリプションでないときの 5h・7d）は薄く「--」を出す
bar_line() {
  local label="$1" pct="$2"
  if [ -n "$pct" ]; then
    printf '%b%s %s %3s%%%b' "$(color_for_pct "$pct")" "$label" "$(progress_bar "$pct")" "$pct" "$RESET"
  else
    printf '%b%s ░░░░░░░░░░░░░░░░░░░░  --%%%b' "$DIM" "$label" "$RESET"
  fi
}

format_reset() {
  local epoch="$1"
  [ -n "$epoch" ] || return
  local rem=$(( epoch - NOW ))
  [ "$rem" -gt 0 ] || return
  local d=$(( rem / 86400 )) h=$(( rem % 86400 / 3600 )) m=$(( rem % 3600 / 60 ))
  if [ "$d" -gt 0 ]; then   printf ' | %d日 %2d時間 %2d分でリセット' "$d" "$h" "$m"
  elif [ "$h" -gt 0 ]; then printf ' |     %2d時間 %2d分でリセット' "$h" "$m"
  else                       printf ' |            %2d分でリセット' "$m"; fi
}

# --- stdin JSON パース ---
# 値が無い項目は空文字にする（0 にすると、まだ分からないのに 0% と表示されてしまう）
eval "$(printf '%s' "$input" | jq -r '
  def int: if . == null then "" else floor | tostring end;
  "MODEL=" + (.model.display_name // "Unknown" | @sh),
  "EFFORT=" + (.effort.level // "" | @sh),
  # used_percentage は auto-compact が始まる位置を 100% として計算される（auto-compact が有効なとき）。
  # current_usage から自分で割ると、compact の直前でも余裕があるように見え、/compact の後は 0% になる。
  "CTX_PCT=" + (.context_window.used_percentage | int),
  "FIVE_PCT=" + (.rate_limits.five_hour.used_percentage | int),
  "FIVE_RESET_EPOCH=" + (.rate_limits.five_hour.resets_at | int),
  "SEVEN_PCT=" + (.rate_limits.seven_day.used_percentage | int),
  "SEVEN_RESET_EPOCH=" + (.rate_limits.seven_day.resets_at | int)
' 2>/dev/null)"

EFFORT_STR=""
[ -n "$EFFORT" ] && EFFORT_STR=" | ${MAGENTA}Effort: ${EFFORT}${RESET}"

# --- 出力 ---
printf '%b\n' "$(bar_line "cx" "$CTX_PCT") | ${CYAN}Model: ${MODEL}${RESET}${EFFORT_STR}"
printf '%b\n' "$(bar_line "5h" "$FIVE_PCT")$(format_reset "$FIVE_RESET_EPOCH")"
printf '%b\n' "$(bar_line "7d" "$SEVEN_PCT")$(format_reset "$SEVEN_RESET_EPOCH")"
