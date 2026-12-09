# Claude Code の設定

| ファイル | 内容 |
| --- | --- |
| `~/.config/claude/CLAUDE.md` | すべてのプロジェクトで Claude Code に伝えること（GNU 版のコマンドを使う） |
| `~/.config/claude/settings.json` | `modify_settings.json` で、表示方式（`tui`）、ステータスライン（`statusLine`）、プロンプトサジェストの無効化（`promptSuggestionEnabled`）、既定の権限モード（`permissions.defaultMode` を `auto`）、使わないスキル（`skillOverrides`）、読ませないファイル（`permissions.deny`）、毎回確かめる操作（`permissions.ask`）、シェルスクリプトと TOML を整形・検査するフック（`hooks.PostToolUse`）だけをマージする。ほかのキーは Claude Code が書き換えるので管理しない |
| `~/.config/claude/scripts/statusline.sh` | ステータスライン。コンテキスト・5 時間・7 日の使用率をバーで出し、5 時間・7 日はリセットまでの残り時間も出す |
| `~/.config/claude/scripts/shell-hook.sh` | Claude が Write・Edit で書いたシェルスクリプト（拡張子が `.sh`・`.bash` か、shebang が sh・bash のもの）を shfmt で整形し、shellcheck の指摘を Claude に返して直させるフック。整形は `.editorconfig` があるプロジェクトでだけする（無いと shfmt はタブで字下げし、ほかのプロジェクトの書き方を崩すため）。zsh と chezmoi のテンプレート（`.tmpl`）は見ない |
| `~/.config/claude/scripts/toml-hook.sh` | Claude が Write・Edit で書いた TOML（`.toml`）を tombi で整形・検査するフック。構文の間違いや、JSON Schema にない設定名・違う型の値はエラーとして Claude に返して直させ、古い書き方などの警告は伝えるだけにする。整形は tombi の設定ファイル（`.tombi.toml` など）があるプロジェクトでだけする（無いと行末のコメントの揃えを崩すため）。chezmoi のテンプレート（`.tmpl`）は見ない |

表示方式は classic（`"tui": "default"`）にする。fullscreen は代替画面に描くので、会話がターミナルの
スクロールバックに残らず、Rex のコピーモードや `Cmd+F` で過去の会話をさかのぼれない。
`/tui fullscreen` で切り替えても、次の `chezmoi apply` で classic に戻る。

秘密の情報が入るファイルは `permissions.deny` で Claude Code に読ませない。どのモードでも効き、allow では打ち消せない。

- 対象（プロジェクト）: `.env`・`.env.*`（`.env.example` など見本は読める）・`.envrc`・`.dev.vars`・`secrets/`・mise の `*.local.toml`・
  秘密鍵や証明書（`*.pem`・`*.key` など）・`*.tfstate`・サービスアカウントの鍵
- 対象（ホーム）: SSH・GPG・クラウド（AWS は `config` を除く）・git と GitHub のトークン・Docker と Colima の鍵・パッケージのレジストリのトークン（npm・pip・uv）・
  DB のパスワード・age の鍵（mise・sops）・1Password の CLI・キーチェーン・シェルと DB クライアントの履歴・
  Claude Code 自身のログイン情報と `.claude.json`（MCP サーバーの API キーが入る）・プロンプトの履歴
- 頭に何も付けないルール（`.env` など）は起動したフォルダの下にしか効かないので、見本の例外が要らないものは `//**/` 付きでも書き、
  モノレポの上のフォルダやほかのリポジトリにあっても止める。`.env.*` は `!` で見本を除くために起動したフォルダの下だけに効く形にしている
  （`!` は `~/`・`//` で始まるルールからは除けない）
- Read を禁止すると、Edit・Write と、`cat`・`head`・`tail`・`sed` での読み込みも止まる。`grep -r` や、Python などのスクリプトが
  ファイルを開くのは止まらないので、万全ではない（止めるには sandbox が要るが、docker が使えなくなるので使っていない）
- `/path` は絶対パスではなく「設定ファイルの場所から」の意味になる。ホームは `~/`、どこでもは `//**/` で書く
- Claude Code が自分で足したルールは残す。`modify_settings.json` のルールは一度取り除いてから決めた順番で後ろに付け直す
  （`!` の例外は前のルールにしか効かないので、先に入っていた `!` が前に来ないようにする）

GitHub に出す操作（`git push`・`git -C <dir> push`、`gh pr create`・`merge`・`edit`・`comment`・`update-branch` など）は `permissions.ask` で、自動で許可するモードでも毎回確かめる。
PR を見るだけの操作（`view`・`list`・`diff`・`checks`）は聞かない。

参考（Claude Code 公式ドキュメント）: [Permissions](https://code.claude.com/docs/en/permissions)、
[Sandboxing](https://code.claude.com/docs/en/sandboxing)。禁止するファイルの一覧は
[Trail of Bits の設定](https://github.com/trailofbits/claude-code-config) などを参考にした。

参考:

- [Claude Code: Fullscreen rendering](https://code.claude.com/docs/en/fullscreen) — fullscreen と classic の違い
- [Claude Code settings: tui](https://code.claude.com/docs/en/settings-reference#tui)
- [Claude Code: Status line](https://code.claude.com/docs/en/statusline) — ステータスラインに渡される JSON と `refreshInterval`
- [Claude Code settings: promptSuggestionEnabled](https://code.claude.com/docs/en/settings-reference#promptsuggestionenabled)
