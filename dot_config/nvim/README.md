# Neovim の設定

Neovim は mise で入れ、設定は `~/.config/nvim` に置く。`lua/config/` に Neovim 自体の設定を、`lua/plugins/` にプラグインの設定を書く。

プラグインは Neovim 0.12 の `vim.pack` で入れる。初めて入れるときは確認が出る。入れたプラグインの版は `nvim-pack-lock.json` に記録され、
別の Mac でも同じ版が入る。このファイルはリポジトリの一番上に置き、`~/.config/nvim/nvim-pack-lock.json` をそこへのシンボリックリンクにしている
（Neovim がプラグインを入れたり更新したりすると、リポジトリのファイルが直接書き換わるので、git で差分を見てコミットする）。
更新は Neovim で `:packupdate` を実行し、変更を確かめて `:write` で確定する（`:packupdate 名前` で 1 つだけ更新できる）。

Claude Code が書いたファイルを読むのに使うので、`nvim` で開いたファイルは読むだけ（書き換えようとするとエラー）にしている。
編集したいときは `<leader>um` で、そのファイルだけ編集できるように切り替える（もう一度押すと読むだけに戻る）。
ほかのプログラムが書いてもらうために開くとき（git のコミットメッセージ、Claude Code の `ctrl+g` でプロンプトを書くとき）は、
`EDITOR` と `VISUAL` の `~/.local/bin/nvim-edit` が、最初から編集できる状態で開く。

| ファイル | 内容 |
| --- | --- |
| `init.lua` | 入り口。`<leader>` をスペースにして、下のファイルを読む |
| `lua/config/options.lua` | オプション。Neovim の既定から変えるものだけを書く（相対行番号、2 スペースの字下げ、macOS のクリップボード、undo の履歴を残す、使わない provider を切る、など） |
| `lua/config/keymaps.lua` | キーの割り当て |
| `lua/config/readonly.lua` | 開いたファイルを読むだけにする。`<leader>um` で切り替える。`nvim-edit` で開いたときは何もしない |
| `lua/plugins/icons.lua` | [mini.icons](https://github.com/nvim-mini/mini.icons) で、ファイルの種類などのアイコンを Nerd Fonts の文字で出す。snacks.nvim（picker・explorer のファイルの横）と render-markdown.nvim（コードブロックの言語の横）が自分で見つけて使う。使われる前に用意するため snacks.nvim より先に読み込む |
| `lua/plugins/colorscheme.lua` | 色のテーマ。[Catppuccin](https://github.com/catppuccin/nvim) の Mocha（一番暗い種類）。入れたプラグイン用の色は Catppuccin が自動で当てるが、作った色のキャッシュは setup が変わらないと作り直されないので、プラグインを足したら `integrations` にも書く |
| `lua/plugins/treesitter.lua` | [tree-sitter-manager.nvim](https://github.com/romus204/tree-sitter-manager.nvim) で Tree-sitter の構文解析器（parser）を入れ、構文に沿って色を付ける。parser が無い種類のファイルを開くと自動で入れる（`auto_install`）。noice.nvim が色付けに使う parser（`vim`・`regex`・`lua`・`bash`・`markdown`・`markdown_inline`）と、render-markdown.nvim が使う parser（`html`・`yaml`）は、起動したときに入れる（`ensure_installed`）。Neovim に同梱のものも、Neovim を上げなくても更新できるようにここで入れる。parser は mise の tree-sitter の CLI と Xcode の C コンパイラで作る。一覧は `:TSManager` |
| `lua/plugins/snacks.lua` | [snacks.nvim](https://github.com/folke/snacks.nvim) は小さな機能をまとめたプラグイン。使う機能だけを有効にする。今は通知（`notifier`）とファジーファインダー（`picker`）とファイルエクスプローラー（`explorer`）と、行番号の横の列（`statuscolumn`）と、画像（`image`）。noice.nvim の通知は snacks.nvim の通知の窓に出る。picker はファイルの一覧に fd、文字列の検索に rg を使い（どちらも mise で入れている）、`vim.ui.select` もこれに置き換わる。explorer は中身が picker で、ファイルの横に git の状態が出る。`.` で始まるものも `.gitignore` に書かれたものも出し、`.git`・`.DS_Store`・`node_modules` だけを外す。snacks.nvim だけでは、閉じているフォルダの中で変わったときや worktree でコミットしたときに印が古いまま残るので、explorer を開いているあいだはリポジトリ全体と本当の git のフォルダの index も見張って読み直させる。`nvim` でフォルダを開いたときも netrw の代わりに開き、消したファイルはゴミ箱に入る。statuscolumn は、LSP などの印を行番号の左に、git の印を右に出す。image は、Markdown などの中の画像（SVG も）と ```` ```mermaid ```` のブロックの図をその場所に出す。Mermaid の図は mise で入れた mermaid-cli（`mmdc`）が描き、mmdc が使う Chrome は入れてある Google Chrome を Neovim の中だけで指す（`PUPPETEER_EXECUTABLE_PATH`）。端末に送れるのは PNG だけなので、ほかの形式は Homebrew の ImageMagick で PNG にし、SVG は ImageMagick から librsvg の `rsvg-convert` で描く（`~/.config/ImageMagick/delegates.xml`。ImageMagick だけで描くとフォントが見つからず、文字のある SVG で失敗する）。snacks.nvim は Rex を知らず画像を出さないので、Rex のときは Ghostty として扱わせる（`SNACKS_GHOSTTY`）。noice.nvim より先に読み込む |
| `lua/plugins/noice.lua` | [noice.nvim](https://github.com/folke/noice.nvim) で、コマンドライン（`:` や `/`）を画面の上のほうに浮かぶ窓で、メッセージを右下に出す。そのため画面の下のコマンドラインの行は消している（`options.lua` の `cmdheight = 0`）。過去のメッセージは `:Noice` |
| `lua/plugins/markdown.lua` | [render-markdown.nvim](https://github.com/MeanderingProgrammer/render-markdown.nvim) で、Markdown の見出し・コードブロック・表・チェックボックス・引用などを、記号を隠して整えた形で出す。整えて出すのはノーマルモードのあいだだけで、挿入モードとカーソルのある行では元の Markdown のまま見える。中の画像は snacks.nvim の image が出す。コードブロックの上下の ```` ``` ```` の行は隠さず空の行にする（隠すと、snacks.nvim が閉じの行の下に置く Mermaid の図も出なくなる）。数式は parser と変換のコマンドが要るが、ほとんど使わないので出さない。コードブロックの言語の横に mini.icons のアイコンを出す |
| `lua/plugins/minidiff.lua` | [mini.diff](https://github.com/nvim-mini/mini.diff) で、開いているファイルの git の差分を見る。変わった行の印が行番号の右に出る（snacks.nvim の statuscolumn）。`]h`・`[h` で変わったところへ飛ぶ。レビューでは、snacks.nvim の一覧（`<leader>gs`・`<leader>gd`）でファイルを開き、`<leader>gS`・`<leader>gD` で差分を見る。差分は窓を分けず、開いているファイルの中で、消えた行を変わった行の上に差し込んで出す（狭いウィンドウでも読める）。gitsigns.nvim は、この出し方で全角の文字が `<e3><80>` のように崩れる（まだリリースされていない main の不具合）ので使わない |
| `lua/plugins/whichkey.lua` | [which-key.nvim](https://github.com/folke/which-key.nvim) で、キーを押して少し待つと、続けて押せるキーと説明（キーの割り当ての `desc`）を窓に出す。`<leader>` の下のまとまり（`a` Claude Code・`f` ファイル・`g` git・`s` 探す・`u` 切り替え）に名前を付けている |
| `lua/util/git.lua` | いくつかのプラグインの設定から使う git の処理。レビューで比べる既定のブランチを決める（snacks.nvim の `<leader>gd` と mini.diff の `<leader>gD` で同じものを使う） |

| キー | 動作 |
| --- | --- |
| `Esc` | 検索の強調を消す |
| `j` / `k` | 折り返した行でも見た目の 1 行ずつ動く（数を付けたときは実際の行で数える） |
| `ctrl+h/j/k/l` | 左・下・上・右のウィンドウへ移る |
| `<` / `>`（ビジュアルモード） | 選択を外さずに字下げを変える |
| `<leader>um` | 編集できる / 読むだけ を切り替える |
| `<leader>w` / `<leader>q` | 保存 / ウィンドウを閉じる |
| `Esc Esc`（`:terminal` の中） | ノーマルモードに戻る |
| `<leader><space>` | ファイルを探す（開いている・最近のものを先に出す） |
| `<leader>/` | 文字列を探す（grep） |
| `<leader>ff` / `<leader>fr` / `<leader>fb` | ファイルを探す / 最近開いたファイル / 開いているバッファ |
| `<leader>e` | ファイルエクスプローラーを開く（ファイルの横に git の状態が出る） |
| `<leader>gs` | 変わったファイルを探す（コミット前） |
| `<leader>gd` | 変わったファイルを探す（既定のブランチとの差分）。右に、そのファイルの差分が出る。既定のブランチは `origin/HEAD`、無ければ `main`・`master` の順にあるもの。分かれたところと比べるので、PR で見える差分と同じになる |
| `<leader>gS` | 開いているファイルの差分を、ファイルの中に出す / 閉じる（コミット前。ステージしたものも含めて、最後のコミットと比べる） |
| `<leader>gD` | 開いているファイルの差分を、ファイルの中に出す / 閉じる（既定のブランチとの差分。`<leader>gd` と同じく、分かれたところと比べる） |
| `<leader>sw` | カーソルの単語（ビジュアルモードでは選んだ文字列）を探す |
| `<leader>sh` / `<leader>sk` / `<leader>sn` | ヘルプ / キーの割り当て / 通知の履歴 を探す |
| `<leader>sR` | 前の picker をもう一度開く |

字下げはプロジェクトに `.editorconfig` があればそちらに従う（Neovim が標準で読む）。
