# このファイルのルール

- 書くのは「この行が無いと Claude Code が間違えること」だけ。Claude Code 自身が知っていることは書かない。
- 行を足すときも見直すときも、行ごとに「無いと間違えるか？」を確かめて、間違えないなら書かない・消す。

# シェルコマンド

- 次のコマンドは Homebrew でインストールした GNU 版なので、GNU 形式で書く。
  - coreutils: ls・cp・mv・rm・date・stat・readlink・sort・head・tail・wc など
  - gnu-sed: sed
  - gawk: awk
  - gnu-tar: tar
  - make: make
  - findutils: find・xargs
  - grep: grep・egrep・fgrep
  - diffutils: diff・cmp

# Git

- git の履歴を AI の文脈として残すため、PR は squash せずにマージする。squash や履歴の書き換えをすすめず、コミットは変更ごとに分けて、メッセージに理由を書く。
