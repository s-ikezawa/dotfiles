-- キーの割り当て。<leader> は init.lua でスペースにしている。
local map = vim.keymap.set

-- 検索の強調を Esc で消す
map("n", "<Esc>", "<Cmd>nohlsearch<CR>", { desc = "検索の強調を消す" })

-- 折り返した長い行では、j・k で見た目の 1 行ずつ動く。5j のように数を付けたときは実際の行で数える
map({ "n", "x" }, "j", "v:count == 0 ? 'gj' : 'j'", { expr = true, desc = "下へ（折り返しも 1 行）" })
map({ "n", "x" }, "k", "v:count == 0 ? 'gk' : 'k'", { expr = true, desc = "上へ（折り返しも 1 行）" })

-- ウィンドウの移動を ctrl+h/j/k/l にする（既定は ctrl+w のあとに h/j/k/l）。
-- 既定の ctrl+l（画面を描き直し、検索の強調を消す）は使えなくなるので、検索の強調は上の Esc で消す
map("n", "<C-h>", "<C-w>h", { desc = "左のウィンドウへ" })
map("n", "<C-j>", "<C-w>j", { desc = "下のウィンドウへ" })
map("n", "<C-k>", "<C-w>k", { desc = "上のウィンドウへ" })
map("n", "<C-l>", "<C-w>l", { desc = "右のウィンドウへ" })

-- ビジュアルモードで < > を押しても選択を外さない（続けて字下げを変えられる）
map("x", "<", "<gv", { desc = "字下げを減らす" })
map("x", ">", ">gv", { desc = "字下げを増やす" })

-- 保存と終了
map("n", "<leader>w", "<Cmd>write<CR>", { desc = "保存" })
map("n", "<leader>q", "<Cmd>quit<CR>", { desc = "ウィンドウを閉じる" })

-- Claude Code に貼るファイルの場所をクリップボードに入れる（@パス#L行 の形）
map("n", "<leader>ay", function()
  local ref = "@" .. vim.fn.expand("%:.")
  vim.fn.setreg("+", ref)
  vim.notify(ref)
end, { desc = "場所をコピー（ファイル）" })
map("n", "<leader>aY", function()
  local ref = ("@%s#L%d"):format(vim.fn.expand("%:."), vim.fn.line("."))
  vim.fn.setreg("+", ref)
  vim.notify(ref)
end, { desc = "場所をコピー（カーソルの行）" })
map("x", "<leader>ay", function()
  local s, e = vim.fn.line("v"), vim.fn.line(".")
  if s > e then s, e = e, s end
  local ref = ("@%s#L%d-%d"):format(vim.fn.expand("%:."), s, e)
  vim.fn.setreg("+", ref)
  vim.notify(ref)
  vim.api.nvim_feedkeys(vim.keycode("<Esc>"), "n", false)
end, { desc = "場所をコピー（選んだ範囲）" })

-- ターミナル（:terminal）の入力から、Esc を 2 回でノーマルモードに戻る（既定は ctrl+\ ctrl+n）
map("t", "<Esc><Esc>", "<C-\\><C-n>", { desc = "ターミナルからノーマルモードへ" })
