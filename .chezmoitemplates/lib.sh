# 共通ヘルパ。各スクリプト冒頭の template 呼び出しでここが展開される。
# -E: 関数・コマンド置換の中で失敗したときも ERR trap を動かして、失敗箇所を表示する。
set -Eeuo pipefail

trap 'printf "\033[1;31mFAIL\033[0m %s:%s: %s\n" "${BASH_SOURCE[0]##*/}" "$LINENO" "$BASH_COMMAND" >&2' ERR

# mise と Claude Code のインストーラーが入れる ~/.local/bin を PATH に載せる。
# 初回は dotfiles（.zshenv など）を配置する前にスクリプトが走るため、ここで明示する。
export PATH="${HOME}/.local/bin:${PATH}"

log()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
skip() { printf '\033[1;33m--\033[0m  %s\n' "$*"; }

# Homebrew を PATH に載せる(Apple Silicon 前提)。
load_brew() {
  command -v brew >/dev/null 2>&1 && return 0
  [[ -x /opt/homebrew/bin/brew ]] || return 1
  eval "$(/opt/homebrew/bin/brew shellenv)"
}

# sudo の認証を済ませ、スクリプトが終わるまで延長し続ける。引数は認証が要る理由（ログ用）。
# sudo はパスワードを stdin ではなく /dev/tty から読むので、stdin がパイプでも入力できる。
ensure_sudo() {
  if ! sudo -n true 2>/dev/null; then
    log "sudo の認証（$1）"
    if ! sudo -v; then
      echo "sudo の認証に失敗しました。管理者アカウントで実行してください。" >&2
      exit 1
    fi
  fi

  # 時間のかかる処理の途中で sudo のタイムアウト（既定 5 分）で認証が切れないよう、
  # 呼び出し元のスクリプトが終わるまで延長し続ける。
  # 入出力を切り離しているのは、この裏プロセス（と子の sleep）が chezmoi の
  # 出力パイプを掴んだままになり、スクリプト終了後も待たされるのを防ぐため。
  while kill -0 "$$" 2>/dev/null && sudo -n true 2>/dev/null; do sleep 30; done \
    </dev/null >/dev/null 2>&1 &
  _sudo_keepalive_pid=$!
  # 先に子（sleep）を落としてから親を落とす。逆にすると子が孤児になって残る。
  trap 'pkill -P "${_sudo_keepalive_pid}" 2>/dev/null; kill "${_sudo_keepalive_pid}" 2>/dev/null; true' EXIT
}
