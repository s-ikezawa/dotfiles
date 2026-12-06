-- 小さな機能をまとめたプラグイン（snacks.nvim）。使う機能だけを enabled = true にする。
-- https://github.com/folke/snacks.nvim
-- 今は通知（notifier）だけを使う。noice.nvim は通知を snacks.nvim の通知の窓に出す（無いと右下の小さい表示になる）。
-- ファジーファインダー（picker）やファイルエクスプローラー（explorer）も入っているので、使うときはここに足す。
-- setup() は 1 回だけ呼ぶ（機能ごとにファイルを分けて何度も呼ばない）。
-- noice.nvim より先に読み込む（init.lua）。
vim.pack.add({ "https://github.com/folke/snacks.nvim" })

require("snacks").setup({
  notifier = { enabled = true },
})
