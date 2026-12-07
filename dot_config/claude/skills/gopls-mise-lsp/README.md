# gopls-mise-lsp

Claude Code に Go の LSP（gopls）を使わせるプラグイン。使っているところや定義、インターフェースの実装を探すには、
文字列の検索より LSP の方が確か。

- 起動するのは `~/.local/bin/gopls-claude`。Neovim（`~/.config/nvim/lsp/gopls.lua`）と同じく、mise の全体の設定の gopls と go を使う。
- `~/.config/claude/skills/<名前>/.claude-plugin/plugin.json` に置いたプラグインは、インストールしなくても読み込まれる（`<名前>@skills-dir`）。
- 公式の `gopls-lsp@claude-plugins-official` は有効にしない。PATH の `gopls` を起動するだけなので、GUI や IDE から起動した Claude Code では
  見つからないことがあり、ターミナルから起動したときはそのフォルダの mise.toml の Go で動く（gopls をビルドした Go より古いと、型を調べきれない）。
  名前を `gopls-lsp` にしないのも、公式とぶつけないため。
- `command` は絶対パスで書く（chezmoi のテンプレート）。GUI や IDE から起動した Claude Code では、`~/.local/bin` が PATH に無いことがある。
- gopls は Kotlin の LSP ほどメモリを使わないので、Neovim とサーバーを分け合わない（gopls の `-remote=auto` で分け合えるが、
  サーバーは最初に起動したクライアントの PATH の go で動き続ける）。
