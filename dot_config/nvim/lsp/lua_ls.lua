-- Lua の LSP（lua-language-server）の設定。lua-language-server は mise で入れている。
-- https://luals.github.io/wiki/settings/
-- Neovim は 'runtimepath' の lsp/<名前>.lua を読んで設定にする。有効にするのは lua/config/lsp.lua の vim.lsp.enable。

---@type vim.lsp.Config
return {
  cmd = { "lua-language-server" },
  filetypes = { "lua" },
  -- プロジェクトの一番上のフォルダの目印。.luarc.json があればそこを、無ければ git のリポジトリの一番上を使う
  root_markers = { { ".luarc.json", ".luarc.jsonc" }, ".git" },
  -- Lua のファイルはほとんど Neovim の設定なので、Neovim の Lua として読ませる。
  -- プロジェクトに .luarc.json があるときは、そのプロジェクトの設定に任せて何もしない（Neovim 以外の Lua のこともある）。
  -- サーバーを始める前（before_init）に設定を書き換える。始めたあと（on_init）では、サーバーが先に空の設定を読んでしまい効かない
  before_init = function(_, config)
    local root = config.root_dir
    if root and (vim.uv.fs_stat(root .. "/.luarc.json") or vim.uv.fs_stat(root .. "/.luarc.jsonc")) then
      return
    end
    -- 定義を読みに行く先。Neovim の API（vim.*、vim.uv を含む）と、vim.pack で入れたプラグイン（Snacks・MiniDiff など）。
    -- 'runtimepath' を丸ごと渡すと ~/.config/nvim も入り、chezmoi のリポジトリにある同じファイルと定義が二重になるので、
    -- プラグインのフォルダだけを選んで渡す
    local library = { vim.env.VIMRUNTIME }
    for _, plugin in ipairs(vim.pack.get()) do
      table.insert(library, plugin.path)
    end
    config.settings.Lua = {
      runtime = {
        -- Neovim の Lua は LuaJIT
        version = "LuaJIT",
        -- require("config.options") を lua/config/options.lua と読む（Neovim と同じ探し方）
        path = { "lua/?.lua", "lua/?/init.lua" },
      },
      workspace = {
        library = library,
        -- 「このプロジェクトは〇〇を使っていますか」と聞いてくるのを止める
        checkThirdParty = false,
      },
    }
  end,
  -- サーバーに渡す設定。中身は上の before_init で入れる。
  -- 空でも書いておく。この表がそのままサーバーに渡す設定になり、before_init はこの表に中身を入れる
  settings = {},
}
