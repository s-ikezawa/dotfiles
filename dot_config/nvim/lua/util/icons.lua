-- いくつかの設定で使うアイコン（Nerd Fonts）。ターミナルのフォントは Nerd Fonts 入りの UDEV Gothic NF（mise の 20-packages.toml）。
-- アイコンは文字そのものを書く。名前は https://www.nerdfonts.com/cheat-sheet で引ける。
local M = {}

-- LSP の間違い（diagnostics）の重さごとのアイコン。キーは vim.diagnostic.severity の名前に合わせる
M.diagnostics = {
  ERROR = "", -- nf-fa-times_circle
  WARN = "", -- nf-fa-warning
  INFO = "", -- nf-fa-info_circle
  HINT = "", -- nf-fa-lightbulb_o
}

return M
