-- オプション。Neovim の既定（:help vim-differences）から変えるものだけを書く。
local opt = vim.opt

-- 表示
opt.number = true          -- 行番号を出す
opt.relativenumber = true  -- 行番号をカーソルからの距離で出す（5j のように数を付けて動くときに見やすい）
opt.cursorline = true      -- カーソルのある行を目立たせる
opt.signcolumn = "yes"     -- 印の列をいつも出す（印が出ても文字がずれない）。並びは snacks.nvim の statuscolumn が決める
opt.scrolloff = 8          -- カーソルの上下に 8 行は残してスクロールする
opt.list = true            -- タブと行末の空白を見えるようにする
opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }
-- 画面の下のコマンドラインの行を消す。コマンドラインとメッセージは noice.nvim が浮かぶ窓で出す（lua/plugins/noice.lua）
opt.cmdheight = 0
-- 浮かぶ窓（LSP の Hover・シグネチャヘルプ、間違いの窓、snacks.nvim の窓など）に角の丸い枠を付ける。
-- 本文との境目がはっきりして読みやすくなる。枠はここ 1 か所で決める
opt.winborder = "rounded"

-- 字下げ。プロジェクトに .editorconfig があれば、Neovim はそちらに従う
opt.expandtab = true  -- タブの代わりに空白を入れる
opt.shiftwidth = 2
opt.tabstop = 2

-- 検索
opt.ignorecase = true      -- 大文字と小文字を区別しない
opt.smartcase = true       -- ただし、検索語に大文字があるときは区別する
opt.inccommand = "split"   -- :s で置き換える前に、結果と対象の行の一覧を見せる

-- ウィンドウ
opt.splitright = true  -- :vsplit で右に開く
opt.splitbelow = true  -- :split で下に開く

-- ファイル
opt.undofile = true  -- 閉じても undo の履歴を残す（~/.local/state/nvim/undo）
opt.confirm = true   -- 保存していないまま閉じようとしたら、エラーにせず保存するか聞く
-- 文字コードを判定する順番。UTF-8 でなければ、日本語の古いファイルで使われる EUC-JP と Shift_JIS（cp932）を試す
opt.fileencodings = { "ucs-bom", "utf-8", "euc-jp", "cp932" }

-- コピーと貼り付けに macOS のクリップボードを使う（y でコピーしたものを、ほかのアプリや Claude Code に貼れる）
opt.clipboard = "unnamedplus"

-- 外の言語（Node.js・Perl・Python・Ruby）で書かれたプラグインを動かす仕組み（provider）を切る。
-- そういうプラグインは使わないので、:checkhealth vim.provider の警告を消し、起動時に探しに行く手間も省く。
-- クリップボードの provider は上の clipboard で使うので切らない
vim.g.loaded_node_provider = 0
vim.g.loaded_perl_provider = 0
vim.g.loaded_python3_provider = 0
vim.g.loaded_ruby_provider = 0
