-- Neovim の設定の入り口。中身は lua/ の下に分けて書く。
-- lua/config/ は Neovim 自体の設定、lua/plugins/ はプラグインの設定（1 つのファイルに 1 つの役割）、
-- lua/util/ はいくつかの設定から使う処理やアイコン、lsp/ は LSP のサーバーごとの設定。
-- プラグインは Neovim 0.12 の vim.pack で入れる。入れたプラグインの版は nvim-pack-lock.json に記録される。

-- <leader> はキーの割り当てより先に決める（後で決めると、それまでの割り当てに効かない）
vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

require("config.options")
require("config.keymaps")
require("config.readonly")
require("config.autoreload")
require("config.quit")
require("config.lsp")

require("plugins.colorscheme")
require("plugins.treesitter")
require("plugins.icons")
require("plugins.snacks")
require("plugins.noice")
require("plugins.minidiff")
require("plugins.markdown")
require("plugins.whichkey")
