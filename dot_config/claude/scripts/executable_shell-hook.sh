#!/bin/bash
# Claude Code の PostToolUse フック。Claude が Write・Edit で書いたファイルがシェルスクリプトなら、
#   1. shfmt で整形する（書き方の設定は .editorconfig から読む）
#   2. shellcheck で検査し、指摘があれば終了コード 2 で Claude に返して直させる
# シェルスクリプトとみなすのは、拡張子が .sh・.bash か、1 行目が sh・bash の shebang のもの。
# zsh は shellcheck が対応していないので見ない。chezmoi のテンプレート（.tmpl）は、{{ }} があって
# shfmt が読めず、展開すると shellcheck の行番号がずれるので見ない。
set -euo pipefail

file=$(jq -r '.tool_input.file_path // empty')
[[ -n $file && -f $file ]] || exit 0
[[ $file == *.tmpl ]] && exit 0

shell_args=()
first_line=$(head -n 1 -- "$file")
if [[ $first_line =~ ^#!.*[/[:space:]](ba)?sh([[:space:]]|$) ]]; then
  :
elif [[ $file == *.sh || $file == *.bash ]]; then
  # shebang が無いので、shellcheck にシェルの種類を教える
  [[ $first_line == '#!'* ]] && exit 0
  shell_args=(--shell=bash)
else
  exit 0
fi

# .editorconfig があるプロジェクトでだけ整形する。無いと shfmt はタブで字下げするので、
# 書き方を決めていないほかのプロジェクトのスクリプトを勝手に書き換えてしまう。
has_editorconfig() {
  local dir
  dir=$(dirname -- "$1")
  while :; do
    [[ -f $dir/.editorconfig ]] && return 0
    [[ $dir == / ]] && return 1
    dir=$(dirname -- "$dir")
  done
}
if command -v shfmt >/dev/null 2>&1 && has_editorconfig "$file"; then
  # 構文エラーで整形できないときは、下の shellcheck が同じ間違いを指摘する
  shfmt --write -- "$file" >/dev/null 2>&1 || true
fi

command -v shellcheck >/dev/null 2>&1 || exit 0
if ! out=$(shellcheck --format=gcc ${shell_args[@]+"${shell_args[@]}"} -- "$file" 2>&1); then
  printf 'shellcheck の指摘があります。直してください（誤検知なら、その行の前に # shellcheck disable=SCxxxx と理由を書く）:\n%s\n' "$out" >&2
  exit 2
fi
