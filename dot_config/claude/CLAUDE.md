# シェルコマンド

- macOS でも GNU 版のコマンドが BSD 版より優先される（PATH の先頭側に Homebrew の gnubin がある）。
  対象は coreutils（ls・cp・date・stat・readlink など）・sed・awk（gawk）・tar・make・find・xargs・grep・diff。
- コマンドは macOS 向けの BSD 形式ではなく GNU 形式で書く。
  例: `sed -i 's/a/b/' file`（BSD 形式の `sed -i '' ...` は失敗する）、`date -d`、`stat -c`、`readlink -f`。
- Bash ツールの grep・find は Claude Code に組み込みの ugrep・bfs に置き換わっている。どちらも GNU 互換のオプションが使える。
- Bash ツールの PATH はセッション開始時に固定される。GNU 版のはずなのに挙動が違うときは `command -v <コマンド>` と `<コマンド> --version` で確かめる。
