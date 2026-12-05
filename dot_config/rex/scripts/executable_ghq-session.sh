#!/bin/bash
# ghq のリポジトリを fzf で選び、そのリポジトリの Rex のセッションに切り替える。セッションが無ければ作る。
# init.lua の ghq_session アクションが、浮かぶペインの中で実行する。
#
# 使い方: ghq-session.sh <クライアントの ID>
#   セッションを切り替えるのは Rex のアプリ（クライアント）なので、どのクライアントかを受け取る。
# セッション名は owner/repo（例 s-ikezawa/dotfiles）。ホスト名（github.com）は付けない。
set -euo pipefail

client="$1"
root=$(ghq root)

# esc・ctrl+c で抜けたときは何もしない
repo=$(ghq list | fzf \
  --prompt 'repo> ' \
  --preview "bat --color=always --style=plain $root/{}/README.md 2>/dev/null || eza -la --color=always $root/{}" \
  --preview-window 'right,60%') || exit 0

label=${repo#*/}   # github.com/owner/repo → owner/repo
dir="$root/$repo"

session_id=$(rex session ls --json |
  jq -r --arg label "$label" 'first(.sessions[] | select(.label == $label) | .session_id) // empty')
if [ -z "$session_id" ]; then
  session_id=$(rex new "$label" --cwd "$dir" --json | jq -r '.session_id')
fi

# 失敗すると浮かぶペインがすぐ閉じてエラーが読めないので、キーを押すまで待つ。
# Rex のアプリの Remote Control（Settings → General）がオフだと、ここで失敗する。
# `do` は rex のサブコマンドで、シェルの do ではない
# shellcheck disable=SC1010
if ! rex -C "$client" do session.select session_id="$session_id"; then
  read -r -n 1 -s -p 'セッションに切り替えられませんでした。何かキーを押すと閉じます。'
fi
