# Rex のキー割り当て

Rex（ターミナルマルチプレクサ）を tmux 風のキーで操作する。設定は `~/.config/rex/init.lua` に Lua で書く。

- Rex のサーバーはファイルの変更を見張っていないので、変えたら `rex config reload` で読み直す
- `rex config check` で書き間違いを、`rex keymap` で読み込まれたキーとアプリからの警告を確かめる
- Rex の画面（Change Shortcut…）で変えたショートカットは `init.lua` より優先されるので、画面では変えない
- フォントなどアプリの設定は `init.lua` ではなく defaults にあるので、`30-macos.toml` で書く

プレフィックスは `ctrl+q`（2 回押すとターミナルに `ctrl+q` を送る）。zsh・Neovim・Claude Code の既定の割り当てと
いちばんぶつからないキーを選んだ（理由は `init.lua` のコメント）。

キーはすべて `ctrl+q` を押して離してから押す。

**タブ（tmux の window）**

| キー | 動作 | tmux との違い |
| --- | --- | --- |
| `c` | 新しいタブを作る | |
| `n` | 次のタブへ | |
| `p` | 前のタブへ | |
| `,` | タブの名前を変える | |
| `&` | タブを閉じる | |
| `1`〜`9` | 番号のタブへ移る | タブは 1 から数える |

**ペイン**

| キー | 動作 | tmux との違い |
| --- | --- | --- |
| `\|` | 右に分割 | tmux の `%` の代わり |
| `-` | 下に分割 | tmux の `"` の代わり |
| 矢印・`h` `j` `k` `l` | その向きのペインへ移る | `h` `j` `k` `l` は tmux の既定には無い |
| `o` | 次のペインへ | |
| `;` | 直前にいたペインへ戻る | タブやセッションをまたいで戻る |
| `z` | ペインをズームする・戻す | |
| `x` | ペインを閉じる | |
| `!` | ペインを新しいタブに出す | |
| `r` | resize モードに入る（下の表） | tmux の `bind -r` の代わり |

**resize モード**（`ctrl+q` は要らない）

| キー | 動作 |
| --- | --- |
| 矢印・`h` `j` `k` `l` | その向きに大きさを変える（1 回で 5%） |
| `=` | 大きさをそろえる |
| `esc` `enter` `q` | モードを抜ける |

時間では抜けず、モードの中では割り当てたキー以外を無視する（打った文字がシェルに入らない）。

**コピーモード**

| キー | 動作 | tmux との違い |
| --- | --- | --- |
| `[` | コピーモードに入る | コピーモードの中は Rex の既定（vi 風）のまま |
| `]` | 貼り付ける | |
| `cmd+[` | コピーモードに入り、前のプロンプトの行にカーソルを置く（`ctrl+q` は要らない） | Neovim の端末の `[[` に合わせた |
| `cmd+]` | コピーモードに入り、次のプロンプトの行にカーソルを置く（`ctrl+q` は要らない） | Neovim の端末の `]]` に合わせた |

Rex の既定の `cmd+↑`・`cmd+↓` も前後のプロンプトへ飛ぶが、画面をスクロールするだけでコピーモードのカーソルは
ついてこない。`cmd+[`・`cmd+]` は飛んだあとにカーソルを画面の一番上（そのプロンプトの行）へ動かすので、
そのまま `shift+v` などで選び始められる。Rex ではコピーモードの中だけで効くキーを足せないので、`[[` `]]` そのものは
割り当てられない（シェルで `[` を打てなくなる）。プロンプトの区切りは `.zshrc` で送っている（OSC 133）。

**セッション**

| キー | 動作 | tmux との違い |
| --- | --- | --- |
| `s` `w` | セッションを選ぶ | |
| `$` | セッションの名前を変える | |
| `(` | 前のセッションへ | |
| `)` | 次のセッションへ | |
| `g` | ghq のリポジトリを fzf で選び、`owner/repo` という名前のセッションに移る（無ければそのリポジトリで作る） | tmux には無い（下記） |

**その他**

| キー | 動作 |
| --- | --- |
| `ctrl+q` | ターミナルに `ctrl+q` を送る |
| `:` `?` | コマンドパレットを開く（ショートカットも出る） |

セッションの名前は CLI でも `rex session rename [セッション] 名前` で変えられる（セッションを省くと今いるセッション）。
起動時に作られる最初のセッションの名前（`sunlit-pine` のような自動の名前）を決める設定は無いが、
名前はサーバーを起動し直しても残るので、一度変えておけばよい。

`g` は `init.lua` の `ghq_session` アクションで、浮かぶペインを開いて `~/.config/rex/scripts/ghq-session.sh` を動かす。
Lua のアクションの中には端末が無く fzf を動かせないので、こうしている。esc で抜けると何もせずにペインを閉じる。
選んだセッションへの切り替えは CLI（`rex -C <client> do session.select`）で行うので、Rex のアプリの
Remote Control（Settings → General）をオンにしておく必要がある。`30-macos.toml` で `rex.client.remoteControl = true` にしている。

## テーマ

ダークのテーマを Catppuccin Mocha にしている。テーマのファイルは `~/.config/rex/themes/catppuccin-mocha.conf`
（[catppuccin/ghostty](https://github.com/catppuccin/ghostty) の `themes/catppuccin-mocha.conf` をそのまま置いたもの。MIT License）。

Rex はテーマを `init.lua` では選べず、取り込んだテーマを defaults の `Workspace.customThemes` に保存する。
テーマの ID（`Workspace.darkThemeID`）は取り込むたびに変わり、同じファイルを取り込み直すと別のテーマ（`Imported Theme 2`）として増える。
そのため chezmoi では取り込まず、新しい Mac では一度だけ次のコマンドで取り込む（Remote Control をオンにしておく）。

```bash
rex -C <クライアント> do client.theme.import path="$HOME/.config/rex/themes/catppuccin-mocha.conf"
```

`<クライアント>` は `rex client ls` の KIND が `app` の行の ID。取り込むと、そのテーマがダークのテーマになる。
名前は `Imported Theme` になるので、変えたいときはコマンドパレットのテーマの編集で変える。

参考（Rex 公式ドキュメント）:

- [Configuration File](https://www.superlogical.com/rex/docs/customize/config) — `init.lua` の置き場所と読み直し方
- [Keyboard Shortcuts](https://www.superlogical.com/rex/docs/customize/keyboard-shortcuts) — `rex.bind` とキーの書き方
- [Key Sequences](https://www.superlogical.com/rex/docs/customize/key-sequences) — `ctrl+q>c` のようなプレフィックス
- [Mac Actions](https://www.superlogical.com/rex/docs/reference/mac-actions) — アクションの一覧と既定のショートカット
- [Actions](https://www.superlogical.com/rex/docs/customize/actions) — `rex.action` で自分のアクションを作る
- [Lua API](https://www.superlogical.com/rex/docs/reference/lua) — `rex.session.new_layer`（浮かぶペイン）と `rex.layout.block`
