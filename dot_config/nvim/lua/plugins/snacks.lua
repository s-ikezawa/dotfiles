-- 小さな機能をまとめたプラグイン（snacks.nvim）。使う機能だけを enabled = true にする。
-- https://github.com/folke/snacks.nvim
-- 使っているのは、通知（notifier）とファジーファインダー（picker）とファイルエクスプローラー（explorer）と、行番号の横の列（statuscolumn）。
-- setup() は 1 回だけ呼ぶ（機能ごとにファイルを分けて何度も呼ばない）。
-- noice.nvim より先に読み込む（init.lua）。noice.nvim の通知を受けるため。
vim.pack.add({ "https://github.com/folke/snacks.nvim" })

-- explorer の git の状態（変更・新規の印）を、外で変わったときにも新しくする。
-- snacks.nvim の explorer は、.git/index と、開いているフォルダしか見張っていない。そのため次のときに印が古いまま残る
-- （git の状態は 15 分しまっておかれ、そのあいだは読み直さない）。
--   - 閉じているフォルダの中のファイルが変わったとき。そのフォルダを開いても古い印のまま
--   - worktree でコミットしたとき。worktree の .git はファイルで、index は別の場所にあるので見張れていない
-- そこで explorer を開いているあいだ、リポジトリ全体（macOS では下のフォルダまでまとめて見張れる）と、
-- 本当の git のフォルダ（git rev-parse --absolute-git-dir）の index を見張り、変わったら読み直させる。
-- 読み直しは snacks.nvim が自分の見張りで変化に気づいたときと同じ処理を呼ぶ。
-- snacks.nvim の issue（https://github.com/folke/snacks.nvim/issues/2773）が直ったら要らなくなる。
local explorer_git = { watches = {}, timer = assert(vim.uv.new_timer()) }

function explorer_git.start(picker)
  local out = vim.fn.systemlist({ "git", "-C", picker:cwd(), "rev-parse", "--show-toplevel", "--absolute-git-dir" })
  if vim.v.shell_error ~= 0 then
    return
  end
  local root, gitdir = out[1], out[2]

  -- 変わるたびに読み直すと重いので、変化が止まって 200ms たってから 1 回だけ読み直す
  local function refresh()
    explorer_git.timer:start(200, 0, vim.schedule_wrap(function()
      require("snacks.explorer.tree"):refresh(root)
      require("snacks.explorer.watch").refresh()
    end))
  end

  local function watch(path, opts, changed)
    local handle = assert(vim.uv.new_fs_event())
    local ok = handle:start(path, opts, function(err, file)
      if not err and changed(file or "") then
        refresh()
      end
    end)
    if ok then
      table.insert(explorer_git.watches, handle)
    else
      handle:close()
    end
  end

  -- リポジトリの中のファイル。.git の中は index のほかは関係ないので無視する（ふつうのリポジトリでは index もここで気づく）
  watch(root, { recursive = true }, function(file)
    return file == ".git/index" or not (file == ".git" or vim.startswith(file, ".git/"))
  end)
  -- worktree の index。ふつうのリポジトリでは上と同じ場所なので見張らない
  if gitdir ~= root .. "/.git" then
    watch(gitdir, {}, function(file)
      return file == "index"
    end)
  end
end

function explorer_git.stop()
  for _, handle in ipairs(explorer_git.watches) do
    if not handle:is_closing() then
      handle:close()
    end
  end
  explorer_git.watches = {}
end

-- 新しいフォルダを丸ごとコミットしても、中のファイルに未追跡の印が残るのを直す。
-- git は未追跡のフォルダを 1 行（?? scripts/）で返すので、snacks.nvim はフォルダに dir_status を付け、中のファイルにも
-- その印を出す。ところが読み直すときに status しか消さないので、dir_status が nvim を閉じるまで残る。先に消しておく。
-- snacks.nvim の修正（https://github.com/folke/snacks.nvim/pull/2934）が入ったら要らなくなる。
do
  local git, tree = require("snacks.explorer.git"), require("snacks.explorer.tree")
  local update = git._update
  function git._update(cwd, results)
    tree:walk(tree:find(cwd), function(node)
      node.dir_status = nil
    end, { all = true })
    return update(cwd, results)
  end
end

-- たどってきた定義の一覧（<leader>sj）。gd で飛ぶとファイルごと切り替わり、どこから来たかが見えなくなるので、
-- 飛ぶ前にいた場所を新しい順に並べる。jumplist（Snacks.picker.jumps）は検索や G などの移動や前のセッションの履歴も入って
-- 多すぎるので、定義へ飛んだときだけ積まれる tagstack（gd・ctrl+] で積まれ、ctrl+t で 1 段戻る）を使う。
-- tagstack は窓ごとにあるので、picker を開く前にいた窓（ctx.filter.current_win）のものを並べる
local tagstack = {
  format = "file",
  main = { current = true },
}

function tagstack.finder(_, ctx)
  local stack = vim.fn.gettagstack(ctx.filter.current_win)
  local items = {} ---@type snacks.picker.finder.Item[]
  -- curidx より前が、今いる場所までにたどってきた段。ctrl+t で戻ったあとの段（curidx から後ろ）は出さない
  for i = stack.curidx - 1, 1, -1 do
    local entry = stack.items[i]
    local buf, lnum, col = entry.from[1], entry.from[2], entry.from[3]
    if vim.api.nvim_buf_is_valid(buf) then
      local file = vim.api.nvim_buf_get_name(buf)
      local line = vim.api.nvim_buf_get_lines(buf, lnum - 1, lnum, false)[1] or ""
      table.insert(items, {
        -- そこから gd した名前
        label = entry.tagname,
        text = table.concat({ entry.tagname, file, line }, " "),
        file = file,
        buf = buf,
        line = line,
        pos = { lnum, col - 1 },
        -- 選んだら :pop でこの段まで戻る。tagstack も一緒に戻り、ctrl+t の戻り先とずれない
        pops = stack.curidx - i,
      })
    end
  end
  return items
end

function tagstack.confirm(picker, item)
  picker:close()
  if item then
    vim.cmd(item.pops .. "pop")
  end
end

-- Rex は Kitty graphics protocol で画像を出せるが、snacks.nvim は端末の名前（XTVERSION の答え）で対応を決めていて、
-- Rex（"rex"）を知らないので画像を出さない。Rex の端末は Ghostty と同じ libghostty なので、Ghostty として扱わせる。
-- 自分で SNACKS_GHOSTTY を決めているときはそちらに従う
if vim.env.TERM_PROGRAM == "rex" and vim.env.SNACKS_GHOSTTY == nil then
  vim.env.SNACKS_GHOSTTY = "true"
end

-- Markdown の ```mermaid のブロックは、mermaid-cli の mmdc（mise で入れる）で図にする。mmdc は裏で Chrome を動かして描くが、
-- mise は入れるときのスクリプトを動かさないので、mmdc 用の Chrome（~/.cache/puppeteer）が落ちてこない。そこで、入れてある
-- Google Chrome（Homebrew の cask）を使わせる。全体（.zshenv）で決めると、puppeteer を使うほかのプロジェクトも自分の Chrome
-- ではなくこれで動いてしまうので、Neovim の中だけで決める。自分で PUPPETEER_EXECUTABLE_PATH を決めているときはそちらに従う
local chrome = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
if vim.env.PUPPETEER_EXECUTABLE_PATH == nil and vim.uv.fs_stat(chrome) then
  vim.env.PUPPETEER_EXECUTABLE_PATH = chrome
end

require("snacks").setup({
  -- noice.nvim は通知をこの窓に出す（noice.nvim が自分で見つけて使う。無いと右下の小さい表示になる）
  notifier = { enabled = true },
  -- ファイルの一覧は fd、文字列の検索は rg を使う（どちらも mise で入れている）。
  -- vim.ui.select（候補から選ぶ画面）もこれに置き換わる
  picker = {
    enabled = true,
    sources = {
      explorer = {
        -- explorer を開いたら見張り、閉じたらやめる（上の explorer_git）
        on_show = explorer_git.start,
        on_close = explorer_git.stop,
        -- 基本は全部出し、絶対に見ないものだけを exclude で外す（見ないものの方が少ないため）。
        -- . で始まるファイル（.gitignore・.github など）は、git で管理していて人間が書き換えるので出す（既定は出さない）
        hidden = true,
        -- .gitignore に書かれたものも出す（既定は出さない）。手で書く設定（config.sh・.env など）や、
        -- ツールが書き出して人間が読むもの（レビューの結果など）も .gitignore に書かれることが多いため。
        -- 無視されたものは薄い色で出るので見分けられる
        ignored = true,
        -- 絶対に見ないもの。パターンはパスの末尾に当てる（/node_modules は、どの深さの node_modules にも当たる）
        exclude = { "/.git", "/.DS_Store", "/node_modules" },
      },
      -- たどってきた定義の一覧（上の tagstack）
      tagstack = tagstack,
    },
  },
  -- 中身は picker なので、picker のキー（/ で絞り込む、など）がそのまま使える。
  -- ファイルの横に git の状態（変更・新規）が出る。nvim でフォルダを開いたときも、netrw の代わりにこれが開く。
  -- 消したファイルは macOS のゴミ箱に入る（trash コマンド）
  explorer = { enabled = true },
  -- 行番号の左に LSP などの印を、右に git の印（mini.diff）を出す。既定の並びのままでそうなる
  statuscolumn = { enabled = true },
  -- Markdown などの中の画像（![](...)）を、その場所に出す。端末に送れるのは PNG だけなので、ほかの形式は
  -- ImageMagick（Homebrew で入れる）で PNG にする。SVG は ImageMagick から rsvg-convert で描く（~/.config/ImageMagick）。
  -- ```mermaid のブロックも図にして出す（上の mmdc）
  image = { enabled = true },
})

-- picker のキー。f はファイル、g は git、s はそのほかを探す（snacks.nvim の README の例に合わせた）
local map = vim.keymap.set

-- ファイル・文字列
map("n", "<leader><space>", function() Snacks.picker.smart() end, { desc = "ファイルを探す（開いている・最近のものを先に）" })
map("n", "<leader>/", function() Snacks.picker.grep() end, { desc = "文字列を探す（grep）" })
map("n", "<leader>ff", function() Snacks.picker.files() end, { desc = "ファイルを探す" })
map("n", "<leader>fr", function() Snacks.picker.recent() end, { desc = "最近開いたファイル" })
map("n", "<leader>fb", function() Snacks.picker.buffers() end, { desc = "開いているバッファ" })
map("n", "<leader>e", function() Snacks.explorer() end, { desc = "ファイルエクスプローラー" })

-- git。レビューで、変わったファイルをすぐ見られるようにする。gs はまだコミットしていないもの（新しく足したファイルも出る）、
-- gd はブランチでコミットしたものも含めたもの。gd は分かれたところ（merge-base）と比べるので PR で見える差分と同じになり、
-- 分かれたあとに既定のブランチに入った変更は出ない。
-- gd は、変わったところ（hunk）ごとではなくファイルごとに出す（group = true）。hunk が多いと一覧が長くなりすぎるため。
-- 右のプレビューには、そのファイルの差分がまとめて出る
map("n", "<leader>gs", function() Snacks.picker.git_status() end, { desc = "変わったファイル（コミット前）" })
-- 開いたファイルの差分は、minidiff.lua の gS・gD で見る
map("n", "<leader>gd", function()
  Snacks.picker.git_diff({ group = true, base = require("util.git").default_branch() })
end, { desc = "変わったファイル（既定のブランチとの差分）" })

-- そのほか
map({ "n", "x" }, "<leader>sw", function() Snacks.picker.grep_word() end, { desc = "カーソルの単語か選んだ文字列を探す" })
map("n", "<leader>sj", function() Snacks.picker.pick("tagstack") end, { desc = "たどってきた定義" })
map("n", "<leader>sh", function() Snacks.picker.help() end, { desc = "ヘルプ" })
map("n", "<leader>sk", function() Snacks.picker.keymaps() end, { desc = "キーの割り当て" })
map("n", "<leader>sn", function() Snacks.picker.notifications() end, { desc = "通知の履歴" })
map("n", "<leader>sR", function() Snacks.picker.resume() end, { desc = "前の picker をもう一度開く" })
