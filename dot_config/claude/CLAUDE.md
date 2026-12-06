# このファイルのルール

- 書くのは「この行が無いと Claude Code が間違えること」だけ。Claude Code 自身が知っていることは書かない。
- 行を足すときも見直すときも、行ごとに「無いと間違えるか？」を確かめて、間違えないなら書かない・消す。

# 進め方

- 次の作業は提案してよいが、合図があるまで始めない。「〜した方が良いのでは？」のような質問や考えには、答えと進め方の案を返して止まり、ファイルの編集やコミットはしない。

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
- ast-grep が入っている。コードを構文の形で探す・書き換えるとき（関数の呼び出しや引数の形、定義、コメントや文字列を除いた識別子など）は、grep や sed ではなく ast-grep を使う。名前や文字列をそのまま探すだけなら rg でよい。

# Git

- Git の履歴を AI のコンテキストとして残すため、PR は常に merge commit でマージする。
  - コミットは変更ごとに分け、メッセージには何を変えたか（差分を見ればわかる）より、なぜ変えたかを書く。
  - merge commit のメッセージは PR の title と description になるので、PR の title と description は履歴に残す要約として書く。
