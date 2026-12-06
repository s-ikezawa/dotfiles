-- TypeScript・JavaScript の LSP。TypeScript 7 からは、コンパイラの tsc 自体が LSP になる（tsc --lsp --stdio）。
-- https://devblogs.microsoft.com/typescript/announcing-typescript-7-0/
-- Neovim は 'runtimepath' の lsp/<名前>.lua を読んで設定にする。有効にするのは lua/config/lsp.lua の vim.lsp.enable。
--
-- tsc はプロジェクトに入っているもの（node_modules/typescript）を使う。mise で全体に入れたものを使うと、
-- プロジェクトが決めた版とずれて、間違いの出方が CI や他の人と変わることがある。
--
-- モノレポでは、パッケージごとに TypeScript の版が違うことがある。そこで、開いたファイルから上へ探して
-- いちばん近い node_modules/typescript を、そのファイルの TypeScript とする（パッケージが自分で入れていなければ、上のものになる）。
-- さらに上へ、同じ TypeScript を使っているフォルダをたどり、いちばん上を root にする。
-- 同じかどうかは node_modules/typescript の実際の場所（シンボリックリンクの先）で比べる。pnpm では同じ版はどのパッケージからも
-- 同じ場所へのリンクになるので、同じ版のパッケージは 1 つのサーバーにまとまり、違う版のパッケージは別のサーバーになる。
-- tsc は開いたファイルに合う tsconfig.json を自分で見つけるので、パッケージごとにサーバーを分けなくてよい。
--
-- TypeScript 7 より前の版には --lsp が無いので、そのファイルでは知らせずに LSP を始めないだけにする。
-- パッケージが古い版を選んでいるなら、上に TypeScript 7 があってもそちらは使わない。

-- TypeScript の実際の場所ごとに、起動する tsc。TypeScript 7 より前なら false。package.json を読むのは 1 回だけにする
local tsc_by_typescript = {} ---@type table<string, string|false>
-- root ごとに、起動する tsc
local tsc_by_root = {} ---@type table<string, string>

-- TypeScript の実際の場所から、起動する tsc を返す。TypeScript 7 より前なら false
local function find_tsc(typescript)
  if tsc_by_typescript[typescript] == nil then
    local ok, pkg = pcall(function()
      return vim.json.decode(table.concat(vim.fn.readfile(vim.fs.joinpath(typescript, "package.json")), "\n"))
    end)
    local version = ok and vim.version.parse(pkg.version or "") or nil
    local bin = ok and type(pkg.bin) == "table" and pkg.bin.tsc or nil
    tsc_by_typescript[typescript] = version ~= nil and version.major >= 7 and bin ~= nil and vim.fs.joinpath(typescript, bin)
      or false
  end
  return tsc_by_typescript[typescript]
end

---@type vim.lsp.Config
return {
  filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact" },
  -- root にしたフォルダで、その TypeScript の tsc を動かす
  cmd = function(dispatchers, config)
    return vim.lsp.rpc.start({ tsc_by_root[config.root_dir], "--lsp", "--stdio" }, dispatchers, { cwd = config.root_dir })
  end,
  root_dir = function(bufnr, on_dir)
    local file = vim.api.nvim_buf_get_name(bufnr)
    if file == "" then
      return
    end
    -- 上へたどり、いちばん近い TypeScript と、それを同じく使っているいちばん上のフォルダを探す
    local typescript, root
    for dir in vim.fs.parents(file) do
      local found = vim.uv.fs_realpath(vim.fs.joinpath(dir, "node_modules", "typescript"))
      if found then
        if typescript == nil then
          typescript = found
        elseif found ~= typescript then
          break
        end
        root = dir
      end
    end
    if not typescript then
      return
    end
    local tsc = find_tsc(typescript)
    if tsc then
      tsc_by_root[root] = tsc
      on_dir(root)
    end
  end,
}
