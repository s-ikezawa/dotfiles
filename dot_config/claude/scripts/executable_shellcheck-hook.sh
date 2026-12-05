#!/bin/bash
# Claude Code の PostToolUse フック。Claude が Write・Edit で書いたファイルがシェルスクリプトなら
# それを shellcheck で検査し、指摘があれば終了コード 2 で Claude に返して直させる。
# シェルスクリプトとみなすのは、拡張子が .sh・.bash か、1 行目が sh・bash の shebang のもの。
# zsh は shellcheck が対応していないので見ない。chezmoi のテンプレート（.tmpl）は、展開すると
# 行番号がずれるので見ない。
set -euo pipefail

command -v shellcheck >/dev/null 2>&1 || exit 0

file=$(jq -r '.tool_input.file_path // empty')
[[ -n $file && -f $file ]] || exit 0
[[ $file == *.tmpl ]] && exit 0

args=()
first_line=$(head -n 1 -- "$file")
if [[ $first_line =~ ^#!.*[/[:space:]](ba)?sh([[:space:]]|$) ]]; then
  :
elif [[ $file == *.sh || $file == *.bash ]]; then
  # shebang が無いので、shellcheck にシェルの種類を教える
  [[ $first_line == '#!'* ]] && exit 0
  args=(--shell=bash)
else
  exit 0
fi

if ! out=$(shellcheck --format=gcc ${args[@]+"${args[@]}"} -- "$file" 2>&1); then
  printf 'shellcheck の指摘があります。直してください（誤検知なら、その行の前に # shellcheck disable=SCxxxx と理由を書く）:\n%s\n' "$out" >&2
  exit 2
fi
