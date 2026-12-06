-- 開いているファイルの git の差分を見る（gitsigns.nvim）。
-- https://github.com/lewis6991/gitsigns.nvim
-- 変わった行の印が行番号の右に出る（snacks.lua の statuscolumn）。差分を開いているあいだは、Neovim の ]c・[c で変わったところ（hunk）へ飛べる。
-- レビューでは、snacks.nvim の一覧（snacks.lua の gs・gd）でファイルを開き、ここの gS・gD で比べ元と上下に並べた差分を見る。
vim.pack.add({ "https://github.com/lewis6991/gitsigns.nvim" })

require("gitsigns").setup()

local map = vim.keymap.set

-- 差分。gS は gs と、gD は gd と同じものと比べる（大文字は開いたファイルだけの差分）。
-- 比べ元を上、今のファイルを下に並べる。左右に並べると狭いウィンドウで読みにくく、幅で左右と上下を変えると
-- どちらの形か毎回読み取ることになるので、上下に固定する（'diffopt' が変わっても左右にならないよう vertical = false を渡す）
map("n", "<leader>gS", function()
  -- gs（git status）はステージしたものも出すので、index ではなく最後のコミット（@）と比べる
  require("gitsigns").diffthis("@", { vertical = false })
end, { desc = "差分（コミット前）" })
map("n", "<leader>gD", function()
  -- gd と同じく、既定のブランチと分かれたところ（merge-base）と比べる
  local base = vim.fn.systemlist({ "git", "merge-base", "HEAD", require("util.git").default_branch() })[1]
  if vim.v.shell_error ~= 0 then
    vim.notify("既定のブランチとの分かれ目が見つかりません", vim.log.levels.ERROR)
    return
  end
  require("gitsigns").diffthis(base, { vertical = false })
end, { desc = "差分（既定のブランチとの差分）" })
