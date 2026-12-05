# このファイルのルール

- 書くのは「この行が無いと Claude Code が間違えること」だけ。Claude Code 自身が知っていることは書かない。
- 行を足すときも見直すときも、行ごとに「無いと間違えるか？」を確かめて、間違えないなら書かない・消す。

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
