-- Tree-sitter の構文解析器（parser）を入れて、構文に沿った色付けをする（tree-sitter-manager.nvim）。
-- https://github.com/romus204/tree-sitter-manager.nvim
-- Neovim 0.12 には Tree-sitter 自体は入っているが、parser を入れる仕組みは無い（Lua や Markdown など一部だけ同梱）。
-- parser は、mise で入れた tree-sitter の CLI と C コンパイラ（Xcode）で作り、~/.local/share/nvim/site/parser に置く。
vim.pack.add({ "https://github.com/romus204/tree-sitter-manager.nvim" })

require("tree-sitter-manager").setup({
  -- parser が無い種類のファイルを開いたら、その場で入れる。入ったら、開いているバッファにも色が付く
  auto_install = true,
})
