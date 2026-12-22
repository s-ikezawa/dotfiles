---
name: create-pull-request
description: Pull Requestのタイトルと本文を、1分で読める決まった型（Why / What changed / Scope / Tradeoffs / Blast Radius / Verification）で書いて開く。PRを作る・開く・出すとき、PRの説明文を書く・直すときに使う。
---

# Pull Requestを作る

関係のない変更は混ぜない。まだpushしていないコミットは、それぞれ単独でマージできる単位にまとめ直す。続きの作業は、前のPRのブランチをbaseにした別のPRにする。

**タイトル**: `type(scope): subject`。変更の中心になるシンボルがあれば、その名前を入れる。

**本文**: レビュアーが1分で読めるブリーフィング。[template.md](template.md)の見出しをこの順番で使い、40行未満にする。書くことが無い見出しは消す。リポジトリにPRのテンプレートがあれば、そちらを使う。

- 見出しは`template.md`のまま、subjectと本文は日本語（本文はですます調）で書く。既存のPRがほかの言語なら、それに合わせる。
- 1文には1つのことだけを書く。シンボル・ファイル・フラグ・コマンドは、言い換えずに実際の名前で書く。
- 作業のログ、SHAの一覧、計測値の表は貼らずにリンクする。

`Blast Radius`と`Verification`は、書く前に実際に動かして確かめる。確かめられなかったことは「未確認」と書く。
