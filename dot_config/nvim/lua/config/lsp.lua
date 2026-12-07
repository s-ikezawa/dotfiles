-- LSP（定義へ飛ぶ・型を見る・間違いを出す）。プラグインは使わず Neovim 0.12 の vim.lsp で動かす。
-- サーバーごとの設定は lsp/<名前>.lua に書き、ここで有効にする。サーバー本体は mise で入れる。
--
-- キーは Neovim の既定のものを使う（:help lsp-defaults）。
--   K: 型と説明を出す（もう一度押すと窓の中に入る）  ctrl+]: 定義へ飛ぶ  grr: 使っているところ  gri: 実装  grt: 型の定義
--   gO: ファイルの中の関数などの一覧  grn: 名前を変える  gra: 直す候補
--   ]d・[d: 次・前の間違いへ  ctrl+w d: カーソルの間違いを窓で出す
vim.lsp.enable({ "lua_ls", "tsc", "gopls", "kotlin" })

-- 間違い（diagnostics）の出し方
local icons = require("util.icons").diagnostics
vim.diagnostic.config({
  -- 行番号の左の印を、重さごとのアイコンにする（既定は E・W・I・H の文字）
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = icons.ERROR,
      [vim.diagnostic.severity.WARN] = icons.WARN,
      [vim.diagnostic.severity.INFO] = icons.INFO,
      [vim.diagnostic.severity.HINT] = icons.HINT,
    },
  },
  -- 行の右に内容を出す（既定は出さない）。レビューでは読み流しながら気づけるようにする
  virtual_text = true,
  -- 同じ行にいくつかあるときは、重いもの（エラー）を先に出す
  severity_sort = true,
  -- ctrl+w d の窓に、どのサーバー（lua_ls・tsc など）が出した間違いかを出す
  float = { source = true },
})

vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("config_lsp", { clear = true }),
  desc = "LSP が使えるバッファにキーを割り当てる",
  callback = function(args)
    -- gd も定義へ飛ぶようにする。既定の gd はファイルの中で名前を探すだけで、ほかのファイルの定義には飛べない
    vim.keymap.set("n", "gd", vim.lsp.buf.definition, { buffer = args.buf, desc = "定義へ飛ぶ" })
    -- Hover の幅を 80 文字までにする（既定は画面の幅まで広がる）。1 行が長いと読みにくい
    vim.keymap.set("n", "K", function()
      vim.lsp.buf.hover({ max_width = 80 })
    end, { buffer = args.buf, desc = "型と説明を出す" })
  end,
})

-- Kotlin のライブラリの定義へ飛んだ先を開く。kotlin-lsp は、ライブラリのソース（Gradle が落とした -sources.jar や、
-- JDK の src.zip の中）を jar:///…/kotlin-stdlib-2.4.21-sources.jar!/…/Console.kt のような名前で返す。
-- Neovim はこの名前のファイルを読めず、空のバッファになるので、kotlin-lsp の decompile コマンドで中身を出してもらう。
-- 使うサーバーは飛ぶ前のバッファのもの（定義へ飛んだときも、ファイルを選んで開いたときも、飛ぶ前のバッファは直前のバッファ（#））。
-- 今のバッファも見るのは、バッファを表に出さずに読み込んだときのため。見つからなければ、動いている kotlin のサーバーのどれか
vim.api.nvim_create_autocmd("BufReadCmd", {
  group = vim.api.nvim_create_augroup("config_lsp_jar", { clear = true }),
  pattern = { "jar://*", "jrt://*" },
  desc = "Kotlin のライブラリのソースを kotlin-lsp から出す",
  callback = function(args)
    -- ファイルではないバッファにする。中身を出せなかったときも、:w で jar:// という名前のファイルを作らないように、先に決める
    vim.bo[args.buf].buftype = "nofile"
    vim.bo[args.buf].swapfile = false
    -- :e で読み直すときは、前に読んだときの書き換えられない状態が残っているので戻す
    vim.bo[args.buf].modifiable = true
    vim.bo[args.buf].readonly = false
    local client
    for _, from in ipairs({ vim.fn.bufnr("#"), vim.api.nvim_get_current_buf() }) do
      if not client and from ~= args.buf and from > 0 then
        client = vim.lsp.get_clients({ bufnr = from, name = "kotlin" })[1]
      end
    end
    client = client or vim.lsp.get_clients({ name = "kotlin" })[1]
    local response = client
      and client:request_sync("workspace/executeCommand", { command = "decompile", arguments = { args.match } }, 10000, args.buf)
    local result = response and response.result
    if not client or type(result) ~= "table" or type(result.code) ~= "string" then
      local reason = not client and "（Kotlin の LSP が動いていない）"
        or not response and "（10 秒で返事が無い）"
        or response.err and ("（" .. response.err.message .. "）")
        or ""
      vim.notify("ライブラリのソースを開けませんでした: " .. args.match .. reason, vim.log.levels.WARN)
      vim.bo[args.buf].modifiable = false
      return
    end
    vim.api.nvim_buf_set_lines(args.buf, 0, -1, false, vim.split(result.code, "\n", { plain = true }))
    vim.bo[args.buf].modifiable = false
    vim.bo[args.buf].readonly = true
    vim.bo[args.buf].filetype = result.language == "java" and "java" or "kotlin"
    -- vim.lsp.enable はファイルではないバッファ（buftype=nofile）では LSP を始めないので、中身を出したサーバーにつなぐ。
    -- つなぐと、そこからさらに定義へ飛べる
    vim.lsp.buf_attach_client(args.buf, client.id)
  end,
})
