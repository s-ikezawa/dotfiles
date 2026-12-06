-- 開いたファイルは、読むだけ（書き換えられない）にする。Claude Code が書いたファイルを読むのに使うので、
-- うっかり i や x を押して書き換えないようにする。<leader>um で、そのファイルだけ編集できるように切り替える。
--
-- ただし、ほかのプログラムが「書いてもらうため」に開くとき（Claude Code の ctrl+g でプロンプトを書く、
-- git のコミットメッセージなど）は、最初から編集できるようにする。そのときは EDITOR の nvim-edit
-- （~/.local/bin/nvim-edit）が g:editable を立てて起動する。
--
-- 書き換えを止めるのは modifiable（文字を 1 つでも変えるとエラーになる）。readonly は保存の手前で
-- 止めるだけで書き換え自体はできるが、ステータスラインに [RO] が出て読むだけだとわかるので、一緒に切り替える。

local function set_editable(buf, editable)
  vim.bo[buf].modifiable = editable
  vim.bo[buf].readonly = not editable
end

vim.api.nvim_create_autocmd("BufReadPost", {
  group = vim.api.nvim_create_augroup("config_readonly", { clear = true }),
  desc = "開いたファイルを読むだけにする",
  callback = function(args)
    -- ふつうのファイルだけ。ヘルプや :terminal などの特別なバッファ（buftype が空でない）は触らない
    if vim.g.editable or vim.bo[args.buf].buftype ~= "" then
      return
    end
    set_editable(args.buf, false)
  end,
})

vim.keymap.set("n", "<leader>um", function()
  local editable = not vim.bo.modifiable
  set_editable(0, editable)
  vim.notify(editable and "編集できます" or "読むだけにしました")
end, { desc = "編集できる / 読むだけ を切り替える" })
