-- コマンドライン・メッセージ・ポップアップメニューの見た目を置き換える（noice.nvim）。
-- https://github.com/folke/noice.nvim
-- : や / で打つコマンドラインは画面の上のほうに浮かぶ窓で出し、メッセージは右下に出す。
-- そのため、画面の下のコマンドラインの行は要らないので options.lua で消している（cmdheight = 0）。
-- nui.nvim は noice.nvim が窓を描くのに使うライブラリ。
-- 通知は snacks.nvim の通知の窓に出す（snacks.lua で notifier を有効にしているので、noice.nvim が自分で選ぶ）。
vim.pack.add({
  "https://github.com/MunifTanjim/nui.nvim",
  "https://github.com/folke/noice.nvim",
})

require("noice").setup({
  lsp = {
    -- LSP の Hover（K）とシグネチャヘルプは、noice.nvim ではなく Neovim 自身に出させる。
    -- noice.nvim の窓は枠を自分で決めていて 'winborder'（options.lua）が効かず、枠を決める場所が 2 つになる。
    -- Neovim 0.12 の Hover も Markdown に色を付け、K をもう一度押すと窓の中に入ってスクロールできる
    hover = { enabled = false },
    signature = { enabled = false },
  },
})
