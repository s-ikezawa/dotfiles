# tsc-project-lsp

Claude Code に TypeScript・JavaScript の LSP（TypeScript 7 の `tsc --lsp`）を使わせるプラグイン。使っているところや定義、
型を探すには、文字列の検索より LSP の方が確か。

- 起動するのは `~/.local/bin/tsc-claude`。Neovim（`~/.config/nvim/lsp/tsc.lua`）と同じく、プロジェクトの `node_modules/typescript` の
  tsc の本体を使う。TypeScript 7 より前のプロジェクトでは起動しない（理由は `claude --debug` のログに出る）。
- Claude Code のサーバーは、起動したフォルダを root にした 1 つだけ。モノレポの一番上で起動したときは、下のアプリに入っている
  TypeScript 7 以降のうちいちばん新しい版で、どのアプリのファイルも読む。アプリごとの版で読ませたいときは、アプリのフォルダで起動する。
- `~/.config/claude/skills/<名前>/.claude-plugin/plugin.json` に置いたプラグインは、インストールしなくても読み込まれる（`<名前>@skills-dir`）。
- 公式の `typescript-lsp@claude-plugins-official` は有効にしない。typescript-language-server を使うので、PATH に入れる手間がかかり、
  Neovim とは別のサーバーで動いて結果が変わる。名前を `typescript-lsp` にしないのも、公式とぶつけないため。
- `command` は絶対パスで書く（chezmoi のテンプレート）。GUI や IDE から起動した Claude Code では、`~/.local/bin` が PATH に無いことがある。
