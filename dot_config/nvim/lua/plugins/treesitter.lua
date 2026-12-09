-- Tree-sitter の構文解析器（parser）を入れて、構文に沿った色付けをする（tree-sitter-manager.nvim）。
-- https://github.com/romus204/tree-sitter-manager.nvim
-- Neovim 0.12 には Tree-sitter 自体は入っているが、parser を入れる仕組みは無い（Lua や Markdown など一部だけ同梱）。
-- parser は、mise で入れた tree-sitter の CLI と C コンパイラ（Xcode）で作り、~/.local/share/nvim/site/parser に置く。
vim.pack.add({ "https://github.com/romus204/tree-sitter-manager.nvim" })

require("tree-sitter-manager").setup({
  -- parser が無い種類のファイルを開いたら、その場で入れる。入ったら、開いているバッファにも色が付く
  auto_install = true,
  -- 起動したときに、無ければ入れる。noice.nvim がコマンドラインやメッセージに色を付けるのに使う
  -- （: は vim、/ と ? の検索は regex、:! は bash、:lua は lua、ドキュメントは markdown と markdown_inline）。
  -- ファイルを開くわけではないので auto_install では入らない。vim・lua・markdown・markdown_inline は Neovim に同梱されているが、
  -- 同梱のものは Neovim を上げないと新しくならないので、ここで入れて :TSManager で更新できるようにする（入れたものが同梱のものより優先される）
  -- html と yaml は render-markdown.nvim（markdown.lua）が、Markdown の中の HTML のコメントと、先頭の YAML（frontmatter）を出すのに使う。
  ensure_installed = { "vim", "regex", "lua", "bash", "markdown", "markdown_inline", "html", "yaml" },
})
