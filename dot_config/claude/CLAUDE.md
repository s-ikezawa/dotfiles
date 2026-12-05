# シェルコマンド

- macOS でも、次のコマンドは GNU 版が BSD 版より優先される（PATH の先頭側に Homebrew の gnubin がある）。
  - coreutils: ls・cp・mv・rm・date・stat・readlink・sort・head・tail・wc など
  - gnu-sed: sed
  - gawk: awk
  - gnu-tar: tar
  - make: make
  - findutils: find・xargs
  - grep: grep・egrep・fgrep
  - diffutils: diff・cmp
- コマンドは macOS 向けの BSD 形式ではなく GNU 形式で書く。
  - `sed -i 's/a/b/' file`（BSD 形式の `sed -i '' ...` は失敗する）
  - `date -d`・`stat -c`・`readlink -f`
- Bash ツールの grep・find は Claude Code 組み込みの ugrep・bfs に置き換わっている。どちらも GNU 互換のオプションが使える。
- Bash ツールの PATH はセッション開始時に固定される。GNU 版のはずなのに挙動が違うときは、次で確かめる。
  - `command -v <コマンド>`
  - `<コマンド> --version`
