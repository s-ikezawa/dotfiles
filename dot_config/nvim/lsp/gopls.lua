-- Go の LSP（gopls）。gopls と、gopls が使う go コマンドは mise で全体に入れている。
-- https://go.dev/gopls/
-- Neovim は 'runtimepath' の lsp/<名前>.lua を読んで設定にする。有効にするのは lua/config/lsp.lua の vim.lsp.enable。
--
-- gopls は動いているあいだ、PATH の go コマンドでモジュールを読む。モノレポの一番上で開いた Neovim では、
-- mise activate が PATH に入れた全体の go になる。アプリの go.mod が全体の go より新しい版を求めたら、go が自動でその版を落として使う
-- （GOTOOLCHAIN=auto が Go の既定）。ただし型を調べるのは gopls 自身で、gopls をビルドした Go の版までのコードしか調べられない。
-- そのため全体の Go を入れるたびに、mise の postinstall で gopls を入れ直している（mise の conf.d/10-tools.toml）。
--
-- モノレポ（mise で管理し、apps/ の下にアプリを並べる）では、リポジトリの一番上を root にした gopls 1 つで全体を受け持つ。
-- gopls は go.work が無くても、開いたファイルを含むモジュールごとにビルドを作る（https://go.dev/gopls/workspace）。
-- アプリごとに root を分けると、アプリの数だけ gopls が立ち上がる。
-- go.work があればそこを root にする（モジュールをまたいで参照を探すなど、go.work の範囲で 1 つのビルドとして扱える）。

-- go.work を最優先、無ければリポジトリの一番上、リポジトリでなければ go.mod のあるフォルダ
local root_markers = { "go.work", ".git", "go.mod" }

-- 依存しているコード（Go の標準ライブラリと、ダウンロードしたモジュール）かどうか。
-- ダウンロードしたモジュールは、パスに「モジュール@v版」のフォルダが入る（go が自動で落とした別の版の Go も
-- toolchain@v… に入る）。GOMODCACHE は見ない。zsh を通さずに起動した Neovim には無く、置き場所によらず形でわかるため。
-- 標準ライブラリは Go の版ごとに場所が違う（mise は版ごとに入れる）ので、いちばん近い go.mod が module std・cmd かで見分ける
local function is_dependency(file)
  if file:find("/[^/]+@v[^/]+/") then
    return true
  end
  local gomod = vim.fs.find("go.mod", { upward = true, path = vim.fs.dirname(file) })[1]
  local first = gomod and vim.fn.readfile(gomod, "", 1)[1] or ""
  return first:match("^module%s+std%s*$") ~= nil or first:match("^module%s+cmd%s*$") ~= nil
end

-- 依存しているコードを読む gopls の root。飛ぶ前のバッファの root にする。
-- 定義へ飛んだときも、ファイルを選んで開いたときも、飛ぶ前のバッファは直前のバッファ（#）になる。
-- 今のバッファも見るのは、バッファを表に出さずに読み込んだとき（LSP を有効にしたときに開いているバッファを読み直す、など）のため。
-- 飛ぶ前のバッファが自分のコードなら、そのファイル名から root を決める（gopls が起動し終わるのを待たなくてよい）。
-- 依存しているコードから続けて飛んだときは、そのバッファにつながっている gopls の root にする。
-- 見つからなければ（README から picker で開いた、など）、動いている gopls のどれか
local function root_for_dependency(bufnr)
  for _, from in ipairs({ vim.fn.bufnr("#"), vim.api.nvim_get_current_buf() }) do
    if from ~= bufnr and from > 0 and vim.bo[from].filetype:match("^go") then
      local file = vim.api.nvim_buf_get_name(from)
      if vim.startswith(file, "/") and not is_dependency(file) then
        return vim.fs.root(from, root_markers)
      end
      local client = vim.lsp.get_clients({ bufnr = from, name = "gopls" })[1]
      if client then
        return client.root_dir
      end
    end
  end
  local client = vim.lsp.get_clients({ name = "gopls" })[1]
  return client and client.root_dir
end

---@type vim.lsp.Config
return {
  cmd = { "gopls" },
  filetypes = { "go", "gomod", "gowork", "gotmpl" },
  root_dir = function(bufnr, on_dir)
    local file = vim.api.nvim_buf_get_name(bufnr)
    -- ファイルだけ。fugitive:// や oil:// のような名前のバッファは扱わない
    if not vim.startswith(file, "/") then
      return
    end
    -- 標準ライブラリや依存モジュールは、飛ぶ前の gopls で読む。それぞれに go.mod があるので、下の決め方だとそこが root になり、
    -- 標準ライブラリ全体や依存モジュールごとに、重い gopls が立ち上がってしまう。飛ぶ前の gopls が決められなければ LSP を始めない
    if is_dependency(file) then
      local root = root_for_dependency(bufnr)
      if root then
        on_dir(root)
      end
      return
    end
    local root = vim.fs.root(bufnr, root_markers)
    if root then
      on_dir(root)
    end
  end,
}
