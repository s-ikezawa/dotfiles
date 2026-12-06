-- 小さな機能をまとめたプラグイン（snacks.nvim）。使う機能だけを enabled = true にする。
-- https://github.com/folke/snacks.nvim
-- 使っているのは、通知（notifier）とファジーファインダー（picker）とファイルエクスプローラー（explorer）。
-- setup() は 1 回だけ呼ぶ（機能ごとにファイルを分けて何度も呼ばない）。
-- noice.nvim より先に読み込む（init.lua）。noice.nvim の通知を受けるため。
vim.pack.add({ "https://github.com/folke/snacks.nvim" })

require("snacks").setup({
  -- noice.nvim は通知をこの窓に出す（noice.nvim が自分で見つけて使う。無いと右下の小さい表示になる）
  notifier = { enabled = true },
  -- ファイルの一覧は fd、文字列の検索は rg を使う（どちらも mise で入れている）。
  -- vim.ui.select（候補から選ぶ画面）もこれに置き換わる
  picker = { enabled = true },
  -- 中身は picker なので、picker のキー（/ で絞り込む、など）がそのまま使える。
  -- ファイルの横に git の状態（変更・新規）が出る。nvim でフォルダを開いたときも、netrw の代わりにこれが開く。
  -- 消したファイルは macOS のゴミ箱に入る（trash コマンド）
  explorer = { enabled = true },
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
map("n", "<leader>gd", function()
  Snacks.picker.git_diff({
    group = true,
    -- 基準は origin の既定のブランチ（origin/HEAD）。clone せずに作ったリポジトリなどで origin/HEAD が無いときは、
    -- main・master の順に、あるものを使う（古いリポジトリは master のことがある）
    base = (function()
      local out = vim.fn.systemlist({ "git", "rev-parse", "--abbrev-ref", "origin/HEAD" })
      if vim.v.shell_error == 0 then
        return out[1]
      end
      for _, ref in ipairs({ "origin/main", "origin/master", "main", "master" }) do
        vim.fn.system({ "git", "rev-parse", "--verify", "--quiet", ref })
        if vim.v.shell_error == 0 then
          return ref
        end
      end
      return "main"
    end)(),
  })
end, { desc = "変わったファイル（既定のブランチとの差分）" })

-- そのほか
map({ "n", "x" }, "<leader>sw", function() Snacks.picker.grep_word() end, { desc = "カーソルの単語か選んだ文字列を探す" })
map("n", "<leader>sh", function() Snacks.picker.help() end, { desc = "ヘルプ" })
map("n", "<leader>sk", function() Snacks.picker.keymaps() end, { desc = "キーの割り当て" })
map("n", "<leader>sn", function() Snacks.picker.notifications() end, { desc = "通知の履歴" })
map("n", "<leader>sR", function() Snacks.picker.resume() end, { desc = "前の picker をもう一度開く" })
