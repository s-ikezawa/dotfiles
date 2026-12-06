-- TypeScript・JavaScript の LSP。TypeScript 7 からは、コンパイラの tsc 自体が LSP になる（tsc --lsp --stdio）。
-- https://devblogs.microsoft.com/typescript/announcing-typescript-7-0/
-- Neovim は 'runtimepath' の lsp/<名前>.lua を読んで設定にする。有効にするのは lua/config/lsp.lua の vim.lsp.enable。
--
-- tsc はプロジェクトのもの（node_modules/.bin/tsc）を使う。mise で全体に入れたものを使うと、
-- プロジェクトが決めた版とずれて、間違いの出方が CI や他の人と変わることがある。
-- TypeScript 7 より前の版のプロジェクトでは LSP を始めない（--lsp が無い）。
--
-- モノレポでは、いちばん近いロックファイルのあるフォルダ（ふつうはリポジトリの一番上）を root にして、
-- 1 つのサーバーで全体を受け持つ。tsc は開いたファイルに合う tsconfig.json をパッケージごとに自分で見つけるので、
-- パッケージごとにサーバーを分けなくてよい（分けるとパッケージの数だけ重くなり、パッケージをまたいだ定義にも飛びにくい）。
-- そのため typescript は、パッケージではなくリポジトリの一番上の devDependencies に入れておく。

-- root ごとに、tsc が TypeScript 7 以上かを調べた結果。調べるのに Node.js を起動するので、1 回だけにする
local supported = {} ---@type table<string, boolean>

local function tsc_path(root)
  return vim.fs.joinpath(root, "node_modules", ".bin", "tsc")
end

---@type vim.lsp.Config
return {
  filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact" },
  -- root にしたフォルダの tsc を、そのフォルダで動かす
  cmd = function(dispatchers, config)
    return vim.lsp.rpc.start({ tsc_path(config.root_dir), "--lsp", "--stdio" }, dispatchers, { cwd = config.root_dir })
  end,
  root_dir = function(bufnr, on_dir)
    -- ロックファイルはどれも同じ優先度で、いちばん近いものを使う。無ければ git のリポジトリの一番上
    local root = vim.fs.root(bufnr, {
      { "pnpm-lock.yaml", "package-lock.json", "yarn.lock", "bun.lock", "bun.lockb" },
      ".git",
    })
    if not root then
      return
    end
    if supported[root] == nil then
      local tsc = tsc_path(root)
      local version = nil
      if vim.fn.executable(tsc) == 1 then
        local out = vim.system({ tsc, "--version" }, { text = true, cwd = root }):wait()
        version = out.code == 0 and vim.version.parse(out.stdout or "") or nil
      end
      supported[root] = version ~= nil and version.major >= 7
      if not supported[root] then
        vim.notify(
          ("TypeScript の LSP を始めません: %s に TypeScript 7 以上の tsc がありません"):format(root),
          vim.log.levels.WARN
        )
      end
    end
    if supported[root] then
      on_dir(root)
    end
  end,
}
