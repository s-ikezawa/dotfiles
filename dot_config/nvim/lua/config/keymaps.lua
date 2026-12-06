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

-- ターミナル（:terminal）の入力から、Esc を 2 回でノーマルモードに戻る（既定は ctrl+\ ctrl+n）
map("t", "<Esc><Esc>", "<C-\\><C-n>", { desc = "ターミナルからノーマルモードへ" })
