-- TypeScript・JavaScript の LSP。TypeScript 7 からは、コンパイラの tsc 自体が LSP になる（tsc --lsp --stdio）。
-- https://devblogs.microsoft.com/typescript/announcing-typescript-7-0/
-- Neovim は 'runtimepath' の lsp/<名前>.lua を読んで設定にする。有効にするのは lua/config/lsp.lua の vim.lsp.enable。
--
-- tsc はプロジェクトに入っているもの（node_modules/typescript）を使う。mise で全体に入れたものを使うと、
-- プロジェクトが決めた版とずれて、間違いの出方が CI や他の人と変わることがある。
--
-- モノレポ（mise で管理し、apps/ の下にアプリを並べる）では、アプリごとに TypeScript を入れ、版も違うことがある。
--   - 開いたファイルから上へ探し、いちばん近い node_modules/typescript を、そのファイルの TypeScript とする。
--     探すのはリポジトリの一番上（.git）まで
--   - サーバーは「リポジトリ」と「TypeScript の版」の組ごとに 1 つにする。同じ版の tsc はどのアプリのファイルでも同じように動き、
--     開いたファイルに合う tsconfig.json を自分で見つけるので、アプリごとにサーバーを分けなくてよい（分けるとアプリの数だけ重くなる）。
--     同じ組のサーバーが動いていれば、別のアプリのファイルでもそれを使う（reuse_client）
--   - root は、同じ TypeScript（実際の場所が同じ）を使っているフォルダのうちいちばん上。アプリごとに入れていればアプリのフォルダ
--     （workspace で一番上に入れていれば、その一番上）になる。サーバーを起動するときは、root から TypeScript を調べ直す
-- TypeScript 7 より前の版には --lsp が無いので、そのファイルでは知らせずに LSP を始めないだけにする。
-- 版などはしまっておかず、毎回 package.json を読む。しまっておくと、入れ直したあとに古い版のまま動くことがある。
--
-- 起動するのは tsc の本体（@typescript/typescript-<OS>-<CPU> の lib/tsc）。node_modules/.bin/tsc や typescript の bin/tsc は
-- 本体を探して起動するだけの Node.js のスクリプトで、Node.js をアプリの mise.toml に書くと、モノレポの一番上で開いた Neovim からは
-- Node.js が見つからないことがある。本体の探し方は typescript の lib/getExePath.js と同じにする（VS Code の拡張も同じ探し方をしている）。
-- 本体が見つからないときだけ bin/tsc を使う。

---@class tsc.TypeScript
---@field path string TypeScript の実際の場所
---@field version string 版
---@field tsc string 起動するコマンド
---@field key? string サーバーを分ける単位（key_of）

-- 起動したサーバーの設定。起動に使った TypeScript を typescript に残す（cmd で入れ、reuse_client で比べる）
---@class tsc.ClientConfig: vim.lsp.ClientConfig
---@field typescript? tsc.TypeScript

-- サーバーの起動に使った TypeScript を返す
---@param client vim.lsp.Client
---@return tsc.TypeScript?
local function typescript_of(client)
  return (client.config --[[@as tsc.ClientConfig]]).typescript
end

-- tsc の本体のパッケージ名。typescript の getExePath.js と同じく、Node.js の process.platform・process.arch の名前にする
local platform_package = (function()
  local uname = vim.uv.os_uname()
  local os = ({ Darwin = "darwin", Linux = "linux" })[uname.sysname]
  local arch = ({ arm64 = "arm64", aarch64 = "arm64", x86_64 = "x64" })[uname.machine]
  return os and arch and ("typescript-%s-%s"):format(os, arch)
end)()

-- dir と、その上のフォルダを順に返す（vim.fs.parents は dir 自身を含まない）
local function self_and_parents(dir)
  local dirs = { dir }
  for d in vim.fs.parents(dir) do
    table.insert(dirs, d)
  end
  return ipairs(dirs)
end

-- typescript パッケージから、tsc の本体を探す。Node.js が require するときと同じく、typescript/lib から上へ、
-- それぞれのフォルダの node_modules/@typescript/<本体のパッケージ> を探す（pnpm では隣、npm では一番上の node_modules にある）
local function find_exe(typescript)
  if not platform_package then
    return nil
  end
  local lib = vim.fs.joinpath(typescript, "lib")
  for _, dir in self_and_parents(lib) do
    if vim.fs.basename(dir) ~= "node_modules" then
      local exe = vim.fs.joinpath(dir, "node_modules", "@typescript", platform_package, "lib", "tsc")
      if vim.fn.executable(exe) == 1 then
        return vim.uv.fs_realpath(exe)
      end
    end
  end
end

-- dir/node_modules/typescript の実際の場所・版・起動するコマンドを返す。無いか、TypeScript 7 より前なら 1 つ目は nil。
-- 2 つ目は、版によらず TypeScript の実際の場所（root を決めるのに使う）
local function typescript_in(dir)
  local path = vim.uv.fs_realpath(vim.fs.joinpath(dir, "node_modules", "typescript"))
  if not path then
    return nil, nil
  end
  local ok, version, bin = pcall(function()
    local pkg = vim.json.decode(table.concat(vim.fn.readfile(vim.fs.joinpath(path, "package.json")), "\n"))
    return vim.version.parse(pkg.version), pkg.bin.tsc
  end)
  if not ok or not version or version.major < 7 or type(bin) ~= "string" then
    return nil, path
  end
  local tsc = find_exe(path) or vim.fs.normalize(vim.fs.joinpath(path, bin))
  return { path = path, version = tostring(version), tsc = tsc }, path
end

-- dir から上へたどって、最初に .git がある（リポジトリの一番上の）フォルダを返す
local function repo_of(dir)
  for _, d in self_and_parents(dir) do
    if vim.uv.fs_stat(vim.fs.joinpath(d, ".git")) then
      return d
    end
  end
end

-- サーバーを分ける単位。同じリポジトリの、同じ版の TypeScript なら同じになる
local function key_of(repo, typescript)
  return (repo or "") .. "\n" .. typescript.version
end

-- バッファのファイルに使う TypeScript と root を返す。LSP を始めないなら nil。
-- 返す typescript.key が同じなら、同じサーバーを使う
local function resolve(bufnr)
  local file = vim.api.nvim_buf_get_name(bufnr)
  -- ファイルだけ。fugitive:// や oil:// のような名前のバッファは、上へたどると Neovim の今のフォルダを探してしまう
  if not vim.startswith(file, "/") then
    return nil
  end

  -- node_modules の中のファイル（定義へ飛んだ先の lib.dom.d.ts や、使っているライブラリの型など）は、
  -- 上へたどると別の TypeScript が見つかり、飛ぶ前と違う版のサーバーで読むことがある。
  -- そこで、飛ぶ前のバッファのサーバーを使う。定義へ飛んだときも、ファイルを選んで開いたときも、飛ぶ前のバッファは直前のバッファ（#）になる。
  -- 今のバッファも見るのは、バッファを表に出さずに読み込んだとき（LSP を有効にしたときに開いているバッファを読み直す、など）のため
  if file:find("/node_modules/", 1, true) then
    for _, from in ipairs({ vim.api.nvim_get_current_buf(), vim.fn.bufnr("#") }) do
      if from ~= bufnr and from > 0 then
        local client = vim.lsp.get_clients({ bufnr = from, name = "tsc" })[1]
        if client and typescript_of(client) then
          return { root = client.root_dir, typescript = typescript_of(client) }
        end
      end
    end
  end

  -- 上へたどり、いちばん近い TypeScript と、それを同じく使っているいちばん上のフォルダを探す。
  -- 別の TypeScript に当たったら root を広げるのはやめるが、リポジトリの一番上（.git）は最後まで探す
  local typescript, nearest, root, repo
  local stopped = false
  for dir in vim.fs.parents(file) do
    local info, path = typescript_in(dir)
    if path and not stopped then
      if nearest == nil then
        nearest, typescript = path, info
      elseif path ~= nearest then
        stopped = true
      end
      if not stopped then
        root = dir
      end
    end
    if vim.uv.fs_stat(vim.fs.joinpath(dir, ".git")) then
      repo = dir
      break
    end
  end
  if not typescript then
    return nil
  end
  typescript.key = key_of(repo, typescript)
  return { root = root, typescript = typescript }
end

---@type vim.lsp.Config
return {
  filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact" },
  root_dir = function(bufnr, on_dir)
    local found = resolve(bufnr)
    if found then
      on_dir(found.root)
    end
  end,
  -- 同じリポジトリの同じ版のサーバーが動いていれば、root が違っても（別のアプリでも）それを使う
  reuse_client = function(client, config, bufnr)
    local running = typescript_of(client)
    if client.name ~= config.name or client:is_stopped() or not running then
      return false
    end
    local found = resolve(bufnr)
    return found ~= nil and found.typescript.key == running.key
  end,
  -- root の TypeScript の tsc を、root で動かす。起動するたびに調べ直す（:lsp restart のときも）。
  -- 使った TypeScript は client.config.typescript に残し、上の reuse_client で比べる
  cmd = function(dispatchers, config)
    local typescript = typescript_in(config.root_dir)
    if not typescript then
      -- 動いているあいだに TypeScript 7 より前に入れ替わってから :lsp restart したとき。
      -- error() にすると通知が出るので、すぐに正常に終わるコマンドを起動して、知らせずに LSP を止めるだけにする
      return vim.lsp.rpc.start({ "true" }, dispatchers)
    end
    typescript.key = key_of(repo_of(config.root_dir), typescript)
    local tsc_config = config --[[@as tsc.ClientConfig]]
    tsc_config.typescript = typescript
    return vim.lsp.rpc.start({ typescript.tsc, "--lsp", "--stdio" }, dispatchers, { cwd = config.root_dir })
  end,
}
