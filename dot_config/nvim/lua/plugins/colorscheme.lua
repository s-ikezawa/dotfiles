-- 色のテーマ（Catppuccin）。4 つの種類のうち、一番暗い Mocha を使う。
-- https://github.com/catppuccin/nvim
-- リポジトリ名が nvim なので、name で catppuccin という名前にする（require や :colorscheme の名前と揃える）。
vim.pack.add({ { src = "https://github.com/catppuccin/nvim", name = "catppuccin" } })

-- 入れたプラグイン用の色は、Catppuccin が vim.pack の一覧から見つけて自動で当てる（auto_integrations）。
-- noice.nvim は見つける対応表に無く自動では当たらないので、ここで有効にする。
require("catppuccin").setup({
  flavour = "mocha",
  integrations = { noice = true },
})
vim.cmd.colorscheme("catppuccin")
