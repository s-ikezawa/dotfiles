-- 開いているファイルの git の差分を見る（mini.diff）。
-- https://github.com/nvim-mini/mini.diff
-- 変わった行の印が行番号の右に出る（snacks.lua の statuscolumn）。]h・[h で変わったところ（hunk）へ飛ぶ。
-- レビューでは、snacks.nvim の一覧（snacks.lua の gs・gd）でファイルを開き、ここの gS・gD で差分を見る。
-- gitsigns.nvim は、ファイルの中に差分を出すと全角の文字が <e3><80> のように崩れる（まだリリースされていない main の不具合）ので使わない。
-- mini.diff は行を文字ごとに比べるので崩れない。
vim.pack.add({ "https://github.com/nvim-mini/mini.diff" })

require("mini.diff").setup({
  view = {
    -- 'number' が有効だと、既定では印ではなく行番号に色を付ける。印にして、statuscolumn で行番号の右に出す
    style = "sign",
    -- 既定の ▒ は太いので、細い線にする
    signs = { add = "┃", change = "┃", delete = "▁" },
  },
})

-- 開いているファイルの差分を、ファイルの中に出す・閉じる。rev は比べ元（git のリビジョン）。
-- 窓を分けず、消えた行を変わった行の上に差し込んで出す（mini.diff の overlay）。窓を左右に分けると狭いウィンドウで読みにくく、
-- 上下に分けると同じところを離れた 2 つの窓で見比べることになる。幅で出し方を変えると、開くたびにどちらの形か読み取ることになるので、
-- いつもこの出し方にする。
-- mini.diff はふだん index と比べるので、出しているあいだだけ比べ元を rev の中身に差し替え、閉じたら index に戻す。
-- 別の比べ元で出しているときは、閉じずにその比べ元に切り替える
local function toggle_diff(rev)
  local buf = vim.api.nvim_get_current_buf()
  local data = MiniDiff.get_buf_data(buf)
  if data and data.overlay and vim.b[buf].diff_rev == rev then
    MiniDiff.toggle_overlay(buf)
    vim.b[buf].diff_rev = nil
    -- いったん切ってまた有効にすると、index を読み直す
    MiniDiff.disable(buf)
    MiniDiff.enable(buf)
    return
  end

  local dir = vim.fn.expand("%:p:h")
  vim.fn.system({ "git", "-C", dir, "rev-parse", "--verify", "--quiet", rev .. "^{commit}" })
  if vim.v.shell_error ~= 0 then
    vim.notify("比べ元が見つかりません: " .. rev, vim.log.levels.ERROR)
    return
  end
  local ref = vim.fn.systemlist({ "git", "-C", dir, "show", rev .. ":./" .. vim.fn.expand("%:t") })
  -- 比べ元に無いファイル（あとで足したファイル）は、空と比べて全体を足した行として出す
  if vim.v.shell_error ~= 0 then
    ref = {}
  end
  MiniDiff.set_ref_text(buf, ref)
  vim.b[buf].diff_rev = rev
  if not MiniDiff.get_buf_data(buf).overlay then
    MiniDiff.toggle_overlay(buf)
  end
end

local map = vim.keymap.set

-- 差分。gS は gs と、gD は gd と同じものと比べる（大文字は開いたファイルだけの差分）。もう一度押すと閉じる
map("n", "<leader>gS", function()
  -- gs（git status）はステージしたものも出すので、index ではなく最後のコミット（HEAD）と比べる
  toggle_diff("HEAD")
end, { desc = "差分（コミット前）" })
map("n", "<leader>gD", function()
  -- gd と同じく、既定のブランチと分かれたところ（merge-base）と比べる
  local base = vim.fn.systemlist({ "git", "merge-base", "HEAD", require("util.git").default_branch() })[1]
  if vim.v.shell_error ~= 0 then
    vim.notify("既定のブランチとの分かれ目が見つかりません", vim.log.levels.ERROR)
    return
  end
  toggle_diff(base)
end, { desc = "差分（既定のブランチとの差分）" })
