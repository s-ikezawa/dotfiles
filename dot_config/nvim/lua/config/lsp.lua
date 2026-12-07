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

