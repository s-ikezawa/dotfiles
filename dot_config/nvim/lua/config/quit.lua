-- :q でファイルを開いている最後の窓を閉じるときは、ファイルエクスプローラーなど、ほかに残る窓も一緒に閉じる。
-- そのままだとエクスプローラーなどが残り、Neovim を終えるのに :q を何度も押すことになる。
-- タブが 1 つなら Neovim が終わり、タブがいくつかあるならそのタブが閉じる。
--
-- ファイルを開いている窓かは、buftype が空か（ふつうのファイルか）で見分ける。エクスプローラーやヘルプ、
-- quickfix、:terminal は空でないので一緒に閉じる。浮いている窓（通知など）は Neovim が自分で閉じるので数えない。
-- :q の前に閉じるので、保存していない変更があって :q が止まったときも、ほかの窓は閉じたままになる。

vim.api.nvim_create_autocmd("QuitPre", {
  group = vim.api.nvim_create_augroup("config_quit", { clear = true }),
  desc = "ファイルの最後の窓を閉じるとき、ほかの窓も閉じる",
  callback = function()
    local current = vim.api.nvim_get_current_win()
    local others = {}
    for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
      if win ~= current and vim.api.nvim_win_get_config(win).relative == "" then
        -- ほかにもファイルを開いている窓があるなら、:q はその窓を閉じるだけなので何もしない
        if vim.bo[vim.api.nvim_win_get_buf(win)].buftype == "" then
          return
        end
        table.insert(others, win)
      end
    end
    for _, win in ipairs(others) do
      -- エクスプローラーは 1 つ閉じると残りの窓も自分で閉じるので、まだあるものだけ閉じる
      if vim.api.nvim_win_is_valid(win) then
        vim.api.nvim_win_close(win, true)
      end
    end
  end,
})
