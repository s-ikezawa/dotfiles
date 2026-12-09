# zsh の設定ファイル

zsh の設定ファイルは `~/.config/zsh` にまとめる（`ZDOTDIR=~/.config/zsh`）。

| ファイル | 内容 |
| --- | --- |
| `~/.zshenv` | `ZDOTDIR` を設定し、`~/.config/zsh/.zshenv` を読み込むだけ |
| `~/.config/zsh/.zshenv` | 環境変数（XDG Base Directory、Terminal.app のセッションの無効化、fzf と eza の色、`CLAUDE_CONFIG_DIR`、DB クライアントの履歴、ImageMagick の設定、Docker、Android の SDK、言語のパッケージマネージャーと REPL の履歴などの置き場所、1Password の SSH エージェント、Homebrew、PATH） |
| `~/.config/zsh/.zprofile` | ログインシェルで PATH の並び順を戻す（下記） |
| `~/.config/zsh/.zshrc` | 対話シェルの設定（履歴、キー操作と行の編集、`mise activate`、補完、fzf、プロンプト、eza・zoxide、入力の補助） |
| `~/.config/zsh/catppuccin_mocha-zsh-syntax-highlighting.zsh` | 入力中のコマンドの色（Catppuccin Mocha。`.zshrc` が zsh-syntax-highlighting の前に読む） |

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

入力中のコマンドには zsh-syntax-highlighting で色を付ける（無いコマンドは赤）。
色は Neovim・Rex と揃えて Catppuccin Mocha にしている（fzf・eza・入力の色・プロンプト。delta と bat は `~/.config/git/config` と `~/.config/bat/config`）。補完は大文字と小文字を区別しない。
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
