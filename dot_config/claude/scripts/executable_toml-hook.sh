#!/bin/bash
# Claude Code の PostToolUse フック。Claude が Write・Edit で書いた TOML ファイル（.toml）を、
#   1. tombi で整形する（tombi の設定ファイルがあるプロジェクトだけ）
#   2. tombi で検査する。構文の間違いや、JSON Schema にない設定名・違う型の値を見つける。
#      エラーは終了コード 2 で Claude に返して直させ、警告（古い書き方など）は伝えるだけにする
# chezmoi のテンプレート（.tmpl）は {{ }} があって読めないので見ない。
set -euo pipefail

command -v tombi >/dev/null 2>&1 || exit 0

file=$(jq -r '.tool_input.file_path // empty')
[[ -n $file && -f $file && $file == *.toml ]] || exit 0

# tombi は設定ファイルを今いるフォルダから上へ探すので、ファイルのあるフォルダで動かす
cd -- "$(dirname -- "$file")"
name=$(basename -- "$file")

# 設定ファイルが無いと、tombi は既定の書き方で整形する（行末のコメントの揃えも崩す）。
# 書き方を決めていないほかのプロジェクトのファイルを勝手に書き換えないよう、整形しない。
has_tombi_config() {
  local dir=$PWD
  while :; do
    [[ -f $dir/.tombi.toml || -f $dir/tombi.toml || -f $dir/.config/tombi.toml ]] && return 0
    [[ -f $dir/pyproject.toml ]] && grep -q '^\[tool\.tombi' "$dir/pyproject.toml" && return 0
    [[ $dir == / ]] && return 1
    dir=$(dirname -- "$dir")
  done
}
if has_tombi_config; then
  # 構文エラーで整形できないときは、下の検査が同じ間違いを指摘する
  NO_COLOR=1 tombi format --quiet -- "$name" >/dev/null 2>&1 || true
fi

if ! out=$(NO_COLOR=1 tombi lint -- "$name" 2>&1); then
  printf 'tombi の検査でエラーがあります。直してください:\n%s\n' "$out" >&2
  exit 2
fi

# 警告だけなら、止めずに Claude に伝える
if grep -q 'Warning' <<<"$out"; then
  jq -n --arg msg "tombi の検査で警告があります（${file}）:"$'\n'"$out" \
    '{hookSpecificOutput: {hookEventName: "PostToolUse", additionalContext: $msg}}'
fi
