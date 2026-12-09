-- ファイルの種類などのアイコン（mini.icons）。
-- https://github.com/nvim-mini/mini.icons
-- snacks.nvim（picker・explorer のファイルの横）と render-markdown.nvim（コードブロックの言語の横）が、自分で見つけて使う。
-- アイコンは Nerd Fonts の文字で出す（ターミナルのフォントは Nerd Fonts 入りの UDEV Gothic NF）。
-- それらが使うより前に用意しておくため、snacks.nvim より先に読み込む（init.lua）。
vim.pack.add({ "https://github.com/nvim-mini/mini.icons" })

require("mini.icons").setup()
