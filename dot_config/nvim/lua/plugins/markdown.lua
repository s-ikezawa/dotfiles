-- Markdown を読みやすく出す（render-markdown.nvim）。
-- https://github.com/MeanderingProgrammer/render-markdown.nvim
-- 見出し・コードブロック・表・チェックボックス・引用などを、記号を隠して整えた形で出す。
-- 整えて出すのはノーマルモードのあいだだけで、挿入モードでは元の Markdown のまま見える。カーソルのある行も元のまま出す。
-- 中の画像は snacks.nvim の image（snacks.lua）が、コードブロックの言語のアイコンは mini.icons（icons.lua）が出す。
-- Markdown・HTML・YAML の parser は treesitter.lua で入れる。
vim.pack.add({ "https://github.com/MeanderingProgrammer/render-markdown.nvim" })

require("render-markdown").setup({
  -- 数式は、parser（latex）と、数式を文字にするコマンド（utftex など）が要るが、ほとんど使わないので出さない
  latex = { enabled = false },
})
