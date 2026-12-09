-- キーを押して少し待つと、続けて押せるキーと desc を窓に出す（which-key.nvim）。
-- https://github.com/folke/which-key.nvim
-- 出す中身はキーの割り当ての desc をそのまま使う。ここでは <leader> の下のまとまりに名前を付けるだけ。
-- アイコンは mini.icons（icons.lua）から、色は Catppuccin（colorscheme.lua）が自動で当てる。
vim.pack.add({ "https://github.com/folke/which-key.nvim" })

require("which-key").setup({
  spec = {
    { "<leader>a", group = "Claude Code" },
    { "<leader>f", group = "ファイル" },
    { "<leader>g", group = "git" },
    { "<leader>s", group = "探す" },
    { "<leader>u", group = "切り替え" },
  },
})
