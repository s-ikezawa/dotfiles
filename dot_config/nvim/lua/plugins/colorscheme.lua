-- 色のテーマ（Catppuccin）。4 つの種類のうち、一番暗い Mocha を使う。
-- https://github.com/catppuccin/nvim
-- リポジトリ名が nvim なので、name で catppuccin という名前にする（require や :colorscheme の名前と揃える）。
vim.pack.add({ { src = "https://github.com/catppuccin/nvim", name = "catppuccin" } })

require("catppuccin").setup({ flavour = "mocha" })
vim.cmd.colorscheme("catppuccin")
