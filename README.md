# dotfiles

chezmoi + homebrewで管理しているdotfiles

## インストール

```bash
bash -c "$(curl -fsLS https://raw.githubusercontent.com/s-ikezawa/dotfiles/main/install.sh)"
```

`install.sh` は Command Line Tools を入れたあと、`chezmoi init --apply s-ikezawa` を実行する。

参考: [chezmoi のインストール方法](https://www.chezmoi.io/install/)、[chezmoi init](https://www.chezmoi.io/reference/commands/init/)

## 適用される順番

`chezmoi apply` は次の順に処理する。スクリプトは `.chezmoiscripts/` にあり、
同じ段階の中ではファイル名の順（番号順）に実行される。

| 順 | 段階 | スクリプト | 内容 | 対象 OS |
| --- | --- | --- | --- | --- |
| 1 | 配置前 | `run_once_before_01-homebrew-darwin.sh.tmpl` | [Homebrew](https://docs.brew.sh/Installation) をインストール | macOS |
| 2 | 配置 | — | dotfiles をホームディレクトリに配置 | |

- `run_once_` は一度成功すると、スクリプトの中身が変わるまで再実行されない。
- `run_onchange_` は中身（テンプレートを展開した結果）が変わったときに再実行される。
- 共通の処理（ログ出力、Homebrew の PATH 設定、sudo の認証など）は
  `.chezmoitemplates/lib.sh` にあり、各スクリプトの冒頭で `{{ template "lib.sh" }}` として展開する。

参考（chezmoi 公式ドキュメント）:

- [Use scripts to perform actions](https://www.chezmoi.io/user-guide/use-scripts-to-perform-actions/) — スクリプトの種類と実行順
- [Target types: Scripts](https://www.chezmoi.io/reference/target-types/#scripts) — `run_once_` / `run_onchange_` / `before_` / `after_` の詳細
- [.chezmoiscripts/](https://www.chezmoi.io/reference/special-directories/chezmoiscripts/) — ホームディレクトリに何も作らずにスクリプトを置く場所
- [.chezmoitemplates/](https://www.chezmoi.io/reference/special-directories/chezmoitemplates/) — `{{ template "..." }}` で読み込む共通テンプレートの置き場所

## OS 専用のスクリプト

特定の OS でだけ動かすスクリプトは、ファイル名の末尾（`.sh` の直前）に `-<OS>` を付ける。

```
.chezmoiscripts/run_once_before_01-homebrew-darwin.sh.tmpl   # macOS だけで実行
.chezmoiscripts/run_once_before_02-xxx-linux.sh.tmpl         # Linux だけで実行
.chezmoiscripts/run_once_before_03-xxx.sh.tmpl               # すべての OS で実行
```

chezmoi 自体にはファイル名で OS を判定する機能は無いため、`.chezmoiignore` で
他の OS 用のスクリプトを除外して実現している。OS 名は `.chezmoi.os` の値
（`darwin` / `linux` / `windows`）に合わせる。

- 新しい OS を対象に加えるときは、`.chezmoiignore` にその OS の除外ルールも足す。
- `.chezmoiscripts/darwin/` のようにフォルダで分けないのは、実行順がフォルダを含めた
  パスの順になり、番号どおりに並ばなくなるため。
- 公式ドキュメントでは、スクリプト全体を `{{ if eq .chezmoi.os "darwin" }}` で囲む方法が
  紹介されている（テンプレートの展開結果が空のスクリプトは実行されない）。
  このリポジトリでは、どの OS 向けかをファイル名で一目で分かるようにするため
  `.chezmoiignore` の方法を使っている。

参考（chezmoi 公式ドキュメント）:

- [.chezmoiignore](https://www.chezmoi.io/reference/special-files/chezmoiignore/) — テンプレートとして解釈されるので、マシンごとに除外するものを変えられる
- [Manage machine-to-machine differences](https://www.chezmoi.io/user-guide/manage-machine-to-machine-differences/) — OS などマシンごとの違いの扱い方
- [Template variables](https://www.chezmoi.io/reference/templates/variables/) — `.chezmoi.os` などテンプレートで使える変数
