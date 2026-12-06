-- コマンドライン・メッセージ・ポップアップメニューの見た目を置き換える（noice.nvim）。
-- https://github.com/folke/noice.nvim
-- : や / で打つコマンドラインは画面の上のほうに浮かぶ窓で出し、メッセージは右下に出す。
-- そのため、画面の下のコマンドラインの行は要らないので options.lua で消している（cmdheight = 0）。
-- nui.nvim は noice.nvim が窓を描くのに使うライブラリ。
vim.pack.add({
  "https://github.com/MunifTanjim/nui.nvim",
  "https://github.com/folke/noice.nvim",
})

require("noice").setup()
