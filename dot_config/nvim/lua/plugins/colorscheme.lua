-- 色のテーマ（Catppuccin）。4 つの種類のうち、一番暗い Mocha を使う。
-- https://github.com/catppuccin/nvim
-- リポジトリ名が nvim なので、name で catppuccin という名前にする（require や :colorscheme の名前と揃える）。
vim.pack.add({ { src = "https://github.com/catppuccin/nvim", name = "catppuccin" } })

-- 入れたプラグイン用の色は、Catppuccin が vim.pack の一覧から見つけて自動で当てる（auto_integrations）。
-- ただし作った色はキャッシュされ、作り直すのは setup の中身か Catppuccin の版が変わったときだけなので、
-- あとから入れたプラグインは見つかっても色が当たらない。プラグインを足したら、ここにも書いて作り直させる。
-- noice.nvim は、見つけるための対応表にも無い。
require("catppuccin").setup({
  flavour = "mocha",
  integrations = {
    noice = true,
    which_key = true,
  },
})
vim.cmd.colorscheme("catppuccin")
