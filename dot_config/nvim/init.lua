-- Neovim の設定の入り口。中身は lua/config/ に分けて書く。
-- options（オプション）・keymaps（キーの割り当て）・readonly（開いたファイルを読むだけにする）・
-- ui（メッセージの表示）だけで、プラグインはまだ入れていない。

-- <leader> はキーの割り当てより先に決める（後で決めると、それまでの割り当てに効かない）
vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

require("config.options")
require("config.keymaps")
require("config.readonly")
require("config.ui")
