-- git まわりで、いくつかのプラグインの設定から使う処理。
local M = {}

-- レビューで比べる基準のブランチ。snacks.nvim の <leader>gd（変わったファイルの一覧）と、gitsigns.nvim の <leader>gD（開いたファイルの差分）で
-- 同じものを使い、一覧のプレビューと差分の中身がずれないようにする。
-- 基準は origin の既定のブランチ（origin/HEAD）。clone せずに作ったリポジトリなどで origin/HEAD が無いときは、
-- main・master の順に、あるものを使う（古いリポジトリは master のことがある）
function M.default_branch()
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
end

return M
