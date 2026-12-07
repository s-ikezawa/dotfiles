# kotlin-shared-lsp

Claude Code に Kotlin の LSP（kotlin-lsp）を使わせるプラグイン。Kotlin はオブジェクトを細かく分けて書くことが多く、
使っているところや定義を探すには、文字列の検索より LSP の方が確か。

- 起動するのは `~/.local/bin/kotlin-lsp-claude`。lsp-router を通して、Neovim（`~/.config/nvim/lsp/kotlin.lua`）と同じサーバーを使う。
  起動したフォルダが Kotlin の root（リポジトリの一番上など）でないときや、ほかのサーバーが多すぎるときは起動しない（理由は `claude --debug` のログに出る）。
- `~/.config/claude/skills/<名前>/.claude-plugin/plugin.json` に置いたプラグインは、インストールしなくても読み込まれる（`<名前>@skills-dir`）。
- 公式の `kotlin-lsp@claude-plugins-official` は有効にしない。root の設定（`initializationOptions`）を渡さないのでモノレポでは何も返らず、
  lsp-router も使わないので、Neovim とは別にサーバーが立ち上がる。名前を `kotlin-lsp` にしないのも、公式とぶつけないため。
- `command` は絶対パスで書く（chezmoi のテンプレート）。GUI や IDE から起動した Claude Code では、`~/.local/bin` が PATH に無いことがある。
- `initializationOptions` は Neovim と同じ値にする。lsp-router は、最初につないだクライアントの値でサーバーを起動する。
- `startupTimeout` は 2 分。起動コマンドは、ほかの起動が終わるのを最大 100 秒待つ。待ちきれなければ起動せずに終わる（Claude Code は maxRestarts の回数まで起動し直す）。
- `maxRestarts` は 3。共有しているサーバーがほかのクライアントに止められたとき、起動コマンドは落ちたことにして終わり、Claude Code に起動し直してもらう。
