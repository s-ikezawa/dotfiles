-- ほかのプログラム（Claude Code など）がファイルを書き換えたら、開いているバッファにすぐ読み直す。
-- Neovim の autoread（既定でオン）は、フォーカスが戻ったときなどに :checktime で確かめるだけなので、
-- 開いたまま眺めていても変わらない。そこで、ファイルのあるフォルダを OS の仕組みで見張り、変わったら :checktime する。
--
-- ファイルではなくフォルダを見張るのは、Claude Code などが「別のファイルに書いてから置き換える」書き方をすると、
-- ファイルを見張っていても置き換えのあとは通知が来なくなるため。
-- バッファを編集していない（変更がない）なら黙って読み直す。編集中に外で書き換わったときは、Neovim がどちらを残すか聞く。
--
-- Neovim 0.13 からは、autoread がオンなら Neovim 自身がファイルを見張ってすぐ読み直す
-- （https://github.com/neovim/neovim/pull/37971）。0.13 に上げたら、このファイルは要らなくなる。

local uv = vim.uv
local group = vim.api.nvim_create_augroup("config_autoreload", { clear = true })

-- フォルダごとに 1 つ見張る。watchers[フォルダ] = 見張り（uv_fs_event）
local watchers = {}

-- そのフォルダのファイルを開いているバッファの番号を返す
local function buffers_in(dir, filename)
  local bufs = {}
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if vim.api.nvim_buf_is_loaded(buf) and vim.bo[buf].buftype == "" then
      local path = vim.api.nvim_buf_get_name(buf)
      if vim.fs.dirname(path) == dir and (filename == nil or vim.fs.basename(path) == filename) then
        table.insert(bufs, buf)
      end
    end
  end
  return bufs
end

local function unwatch(dir)
  if watchers[dir] then
    watchers[dir]:stop()
    watchers[dir]:close()
    watchers[dir] = nil
  end
end

local function watch(dir)
  if watchers[dir] then
    return
  end
  local handle = uv.new_fs_event()
  if not handle then
    return
  end
  local ok = handle:start(dir, {}, function(err, filename)
    if err then
      return
    end
    vim.schedule(function()
      for _, buf in ipairs(buffers_in(dir, filename)) do
        vim.cmd.checktime(buf)
      end
    end)
  end)
  if ok then
    watchers[dir] = handle
  else
    handle:close()
  end
end

vim.api.nvim_create_autocmd("BufReadPost", {
  group = group,
  desc = "開いたファイルのフォルダを見張る",
  callback = function(args)
    if vim.bo[args.buf].buftype == "" then
      watch(vim.fs.dirname(vim.api.nvim_buf_get_name(args.buf)))
    end
  end,
})

-- バッファを閉じたら、そのフォルダのファイルをほかに開いていなければ見張るのをやめる
vim.api.nvim_create_autocmd({ "BufDelete", "BufWipeout" }, {
  group = group,
  desc = "開いているファイルが無くなったフォルダの見張りをやめる",
  callback = function(args)
    local dir = vim.fs.dirname(vim.api.nvim_buf_get_name(args.buf))
    vim.schedule(function()
      if #buffers_in(dir) == 0 then
        unwatch(dir)
      end
    end)
  end,
})

-- 見張りが効かない場合（ネットワークドライブなど）のために、フォーカスが戻ったときやバッファに入ったときも確かめる
vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter" }, {
  group = group,
  desc = "ファイルが外で書き換わっていないか確かめる",
  callback = function()
    -- コマンドラインウィンドウ（q:）の中では :checktime が使えない
    if vim.fn.getcmdwintype() == "" then
      vim.cmd.checktime()
    end
  end,
})
