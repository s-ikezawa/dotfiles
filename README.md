# dotfiles

chezmoi + homebrewで管理しているdotfiles

## インストール

**実行する前に、App Store に Apple アカウントでサインインしておく。** Xcode を App Store（mas）から入れるため。
サインインしていないと Xcode のインストールで止まるので、サインインしてから `chezmoi apply` をやり直す。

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
| 1 | 配置前 | `run_once_before_01-homebrew.sh.tmpl` | [Homebrew](https://docs.brew.sh/Installation) をインストール | macOS |
| 2 | 配置前 | `run_once_before_02-mise.sh.tmpl` | [mise](https://mise.jdx.dev/installing-mise.html) をインストール（`~/.local/bin/mise`） | 共通 |
| 3 | 配置前 | `run_once_before_03-claude-code.sh.tmpl` | [Claude Code](https://code.claude.com/docs/en/setup) をインストール（設定の置き場所は `~/.config/claude`） | 共通 |
| 4 | 配置前 | `run_once_before_04-rosetta.sh.tmpl` | [Rosetta](https://support.apple.com/en-us/102527) をインストール（Colima で amd64 のイメージを速く動かすため） | macOS（Apple Silicon） |
| 5 | 配置 | — | dotfiles をホームディレクトリに配置 | |
| 6 | 配置後 | `run_onchange_after_01-mise-bootstrap.sh.tmpl` | mise の `[tools]` → App Store のアプリ（Xcode。ライセンスへの同意と初回セットアップも行う）→ Homebrew のパッケージと macOS の設定（`mise bootstrap`）。`conf.d` を変えると再実行される | 共通（App Store と Xcode は macOS） |

- `run_once_` は一度成功すると、スクリプトの中身が変わるまで再実行されない。
- `run_onchange_` は中身（テンプレートを展開した結果）が変わったときに再実行される。
- 共通の処理（ログ出力、`~/.local/bin` と Homebrew の PATH 設定、sudo の認証など）は
  `.chezmoitemplates/lib.sh` にあり、各スクリプトの冒頭で `{{ template "lib.sh" }}` として展開する。

参考（chezmoi 公式ドキュメント）:

- [Use scripts to perform actions](https://www.chezmoi.io/user-guide/use-scripts-to-perform-actions/) — スクリプトの種類と実行順
- [Target types: Scripts](https://www.chezmoi.io/reference/target-types/#scripts) — `run_once_` / `run_onchange_` / `before_` / `after_` の詳細
- [.chezmoiscripts/](https://www.chezmoi.io/reference/special-directories/chezmoiscripts/) — ホームディレクトリに何も作らずにスクリプトを置く場所
- [.chezmoitemplates/](https://www.chezmoi.io/reference/special-directories/chezmoitemplates/) — `{{ template "..." }}` で読み込む共通テンプレートの置き場所

## mise の設定ファイル

mise の設定は `~/.config/mise/conf.d/` に用途ごとに分けて置く。mise は `conf.d/*.toml` を名前順に読む。

| ファイル | 内容 |
| --- | --- |
| `00-settings.toml` | mise 本体の設定（GitHub API のトークンを gh から取る） |
| `10-tools.toml` | mise で入れる CLI（`[tools]`） |
| `20-packages.toml` | Homebrew・App Store で入れるもの（`[bootstrap.packages]`。macOS のみ） |
| `30-macos.toml` | macOS の設定（`[bootstrap.settings.macos]`） |
| `40-tasks.toml` | タスク（`mise run up` でまとめて更新、`mise run completions` で zsh の補完を書き出す） |

`~/.config/mise/miserc.toml` では、このリポジトリの `dot_config/mise/`（配置前のソース）を mise に読ませないようにしている。
mise は今いるフォルダから親へ `mise/conf.d/*.toml` を探すので、リポジトリの `dot_config/` の下に cd すると
ソースの設定を拾い、trust を求められてエラーになるため。

`~/.config/mise/config.toml` は置かない。`mise use -g` などを実行すると `config.toml` が作られるが、
そこに書かれたものは chezmoi の管理外になるので、残したいものは `conf.d/` のファイルに書き写す。

参考（mise 公式ドキュメント）:

- [Configuration: Split config with conf.d](https://mise.jdx.dev/configuration.html) — `conf.d` の読み込み順
- [Dev tools](https://mise.jdx.dev/dev-tools/) — `[tools]`
- [Bootstrap: Packages](https://mise.jdx.dev/bootstrap/packages/) — `[bootstrap.packages]`（`brew:` / `brew-cask:` / `mas:`）
- [Bootstrap: macOS defaults](https://mise.jdx.dev/bootstrap/macos-defaults.html) — `[bootstrap.settings.macos]`
- [Tasks](https://mise.jdx.dev/tasks/) — `[tasks]`
- [Bootstrap: Packages / mas](https://mise.jdx.dev/bootstrap/packages/mas.html) — App Store のアプリ。サインインが必要で、Xcode のライセンスへの同意はしない
- [Configuration: .miserc.toml](https://mise.jdx.dev/configuration.html) — `ignored_config_paths`

## zsh の設定ファイル

zsh の設定ファイルは `~/.config/zsh` にまとめる（`ZDOTDIR=~/.config/zsh`）。

| ファイル | 内容 |
| --- | --- |
| `~/.zshenv` | `ZDOTDIR` を設定し、`~/.config/zsh/.zshenv` を読み込むだけ |
| `~/.config/zsh/.zshenv` | 環境変数（XDG Base Directory、Terminal.app のセッションの無効化、`CLAUDE_CONFIG_DIR`、DB クライアントの履歴、Docker、Android の SDK、言語のパッケージマネージャーと REPL の履歴などの置き場所、1Password の SSH エージェント、Homebrew、PATH） |
| `~/.config/zsh/.zprofile` | ログインシェルで PATH の並び順を戻す（下記） |
| `~/.config/zsh/.zshrc` | 対話シェルの設定（履歴、キー操作と行の編集、`mise activate`、補完、fzf、プロンプト、eza・zoxide、入力の補助） |

zsh が作るファイルも XDG Base Directory に合わせて置く。

| ファイル | 置き場所 | 既定の場所 |
| --- | --- | --- |
| 履歴 | `~/.local/state/zsh/history` | `~/.config/zsh/.zsh_history`（`/etc/zshrc` が設定） |
| 補完の索引 | `~/.cache/zsh/zcompdump-<zsh のバージョン>` | `~/.config/zsh/.zcompdump` |
| 補完候補のキャッシュ | `~/.cache/zsh/zcompcache` | `~/.config/zsh/.zcompcache` |

Terminal.app のセッションの復元（`~/.config/zsh/.zsh_sessions`）は、置き場所を変えられないので
`.zshenv` の `SHELL_SESSIONS_DISABLE=1` で無効にしている。`/etc/zshrc` から読まれるため `.zshrc` では間に合わない。

macOS の `/bin/zsh` は Homebrew の補完（`/opt/homebrew/share/zsh/site-functions`）を読まないので、`.zshrc` で `fpath` に足している。
zsh に無いコマンド（go・node・shellcheck、macOS の diskutil など）の補完は zsh-completions で足し、その後ろに置く。
Homebrew の `share` はグループも書き込めて compinit が読み込みを拒むので、bootstrap で `chmod go-w` している。

mise は Homebrew と違ってツールの補完を入れないので、`mise run completions` でツールが出す補完（と zoxide・ghq に
同梱のもの）を `~/.local/share/zsh/site-functions` に書き出し、`fpath` の先頭に足している。`mise run up` の最後と、
chezmoi apply で mise の設定が変わったとき（`run_onchange_after_01-mise-bootstrap`）に作り直す。

fzf は `.zshrc` で zsh 用のキーを読み込み、ファイル・フォルダの一覧は fd で出す。

| キー・コマンド | 動作 |
| --- | --- |
| `ctrl+t` | ファイルを選んで入力行に入れる（fd） |
| `ctrl+r` | 履歴を検索する |
| `alt+c` | フォルダを選んで移動する（fd）。ターミナルで Option キーを Meta として送る設定が要る |
| `rgf [検索語]` | ファイルの中身を rg で検索し、選んだ行を nvim で（読むだけの状態で）開く。入力を変えるたびに rg で検索し直す |

キー操作は emacs 風に固定している（`bindkey -e`）。zsh は `EDITOR` に「vi」が含まれると vi モードを選ぶので、
`EDITOR` が nvim-edit だと何もしなければ vi モードになり、ctrl+a・ctrl+e や Rex で使う ctrl+q（push-line）が効かない。

| キー・コマンド | 動作 |
| --- | --- |
| `Tab` | 候補が 2 つ以上なら fzf で選ぶ（fzf-tab）。`<` `>` で種類を切り替え、`cd`・`z` ではフォルダの中身を横に出す |
| `→`・`ctrl+e` | 薄く出ている履歴からの続き（zsh-autosuggestions）を確定する |
| `ctrl+w` | 1 単語消す。`/` は単語に含めないので、パスを 1 段ずつ消せる |
| `ctrl+x ctrl+e` | 入力中のコマンドを nvim-edit で編集する |
| `cd -<Tab>` | 前にいたフォルダを選んで戻る（`auto_pushd`） |
| `z <名前の一部>`・`zi` | よく行くフォルダへ移る（zoxide。`zi` は fzf で選ぶ） |
| `ls`・`ll`・`la`・`tree` | eza で一覧を出す（`ll`・`la` は git の状態とアイコン付き） |

入力中のコマンドには zsh-syntax-highlighting で色を付ける（無いコマンドは赤）。補完は大文字と小文字を区別しない。
eza・zoxide・fzf-tab・autosuggestions・syntax-highlighting は、Claude Code の中（`CLAUDECODE` があるとき）では読み込まない。
Claude Code は `.zshrc` を読んで alias や関数を取り込むので、そのままだと Claude Code の `ls` が GNU 版でなく eza になり、
Claude Code が移動したフォルダまで zoxide に記録される。

プロンプトは starship（mise で入れる）で組み立て、表示するものは `~/.config/starship.toml` に書く。

| 表示するもの | いつ出すか |
| --- | --- |
| 今いるフォルダ | いつも。リポジトリの中ではリポジトリの一番上からのパス |
| git のブランチと状態 | git のリポジトリの中だけ |
| AWS のプロファイル | `AWS_PROFILE` などが設定されているときだけ |
| かかった時間 | 2 秒より長かったときだけ |
| バックグラウンドのジョブ | あるときだけ |
| 終了コード | 失敗したときだけ（`❯` も赤くなる） |
| ユーザー名・ホスト名 | SSH でつないだときだけ |

言語のバージョンは出さない（プロンプトのたびにコマンドが動いて遅くなる。mise で入れたものは `mise current` で見る）。
遅いときは `starship timings` で、どの部分に時間がかかっているかを確かめる。

starship を選んだのは、mise で入れられ、設定が TOML の 1 ファイルで chezmoi で管理しやすいため。
Powerlevel10k は作者がサポートをほぼ止めている（README に明記）ので使わない。

`.zshrc` ではプロンプトとコマンドの区切りを端末に知らせる（OSC 133）。starship も Rex もこれを送らないので自分で送っている。
Rex はこれを見て `cmd+up`・`cmd+down` で前後のプロンプトへ飛び、プログラムの「実行中」の表示を消す。

参考: [starship の設定](https://starship.rs/config/)、[Semantic Prompts（OSC 133）](https://gitlab.freedesktop.org/Per_Bothner/specifications/blob/master/proposals/semantic-prompts.md)

zsh は `ZDOTDIR` が未設定のとき `~/.zshenv` を読み、設定済みなら `$ZDOTDIR/.zshenv` を読む。
`/etc/zshenv` で `ZDOTDIR` を設定している Mac でも、していない Mac でも、
最終的に `~/.config/zsh/.zshenv` が読まれるようにこの 2 段構えにしている。

PATH は次の順に並べる（`.zshenv` の `_zsh_setup_path`）。

1. `~/.local/bin`（mise・Claude Code などのインストーラーが入れる場所）
2. `~/.local/share/mise/shims`（mise で入れたツール。`mise activate` しなくても使える）
3. GNU 版コマンドの gnubin（coreutils・findutils・gnu-sed・grep・gawk・gnu-tar・make）
4. keg-only の DB クライアント（libpq・mysql-client）
5. `/opt/homebrew/bin`・`/opt/homebrew/sbin`
6. システムの PATH

GNU 版を BSD 版より前に置くのは、Claude Code などが Linux 向けの書き方（`sed -i`、`date -d` など）で
コマンドを実行しても動くようにするため。gnubin は `opt/*` でまとめて拾わず、使う formula だけを列挙する
（依存で入った GNU libtool が Apple の `libtool` を隠して、ビルドが壊れるのを防ぐ）。
GNU 版を追加するときは、`20-packages.toml` と `_zsh_setup_path` の両方に足す。
Claude Code には `~/.config/claude/CLAUDE.md` で「GNU 形式で書く」と伝えている（GNU 版を足したらここの一覧も直す）。

macOS の `/etc/zprofile` は `path_helper` で PATH を組み直し、先頭に置いたパスを末尾へ回してしまう。
ログインシェルでは `.zprofile` がその後に読まれるので、そこで `_zsh_setup_path` を呼び直して順序を戻す。

`CLAUDE_CONFIG_DIR` は Claude Code の設定・履歴などの置き場所（既定は `~/.claude` と `~/.claude.json`）を
`~/.config/claude` に変える。`run_once_before_03-claude-code` でインストールするときも同じ値を指定しているので、
変えるときは両方を揃える。

参考:

- [zsh: Startup/Shutdown Files](https://zsh.sourceforge.io/Doc/Release/Files.html) — `ZDOTDIR` と設定ファイルを読む順番
- [zsh: Options（History）](https://zsh.sourceforge.io/Doc/Release/Options.html#History) — 履歴のオプション
- [zsh: Completion System（compinit）](https://zsh.sourceforge.io/Doc/Release/Completion-System.html#Use-of-compinit) — 補完の索引の置き場所（`-d`）
- [mise activate](https://mise.jdx.dev/cli/activate.html)
- [fzf: Setting up shell integration](https://github.com/junegunn/fzf#setting-up-shell-integration) — `fzf --zsh` と `FZF_CTRL_T_COMMAND` など
- [fzf: Ripgrep integration](https://github.com/junegunn/fzf/blob/master/ADVANCED.md#ripgrep-integration) — `rgf` の元にした書き方
- [Homebrew: FAQ（keg-only）](https://docs.brew.sh/FAQ#what-does-keg-only-mean) — keg-only の formula が PATH に入らない理由
- [XDG Base Directory Specification](https://specifications.freedesktop.org/basedir-spec/latest/) — `XDG_CONFIG_HOME` などの仕様
- [Claude Code settings](https://code.claude.com/docs/en/settings) — `CLAUDE_CONFIG_DIR` の説明
- [psql](https://www.postgresql.org/docs/current/app-psql.html) — `PSQL_HISTORY`
- [mysql Client Logging](https://dev.mysql.com/doc/refman/8.4/en/mysql-logging.html) — `MYSQL_HISTFILE`

## Docker（macOS）

Docker Desktop は使わず、Colima の VM の中で Docker を動かす（`colima start` で起動する）。

| ファイル | 内容 |
| --- | --- |
| `~/.config/zsh/.zshenv` | `DOCKER_CONFIG`（`~/.config/docker`）、`DOCKER_HOST`（Colima のソケット）、`TESTCONTAINERS_DOCKER_SOCKET_OVERRIDE` |
| `~/.config/docker/config.json` | `modify_private_config.json` で、Homebrew の compose・buildx の場所（`cliPluginsExtraDirs`）と、認証情報をキーチェーンに置く設定（`credsStore`）だけをマージする。ほかのキーは Docker が書き換えるので管理しない |
| `~/.config/colima/_templates/default.yaml` | 新しく作る VM の既定値（CPU とメモリはホストの半分、vz・virtiofs・Rosetta） |

- Colima は `~/.colima` が無ければ `~/.config/colima` を使う。`~/.colima` ができると `DOCKER_HOST` の指す先がずれるので、
  `brew services start colima` は使わない（`XDG_CONFIG_HOME` が渡らず `~/.colima` が作られる）。
- `DOCKER_HOST` などは zsh から起動したプロセスと、ログインシェルの環境を読み込むアプリ（VS Code など）にだけ渡る。
- Testcontainers は `DOCKER_HOST` と `TESTCONTAINERS_DOCKER_SOCKET_OVERRIDE` で Colima につながる。
- Dev Containers 用の devcontainer CLI と VS Code は入れていない。後から入れても Docker 側の設定は追加しなくてよい。
- `SSH_AUTH_SOCK` を 1Password の SSH エージェントに向けているので、ssh と Dev Containers のコンテナの中の git が
  1Password の鍵を使える。1Password の設定で SSH エージェントを有効にしておく（1Password が起動していなければ何もしない）。

参考:

- [Colima FAQ](https://github.com/abiosoft/colima/blob/main/docs/FAQ.md) — 設定ディレクトリの決まり方、テンプレート
- [chezmoi: Manage part, but not all, of a file](https://www.chezmoi.io/user-guide/manage-different-types-of-file/#manage-part-but-not-all-of-a-file) — `modify_` スクリプト
- [Testcontainers: Supported Docker environments](https://java.testcontainers.org/supported_docker_environment/) — Colima での設定
- [VS Code: Developing inside a Container](https://code.visualstudio.com/docs/devcontainers/containers)
- [1Password: Get started with 1Password for SSH](https://developer.1password.com/docs/ssh/get-started/) — SSH エージェントと `SSH_AUTH_SOCK`

## Android

Android Studio は入れず、[Android CLI](https://developer.android.com/tools/agents/android-cli)（`android`。mise で入れる）と
SDK の道具（adb・emulator）で済ませる。置き場所は `.zshenv` で XDG に寄せている。

| 環境変数 | 置き場所 | 既定の場所 | 入るもの |
| --- | --- | --- | --- |
| `ANDROID_HOME` | `~/.local/share/android/sdk` | `~/Library/Android/sdk` | SDK（platform-tools・emulator・システムイメージ・platforms・build-tools） |
| `ANDROID_USER_HOME` | `~/.local/share/android/user` | `~/.android` | `android` の本体、Gradle のビルドのキャッシュ、デバッグ用の署名鍵 |
| `ANDROID_EMULATOR_HOME` | `~/.local/share/android/user` | `~/.android` | エミュレータの設定（エミュレータは `ANDROID_USER_HOME` を見ない） |
| `ANDROID_AVD_HOME` | `~/.local/share/android/user/avd` | `~/.android/avd` | AVD（エミュレータの端末） |

adb の鍵（`~/.android/adbkey`）と、エミュレータのコンソールの鍵（`~/.emulator_console_auth_token`）は、置き場所を変えられない。

初めて使うとき:

```bash
android sdk install platform-tools emulator  # adb とエミュレータ。SDK のライセンスにもここで同意する
android emulator create                      # システムイメージを入れて AVD（medium_phone）を作る
android emulator start medium_phone          # 起動し終わるまで待って戻る
```

- `android` は起動するだけのもので、本体は初めて動かしたときに `ANDROID_USER_HOME/bin` へ落ち、自分で新しい版に上がる。
- SDK のライセンスに一度同意すれば、プロジェクトに要る platforms・build-tools はビルドのときに Gradle が入れる。
- Gradle を動かす JDK はアプリの `mise.toml` で決める。
- GUI から起動した Neovim・Claude Code の Kotlin の LSP には `.zshenv` の環境変数が無いので、起動するときに同じ置き場所を渡している。
- Kotlin の LSP（kotlin-lsp）は Android のプロジェクトも読み込むが、リソースの `R` クラスは、ビルドが作る `R.jar` が無いと解決できない。
  ライブラリのモジュールでは、`R.jar` があっても読まない。`~/.local/share/gradle/init.d/kotlin-lsp-android.gradle` で、kotlin-lsp が
  読み込むときだけ、`R.jar` が無ければ作らせ、ライブラリの `R.jar` を依存に足している（ふだんのビルドでは何もしない）。
  - kotlin-lsp が読み込むのは、モジュールごとに 1 つの variant だけ。名前のいちばん短い variant で、同じ長さなら名前に `debug`
    （小文字。`freeDebug` は当たらない）を含むもの（build type が `debug`・`release`・`qa` なら `qa`）。
    プロジェクトの `gradle.properties` の `lsp.android.variant=<variant>` か環境変数 `LSP_ANDROID_VARIANT` で選べる。
  - `R.jar` は無いときにしか作らせない（作るのに失敗すると、読み込み全体が失敗して何も解析されなくなるため）。
  - clean したあとやリソースを足したあとに `R` が解決できなくなったら、kotlin-lsp が読み込む variant の `R.jar` を作ってから
    （`./gradlew :app:process<Variant>Resources`、ライブラリは `:lib:generate<Variant>RFile`。`<Variant>` は先頭を大文字にした名前）、
    サーバーを使っている Neovim・Claude Code を閉じて開き直す。kotlin-lsp は、読み込んだ内容が前と同じ（`R.jar` の場所が変わらない）と
    読み込み直さないので、開き直したときにスクリプトが `R.jar` を作っても、その回には読まれない。
  - kotlin-lsp は Gradle 8.8 より前では Android のモジュールとして読み込まないので、そのときは何もしない。
  - ライブラリのテストのソース（`src/test`・`src/androidTest`）の `R` は解決できない。
- `android` は使い方の統計を Google に送る。止めるには毎回 `--no-metrics` を付けるか、`~/.androidrc` に `--no-metrics` と書く
  （`~/.androidrc` は置き場所を変えられないので置いていない）。

参考:

- [Android CLI](https://developer.android.com/tools/agents/android-cli) — コマンドの一覧と `~/.androidrc`
- [Environment variables](https://developer.android.com/tools/variables) — `ANDROID_HOME`・`ANDROID_USER_HOME`・`ANDROID_AVD_HOME` など

## Claude Code の設定

| ファイル | 内容 |
| --- | --- |
| `~/.config/claude/CLAUDE.md` | すべてのプロジェクトで Claude Code に伝えること（GNU 版のコマンドを使う） |
| `~/.config/claude/settings.json` | `modify_settings.json` で、表示方式（`tui`）、ステータスライン（`statusLine`）、プロンプトサジェストの無効化（`promptSuggestionEnabled`）、読ませないファイル（`permissions.deny`）、毎回確かめる操作（`permissions.ask`）、シェルスクリプトと TOML を整形・検査するフック（`hooks.PostToolUse`）だけをマージする。ほかのキーは Claude Code が書き換えるので管理しない |
| `~/.config/claude/scripts/statusline.sh` | ステータスライン。コンテキスト・5 時間・7 日の使用率をバーで出し、5 時間・7 日はリセットまでの残り時間も出す |
| `~/.config/claude/scripts/shell-hook.sh` | Claude が Write・Edit で書いたシェルスクリプト（拡張子が `.sh`・`.bash` か、shebang が sh・bash のもの）を shfmt で整形し、shellcheck の指摘を Claude に返して直させるフック。整形は `.editorconfig` があるプロジェクトでだけする（無いと shfmt はタブで字下げし、ほかのプロジェクトの書き方を崩すため）。zsh と chezmoi のテンプレート（`.tmpl`）は見ない |
| `~/.config/claude/scripts/toml-hook.sh` | Claude が Write・Edit で書いた TOML（`.toml`）を tombi で整形・検査するフック。構文の間違いや、JSON Schema にない設定名・違う型の値はエラーとして Claude に返して直させ、古い書き方などの警告は伝えるだけにする。整形は tombi の設定ファイル（`.tombi.toml` など）があるプロジェクトでだけする（無いと行末のコメントの揃えを崩すため）。chezmoi のテンプレート（`.tmpl`）は見ない |

表示方式は classic（`"tui": "default"`）にする。fullscreen は代替画面に描くので、会話がターミナルの
スクロールバックに残らず、Rex のコピーモードや `Cmd+F` で過去の会話をさかのぼれない。
`/tui fullscreen` で切り替えても、次の `chezmoi apply` で classic に戻る。

秘密の情報が入るファイルは `permissions.deny` で Claude Code に読ませない。どのモードでも効き、allow では打ち消せない。

- 対象（プロジェクト）: `.env`・`.env.*`（`.env.example` など見本は読める）・`.envrc`・`.dev.vars`・`secrets/`・mise の `*.local.toml`・
  秘密鍵や証明書（`*.pem`・`*.key` など）・`*.tfstate`・サービスアカウントの鍵
- 対象（ホーム）: SSH・GPG・クラウド（AWS は `config` を除く）・git と GitHub のトークン・Docker と Colima の鍵・パッケージのレジストリのトークン（npm・pip・uv）・
  DB のパスワード・age の鍵（mise・sops）・1Password の CLI・キーチェーン・シェルと DB クライアントの履歴・
  Claude Code 自身のログイン情報と `.claude.json`（MCP サーバーの API キーが入る）・プロンプトの履歴
- 頭に何も付けないルール（`.env` など）は起動したフォルダの下にしか効かないので、見本の例外が要らないものは `//**/` 付きでも書き、
  モノレポの上のフォルダやほかのリポジトリにあっても止める。`.env.*` は `!` で見本を除くために起動したフォルダの下だけに効く形にしている
  （`!` は `~/`・`//` で始まるルールからは除けない）
- Read を禁止すると、Edit・Write と、`cat`・`head`・`tail`・`sed` での読み込みも止まる。`grep -r` や、Python などのスクリプトが
  ファイルを開くのは止まらないので、万全ではない（止めるには sandbox が要るが、docker が使えなくなるので使っていない）
- `/path` は絶対パスではなく「設定ファイルの場所から」の意味になる。ホームは `~/`、どこでもは `//**/` で書く
- Claude Code が自分で足したルールは残す。`modify_settings.json` のルールは一度取り除いてから決めた順番で後ろに付け直す
  （`!` の例外は前のルールにしか効かないので、先に入っていた `!` が前に来ないようにする）

GitHub に出す操作（`git push`・`git -C <dir> push`、`gh pr create`・`merge`・`edit`・`comment`・`update-branch` など）は `permissions.ask` で、自動で許可するモードでも毎回確かめる。
PR を見るだけの操作（`view`・`list`・`diff`・`checks`）は聞かない。

参考（Claude Code 公式ドキュメント）: [Permissions](https://code.claude.com/docs/en/permissions)、
[Sandboxing](https://code.claude.com/docs/en/sandboxing)。禁止するファイルの一覧は
[Trail of Bits の設定](https://github.com/trailofbits/claude-code-config) などを参考にした。

参考:

- [Claude Code: Fullscreen rendering](https://code.claude.com/docs/en/fullscreen) — fullscreen と classic の違い
- [Claude Code settings: tui](https://code.claude.com/docs/en/settings-reference#tui)
- [Claude Code: Status line](https://code.claude.com/docs/en/statusline) — ステータスラインに渡される JSON と `refreshInterval`
- [Claude Code settings: promptSuggestionEnabled](https://code.claude.com/docs/en/settings-reference#promptsuggestionenabled)

## SSH の鍵（1Password）

SSH の鍵は 1Password の Main 保管庫に「SSH 鍵」のアイテムとして置き、1Password の SSH エージェントで使う。
1Password の設定で SSH エージェントを有効にしておく。

| ファイル | 内容 |
| --- | --- |
| `~/.config/1Password/ssh/agent.toml` | エージェントが使う鍵を Main 保管庫のものにする（無いと Personal / Private 保管庫の鍵しか使われない） |

エージェントに鍵が 1 つも無いと、ssh は 1Password の認証画面を出さずに `Permission denied (publickey)` で失敗する。

参考:

- [1Password: SSH agent config file](https://developer.1password.com/docs/ssh/agent/config/) — `agent.toml` の書き方

## Rex のキー割り当て

Rex（ターミナルマルチプレクサ）を tmux 風のキーで操作する。設定は `~/.config/rex/init.lua` に Lua で書く。

- Rex のサーバーはファイルの変更を見張っていないので、変えたら `rex config reload` で読み直す
- `rex config check` で書き間違いを、`rex keymap` で読み込まれたキーとアプリからの警告を確かめる
- Rex の画面（Change Shortcut…）で変えたショートカットは `init.lua` より優先されるので、画面では変えない
- フォントなどアプリの設定は `init.lua` ではなく defaults にあるので、`30-macos.toml` で書く

プレフィックスは `ctrl+q`（2 回押すとターミナルに `ctrl+q` を送る）。zsh・Neovim・Claude Code の既定の割り当てと
いちばんぶつからないキーを選んだ（理由は `init.lua` のコメント）。

キーはすべて `ctrl+q` を押して離してから押す。

**タブ（tmux の window）**

| キー | 動作 | tmux との違い |
| --- | --- | --- |
| `c` | 新しいタブを作る | |
| `n` | 次のタブへ | |
| `p` | 前のタブへ | |
| `,` | タブの名前を変える | |
| `&` | タブを閉じる | |
| `1`〜`9` | 番号のタブへ移る | タブは 1 から数える |

**ペイン**

| キー | 動作 | tmux との違い |
| --- | --- | --- |
| `\|` | 右に分割 | tmux の `%` の代わり |
| `-` | 下に分割 | tmux の `"` の代わり |
| 矢印・`h` `j` `k` `l` | その向きのペインへ移る | `h` `j` `k` `l` は tmux の既定には無い |
| `o` | 次のペインへ | |
| `;` | 直前にいたペインへ戻る | タブやセッションをまたいで戻る |
| `z` | ペインをズームする・戻す | |
| `x` | ペインを閉じる | |
| `!` | ペインを新しいタブに出す | |
| `r` | resize モードに入る（下の表） | tmux の `bind -r` の代わり |

**resize モード**（`ctrl+q` は要らない）

| キー | 動作 |
| --- | --- |
| 矢印・`h` `j` `k` `l` | その向きに大きさを変える（1 回で 5%） |
| `=` | 大きさをそろえる |
| `esc` `enter` `q` | モードを抜ける |

時間では抜けず、モードの中では割り当てたキー以外を無視する（打った文字がシェルに入らない）。

**コピーモード**

| キー | 動作 | tmux との違い |
| --- | --- | --- |
| `[` | コピーモードに入る | コピーモードの中は Rex の既定（vi 風）のまま |
| `]` | 貼り付ける | |
| `cmd+[` | コピーモードに入り、前のプロンプトの行にカーソルを置く（`ctrl+q` は要らない） | Neovim の端末の `[[` に合わせた |
| `cmd+]` | コピーモードに入り、次のプロンプトの行にカーソルを置く（`ctrl+q` は要らない） | Neovim の端末の `]]` に合わせた |

Rex の既定の `cmd+↑`・`cmd+↓` も前後のプロンプトへ飛ぶが、画面をスクロールするだけでコピーモードのカーソルは
ついてこない。`cmd+[`・`cmd+]` は飛んだあとにカーソルを画面の一番上（そのプロンプトの行）へ動かすので、
そのまま `shift+v` などで選び始められる。Rex ではコピーモードの中だけで効くキーを足せないので、`[[` `]]` そのものは
割り当てられない（シェルで `[` を打てなくなる）。プロンプトの区切りは `.zshrc` で送っている（OSC 133）。

**セッション**

| キー | 動作 | tmux との違い |
| --- | --- | --- |
| `s` `w` | セッションを選ぶ | |
| `$` | セッションの名前を変える | |
| `(` | 前のセッションへ | |
| `)` | 次のセッションへ | |
| `g` | ghq のリポジトリを fzf で選び、`owner/repo` という名前のセッションに移る（無ければそのリポジトリで作る） | tmux には無い（下記） |

**その他**

| キー | 動作 |
| --- | --- |
| `ctrl+q` | ターミナルに `ctrl+q` を送る |
| `:` `?` | コマンドパレットを開く（ショートカットも出る） |

セッションの名前は CLI でも `rex session rename [セッション] 名前` で変えられる（セッションを省くと今いるセッション）。
起動時に作られる最初のセッションの名前（`sunlit-pine` のような自動の名前）を決める設定は無いが、
名前はサーバーを起動し直しても残るので、一度変えておけばよい。

`g` は `init.lua` の `ghq_session` アクションで、浮かぶペインを開いて `~/.config/rex/scripts/ghq-session.sh` を動かす。
Lua のアクションの中には端末が無く fzf を動かせないので、こうしている。esc で抜けると何もせずにペインを閉じる。
選んだセッションへの切り替えは CLI（`rex -C <client> do session.select`）で行うので、Rex のアプリの
Remote Control（Settings → General）をオンにしておく必要がある。`30-macos.toml` で `rex.client.remoteControl = true` にしている。

参考（Rex 公式ドキュメント）:

- [Configuration File](https://www.superlogical.com/rex/docs/customize/config) — `init.lua` の置き場所と読み直し方
- [Keyboard Shortcuts](https://www.superlogical.com/rex/docs/customize/keyboard-shortcuts) — `rex.bind` とキーの書き方
- [Key Sequences](https://www.superlogical.com/rex/docs/customize/key-sequences) — `ctrl+q>c` のようなプレフィックス
- [Mac Actions](https://www.superlogical.com/rex/docs/reference/mac-actions) — アクションの一覧と既定のショートカット
- [Actions](https://www.superlogical.com/rex/docs/customize/actions) — `rex.action` で自分のアクションを作る
- [Lua API](https://www.superlogical.com/rex/docs/reference/lua) — `rex.session.new_layer`（浮かぶペイン）と `rex.layout.block`

## スクリーンショット（Snapzy）

スクリーンショットと画面録画は Snapzy（`20-packages.toml` の cask）で撮る。矢印や文字を書き込み、秘密の情報をぼかしてから
Claude Code に貼れる。撮るとファイルの保存（`~/Pictures/Screenshots`）とクリップボードへのコピーの両方を行うので、
そのまま Claude Code で `ctrl+v`（`cmd+v` ではない）を押すと貼れる。

| キー | 動作 |
| --- | --- |
| `shift+cmd+3` | 画面全体を撮る |
| `shift+cmd+4` | 範囲を選んで撮る（選んでいる途中で `A` を押すとアプリのウィンドウを撮る） |
| `ctrl+shift+cmd+4` | 前回と同じ範囲をもう一度撮る（macOS の「クリップボードへ撮る」ではない） |
| `shift+cmd+5` | 画面を録画する |
| `shift+cmd+6` | スクロールしながら長い範囲を 1 枚に撮る |
| `shift+cmd+7` | 範囲を選び、その場で書き込んでから撮る |
| `shift+cmd+9` | 手前のウィンドウを撮る |

macOS の同じキー（`shift+cmd+3/4/5` と、`ctrl` を足したもの）は `30-macos.toml` の `defaults_entries` で無効にしている。
`com.apple.symbolichotkeys` の `AppleSymbolicHotKeys` は dict なので、`path` で番号と `enabled` を選び、その値だけを `false` にする。
`activateSettings -u` で反映されるので、ログアウトは要らない。

設定は `~/.config/snapzy/config.toml`。Snapzy は設定画面で変えるたびにこのファイルを書き直すので、
変えたら `chezmoi re-add ~/.config/snapzy/config.toml` で取り込む（ファイルに書いたコメントは消えるので書かない）。
ファイルを直接書き換えたときは、Snapzy の次の起動時に読み込まれる。

新しい Mac では次を画面で行う。

1. Snapzy を起動し、画面収録の権限を許可する
2. Settings → Advanced → Backup で `~/.config/snapzy` へのアクセスを許可する（無いと config.toml を読み書きできない）
3. ショートカットが効かないときは、設定画面でショートカットを有効にする（最初の起動で macOS のキーとぶつかると無効になることがある）

参考: [Snapzy](https://github.com/duongductrong/Snapzy)、[Snapzy の設定ファイル](https://github.com/duongductrong/Snapzy/blob/master/docs/CONFIGURATION.md)

## Neovim の設定

Neovim は mise で入れ、設定は `~/.config/nvim` に置く。`lua/config/` に Neovim 自体の設定を、`lua/plugins/` にプラグインの設定を書く。

プラグインは Neovim 0.12 の `vim.pack` で入れる。初めて入れるときは確認が出る。入れたプラグインの版は `nvim-pack-lock.json` に記録され、
別の Mac でも同じ版が入る。このファイルはリポジトリの一番上に置き、`~/.config/nvim/nvim-pack-lock.json` をそこへのシンボリックリンクにしている
（Neovim がプラグインを入れたり更新したりすると、リポジトリのファイルが直接書き換わるので、git で差分を見てコミットする）。
更新は Neovim で `:lua vim.pack.update()` を実行し、変更を確かめて `:write` で確定する。

Claude Code が書いたファイルを読むのに使うので、`nvim` で開いたファイルは読むだけ（書き換えようとするとエラー）にしている。
編集したいときは `<leader>um` で、そのファイルだけ編集できるように切り替える（もう一度押すと読むだけに戻る）。
ほかのプログラムが書いてもらうために開くとき（git のコミットメッセージ、Claude Code の `ctrl+g` でプロンプトを書くとき）は、
`EDITOR` と `VISUAL` の `~/.local/bin/nvim-edit` が、最初から編集できる状態で開く。

| ファイル | 内容 |
| --- | --- |
| `init.lua` | 入り口。`<leader>` をスペースにして、下のファイルを読む |
| `lua/config/options.lua` | オプション。Neovim の既定から変えるものだけを書く（相対行番号、2 スペースの字下げ、macOS のクリップボード、undo の履歴を残す、使わない provider を切る、など） |
| `lua/config/keymaps.lua` | キーの割り当て |
| `lua/config/readonly.lua` | 開いたファイルを読むだけにする。`<leader>um` で切り替える。`nvim-edit` で開いたときは何もしない |
| `lua/config/autoreload.lua` | 開いているファイルを Claude Code などが書き換えたら、すぐ読み直す。ファイルのあるフォルダを OS の仕組みで見張る（別のファイルに書いてから置き換える書き方でも気づけるよう、ファイルではなくフォルダを見張る）。Neovim 0.13 からは Neovim 自身がこれをするので要らなくなる |
| `lua/plugins/colorscheme.lua` | 色のテーマ。[Catppuccin](https://github.com/catppuccin/nvim) の Mocha（一番暗い種類） |
| `lua/plugins/treesitter.lua` | [tree-sitter-manager.nvim](https://github.com/romus204/tree-sitter-manager.nvim) で Tree-sitter の構文解析器（parser）を入れ、構文に沿って色を付ける。parser が無い種類のファイルを開くと自動で入れる（`auto_install`）。noice.nvim が色付けに使う parser（`vim`・`regex`・`lua`・`bash`・`markdown`・`markdown_inline`）は、起動したときに入れる（`ensure_installed`）。Neovim に同梱のものも、Neovim を上げなくても更新できるようにここで入れる。parser は mise の tree-sitter の CLI と Xcode の C コンパイラで作る。一覧は `:TSManager` |
| `lua/plugins/snacks.lua` | [snacks.nvim](https://github.com/folke/snacks.nvim) は小さな機能をまとめたプラグイン。使う機能だけを有効にする。今は通知（`notifier`）とファジーファインダー（`picker`）とファイルエクスプローラー（`explorer`）と、行番号の横の列（`statuscolumn`）。noice.nvim の通知は snacks.nvim の通知の窓に出る。picker はファイルの一覧に fd、文字列の検索に rg を使い（どちらも mise で入れている）、`vim.ui.select` もこれに置き換わる。explorer は中身が picker で、ファイルの横に git の状態が出る。snacks.nvim だけでは、閉じているフォルダの中で変わったときや worktree でコミットしたときに印が古いまま残るので、explorer を開いているあいだはリポジトリ全体と本当の git のフォルダの index も見張って読み直させる。`nvim` でフォルダを開いたときも netrw の代わりに開き、消したファイルはゴミ箱に入る。statuscolumn は、LSP などの印を行番号の左に、git の印を右に出す。noice.nvim より先に読み込む |
| `lua/plugins/noice.lua` | [noice.nvim](https://github.com/folke/noice.nvim) で、コマンドライン（`:` や `/`）を画面の上のほうに浮かぶ窓で、メッセージを右下に出す。そのため画面の下のコマンドラインの行は消している（`options.lua` の `cmdheight = 0`）。過去のメッセージは `:Noice` |
| `lua/plugins/minidiff.lua` | [mini.diff](https://github.com/nvim-mini/mini.diff) で、開いているファイルの git の差分を見る。変わった行の印が行番号の右に出る（snacks.nvim の statuscolumn）。`]h`・`[h` で変わったところへ飛ぶ。レビューでは、snacks.nvim の一覧（`<leader>gs`・`<leader>gd`）でファイルを開き、`<leader>gS`・`<leader>gD` で差分を見る。差分は窓を分けず、開いているファイルの中で、消えた行を変わった行の上に差し込んで出す（狭いウィンドウでも読める）。gitsigns.nvim は、この出し方で全角の文字が `<e3><80>` のように崩れる（まだリリースされていない main の不具合）ので使わない |
| `lua/util/git.lua` | いくつかのプラグインの設定から使う git の処理。レビューで比べる既定のブランチを決める（snacks.nvim の `<leader>gd` と mini.diff の `<leader>gD` で同じものを使う） |

| キー | 動作 |
| --- | --- |
| `Esc` | 検索の強調を消す |
| `j` / `k` | 折り返した行でも見た目の 1 行ずつ動く（数を付けたときは実際の行で数える） |
| `ctrl+h/j/k/l` | 左・下・上・右のウィンドウへ移る |
| `<` / `>`（ビジュアルモード） | 選択を外さずに字下げを変える |
| `<leader>um` | 編集できる / 読むだけ を切り替える |
| `<leader>w` / `<leader>q` | 保存 / ウィンドウを閉じる |
| `Esc Esc`（`:terminal` の中） | ノーマルモードに戻る |
| `<leader><space>` | ファイルを探す（開いている・最近のものを先に出す） |
| `<leader>/` | 文字列を探す（grep） |
| `<leader>ff` / `<leader>fr` / `<leader>fb` | ファイルを探す / 最近開いたファイル / 開いているバッファ |
| `<leader>e` | ファイルエクスプローラーを開く（ファイルの横に git の状態が出る） |
| `<leader>gs` | 変わったファイルを探す（コミット前） |
| `<leader>gd` | 変わったファイルを探す（既定のブランチとの差分）。右に、そのファイルの差分が出る。既定のブランチは `origin/HEAD`、無ければ `main`・`master` の順にあるもの。分かれたところと比べるので、PR で見える差分と同じになる |
| `<leader>gS` | 開いているファイルの差分を、ファイルの中に出す / 閉じる（コミット前。ステージしたものも含めて、最後のコミットと比べる） |
| `<leader>gD` | 開いているファイルの差分を、ファイルの中に出す / 閉じる（既定のブランチとの差分。`<leader>gd` と同じく、分かれたところと比べる） |
| `<leader>sw` | カーソルの単語（ビジュアルモードでは選んだ文字列）を探す |
| `<leader>sh` / `<leader>sk` / `<leader>sn` | ヘルプ / キーの割り当て / 通知の履歴 を探す |
| `<leader>sR` | 前の picker をもう一度開く |

字下げはプロジェクトに `.editorconfig` があればそちらに従う（Neovim が標準で読む）。

## Git の設定

`~/.config/git/config` には ghq の設定（`ghq.root = ~/Projects`）だけを書く。ghq はリポジトリを
`~/Projects/<ホスト>/<オーナー>/<リポジトリ>` に clone する（既定は `~/ghq`）。

参考: [ghq](https://github.com/x-motemen/ghq#configuration) — `ghq.root`

## OS 専用のスクリプト

特定の OS でだけ動かすスクリプトは、chezmoi 公式ドキュメントの方法に従い、
ファイル全体（シェバンの行も含む）をテンプレートの `if` で囲む。

```bash
{{ if eq .chezmoi.os "darwin" -}}
#!/usr/bin/env bash
{{ template "lib.sh" }}

# macOS だけで実行する処理
{{ end -}}
```

他の OS ではテンプレートの展開結果が空になり、chezmoi は空のスクリプトを実行しない。
シェバンを `if` の外に置くと、他の OS でもシェバンだけのスクリプトが実行されてしまうので注意する。
条件の OS 名は `.chezmoi.os` の値（`darwin` / `linux` / `windows`）を使う。

どの OS で実行されるかは、上の「適用される順番」の表の「対象 OS」の列にまとめる。

参考（chezmoi 公式ドキュメント）:

- [Use scripts to perform actions: Install packages with scripts](https://www.chezmoi.io/user-guide/use-scripts-to-perform-actions/#install-packages-with-scripts) — OS ごとにスクリプトの中身を変える例
- [Manage machine-to-machine differences](https://www.chezmoi.io/user-guide/manage-machine-to-machine-differences/) — OS などマシンごとの違いの扱い方
- [Template variables](https://www.chezmoi.io/reference/templates/variables/) — `.chezmoi.os` などテンプレートで使える変数
