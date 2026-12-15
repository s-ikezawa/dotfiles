-- Rex の設定。Rex のサーバーが読む（変えたら `rex config reload` で読み直す。ファイルの変更は見張っていない）。
-- `rex config check` で書き間違いを、`rex keymap` で読み込まれたキーを確かめられる。
-- Rex の画面（Change Shortcut…）で変えたショートカットは、このファイルより優先される。
--
-- tmux 風のキー割り当て。tmux とは次のように対応する。
--   tmux の session → Rex の session、window → タブ（client.tab.*）、pane → ペイン（pane.*）
-- cmd を使う Rex の既定のショートカット（cmd+t、cmd+d など）はそのまま使える。
--
-- キーは shift を押す前の文字で書く（US 配列）。| は shift+\、& は shift+7、$ は shift+4 になる。
-- Rex はそのときの配列でそのキーが打つ文字で照合するので、配列で記号の位置が違うキーは配列ごとに書く。
-- 文字で書けないキー（JIS の ¥ など）は [IntlYen] のように US 配列での位置の名前を角かっこで書く。
-- アクションの一覧: `rex -C <client> actions`、https://www.superlogical.com/rex/docs/reference/mac-actions

-- ---------------------------------------------------------------------------
-- プレフィックス
-- ---------------------------------------------------------------------------
-- ctrl+q にする。zsh（Emacs キーバインド）・Neovim・Claude Code の既定の割り当てと、いちばんぶつからない。
--   - ctrl+a（zsh の行頭へ）、ctrl+b（1 文字戻る）はよく使う
--   - ctrl+t は Neovim のタグスタックを戻る（LSP で定義へ飛んだ後の戻り）、Claude Code のタスク一覧、
--     fzf のファイル検索で使う
--   - ctrl+space は macOS の入力ソースの切り替えで使う
-- ctrl+q は Neovim の通常モードでは未使用（挿入モードでは ctrl+v と同じ）、Claude Code でも未使用。
-- Neovim の ctrl+w ctrl+q（ウィンドウを閉じる）は使えなくなるので、ctrl+w q を使う。
local prefix = "ctrl+q"

local function bind(key, action, args)
  rex.bind(prefix .. ">" .. key, action, args)
end

-- ctrl+q を 2 回押すと、ctrl+q をターミナルに送る（zsh の push-line などに使う）。
-- シーケンスの最初のキーになったキーは、それだけではターミナルに届かなくなるため。
bind("ctrl+q", "pane.send_key", { key = "ctrl+q" })

-- ---------------------------------------------------------------------------
-- タブ（tmux の window）
-- ---------------------------------------------------------------------------
bind("c", "client.tab.new")
bind("n", "client.tab.next")
bind("p", "client.tab.previous")
bind(",", "client.tab.rename")
bind("shift+7", "client.tab.close")          -- &
bind("shift+1", "pane.move_to_new_tab")      -- !（ペインを新しいタブに出す。tmux の break-pane）
-- Rex のタブは 1 から数える（tmux の既定の 0 からとは違う）。
for i = 1, 9 do
  bind(tostring(i), "client.tab.goto", { index = i })
end

-- ---------------------------------------------------------------------------
-- ペイン
-- ---------------------------------------------------------------------------
-- 分割は tmux の % " でなく、線の向きで覚えやすい | - にする。
bind("shift+\\", "pane.split", { direction = "right" })          -- |（US 配列）
bind("shift+[IntlYen]", "pane.split", { direction = "right" })   -- |（JIS 配列の shift+¥）
bind("-", "pane.split", { direction = "down" })

bind("left", "pane.focus", { direction = "left" })
bind("right", "pane.focus", { direction = "right" })
bind("up", "pane.focus", { direction = "up" })
bind("down", "pane.focus", { direction = "down" })
-- 矢印と同じことを vim 風の h j k l でもできるようにする
bind("h", "pane.focus", { direction = "left" })
bind("j", "pane.focus", { direction = "down" })
bind("k", "pane.focus", { direction = "up" })
bind("l", "pane.focus", { direction = "right" })
bind("o", "pane.focus_next")
-- tmux の last-pane。Rex のものはタブやセッションをまたいで、直前にいたペインへ戻る。
bind(";", "client.navigate.back")

bind("z", "pane.zoom")
bind("x", "pane.close")

-- 大きさの変更。prefix → r で resize モードに入り、h j k l か矢印で続けて変える（1 回で 5%）。
-- = で大きさをそろえ、esc・enter・q で抜ける。
-- tmux の bind -r（続けて押せる）の代わり。Rex には repeat-time のようなタイマーが無く、モードは自分で
-- 抜けるまで続くので、モードの中では割り当てたキー以外を無視する（exclusive）。打った文字がシェルに入らない。
rex.mode("resize", { exclusive = true })
bind("r", "client.mode.enter", { name = "resize" })

local resize_keys = {
  left  = { "h", "left" },
  down  = { "j", "down" },
  up    = { "k", "up" },
  right = { "l", "right" },
}
for direction, keys in pairs(resize_keys) do
  for _, key in ipairs(keys) do
    rex.bind("resize/" .. key, "pane.resize", { direction = direction })
  end
end
rex.bind("resize/=", "pane.balance")
rex.bind("resize/enter", "client.mode.exit")
rex.bind("resize/q", "client.mode.exit")

-- ---------------------------------------------------------------------------
-- コピーモード
-- ---------------------------------------------------------------------------
-- tmux と同じく [ で入り、] で貼り付ける。コピーモードの中のキーは Rex の既定が tmux の copy-mode-vi と
-- ほぼ同じ（h j k l、v / shift+v / ctrl+v で選択、y でコピー、/ ? で検索、q か esc で抜ける）なので変えない。
bind("[", "pane.copy_mode.enter")
bind("]", "pane.paste")

-- cmd+[ ・cmd+] で、コピーモードに入って前・次のプロンプトへ飛び、カーソルをそのプロンプトの行に置く。
-- そのまま shift+v などで選び始められる。Neovim の端末で前後のプロンプトへ飛ぶ [[ ]] に合わせて括弧にした。
-- Rex の既定の cmd+up・cmd+down（client.prompt.*）は画面をスクロールするだけで、コピーモードのカーソルは
-- ついてこない。飛ぶとそのプロンプトが画面の一番上に来るので、続けてカーソルを画面の一番上（shift+h）へ動かす。
-- Rex ではコピーモードの中だけで効くキーを足せないので、[[ ]] そのものは割り当てられない
-- （シェルで [ を打てなくなる）。プロンプトの区切りは .zshrc で送っている（OSC 133）。
for _, p in ipairs({ { key = "[", dir = "previous", title = "Previous" }, { key = "]", dir = "next", title = "Next" } }) do
  local name = "copy_prompt_" .. p.dir
  rex.action{
    name = name,
    title = "Copy Mode at " .. p.title .. " Prompt",
    run = function()
      rex.client.queue("pane.copy_mode.enter")
      rex.client.queue("client.prompt." .. p.dir)
      rex.client.queue("pane.copy_mode.move", { to = "screen_top" })
    end,
  }
  rex.bind("cmd+" .. p.key, name)
end

-- ---------------------------------------------------------------------------
-- セッション
-- ---------------------------------------------------------------------------
bind("s", "session.switch")
bind("w", "session.switch")
bind("shift+4", "session.rename")        -- $
bind("shift+9", "session.previous")      -- (
bind("shift+0", "session.next")          -- )

-- ghq のリポジトリを fzf で選び、owner/repo という名前のセッションに切り替える（無ければ作る）。
-- アクションの中には端末が無く fzf を動かせないので、浮かぶペインを開いてその中でスクリプトを動かす。
-- コマンドは zsh -c で動かし、~/.zshenv の PATH（mise の ghq・fzf）を通す。fzf が終わるとペインは閉じる。
rex.action{
  name = "ghq_session",
  title = "Open ghq Repository Session",
  run = function(ctx)
    local script = os.getenv("HOME") .. "/.config/rex/scripts/ghq-session.sh"
    local _, err = rex.session.new_layer{
      bounds = { 0.1, 0.1, 0.8, 0.8 },
      focus = true,
      layout = rex.layout.block{
        flavor = "com.superlogical.terminal.shell",
        options = { command = { "/bin/zsh", "-c", 'exec "$0" "$1"', script, ctx.client_id } },
      },
    }
    if err then error(err) end
  end,
}
bind("g", "ghq_session")

-- ---------------------------------------------------------------------------
-- その他
-- ---------------------------------------------------------------------------
-- tmux の : （コマンドの入力）と ? （キーの一覧）。Rex ではコマンドパレットにショートカットも出る。
bind("shift+;", "client.palette.toggle")   -- :
bind("shift+/", "client.palette.toggle")   -- ?
