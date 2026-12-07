-- Kotlin の LSP（kotlin-lsp。JetBrains 製で、まだ Alpha）。kotlin-lsp は mise で全体に入れている。
-- https://github.com/Kotlin/kotlin-lsp
-- Neovim は 'runtimepath' の lsp/<名前>.lua を読んで設定にする。有効にするのは lua/config/lsp.lua の vim.lsp.enable。
-- ライブラリの定義へ飛んだ先（jar://）を開く仕組みも lua/config/lsp.lua にある。
--
-- kotlin-lsp のサーバーは重い。索引を作っているあいだは 1 つで 3.5〜5GB、作り終えて 1〜2 分たつと 1GB ほどになる。
-- メモリが足りなくならないように、次のようにしている。
--   - サーバーは lsp-router を通して起動し、Claude Code（~/.local/bin/kotlin-lsp-claude）と一緒に使う。
--     lsp-router は root ごとにサーバーを 1 つだけ起動し、最後のクライアントが切ってから 10 秒で終わらせる
--   - 同時に動かすサーバー（root）は 2 つまで。3 つ目は知らせて始めない
--   - 新しくサーバーを起動するのは 1 つずつ。ほかの起動（Claude Code のものも）の最初の読み込みが終わるまで待つ
-- root を決める・数を抑える・1 つずつ起動する決まりは、Claude Code の起動コマンドと同じにしている。片方を変えたら、もう片方も変える。
--
-- root は、Neovim と Claude Code で同じサーバーを使えるように、リポジトリの一番上にする（Claude Code は起動したフォルダを root にする）。
-- モノレポ（mise で管理し、apps/ の下にアプリを並べる）では、一番上に Gradle のビルドが無いので、そのままでは何も読み込まない。
-- 一番上の .vscode/settings.json に、読み込むビルドを並べておく（VS Code の拡張と同じ設定）:
--   { "intellij.projects": [{ "type": "gradle", "path": "apps/kotlin-api" }, { "type": "gradle", "path": "apps/kotlin-worker" }] }
-- 下の init_options の subproject で、サーバーがこのファイルを読む（無ければ、root のビルドをそのまま読み込む）。
--
-- 試用版（EAP）なので期限がある。期限が近いと、1 日 1 回、Neovim で知らせる。
-- /tmp（/private/tmp）の下のプロジェクトでは、索引作りが終わらずにくり返す（kotlin-lsp の不具合。ログも溜まり続ける）。
-- そこでは知らせずに LSP を始めない。

-- ホーム。vim.system の結果を受け取る関数の中では vim.env を読めない（fast event）ので、先に読んでおく
local home = assert(vim.env.HOME)
local cache = vim.fn.expand("~/Library/Caches/JetBrains/IntelliJServer")
local state = vim.fs.joinpath(vim.env.XDG_STATE_HOME or vim.fn.expand("~/.local/state"), "kotlin-lsp")
-- 同時に動かすサーバー（root）の数の上限
local max_servers = 2
-- 起動中の印（Claude Code の起動コマンドと共通）。中断されて残っても、この秒数で無効になる
local lock = vim.fs.joinpath(state, "starting")
local lock_stale = 180

local function exists(path)
  return vim.uv.fs_stat(path) ~= nil
end

-- kotlin-lsp がそのまま読み込めるフォルダか（Gradle・Maven のビルドがある）、
-- .vscode/settings.json の intellij.projects に読み込むビルドを並べてあるか（モノレポ）
local function is_build_root(dir)
  for _, name in ipairs({ "settings.gradle.kts", "settings.gradle", "build.gradle.kts", "build.gradle", "pom.xml" }) do
    if exists(vim.fs.joinpath(dir, name)) then
      return true
    end
  end
  local vscode = vim.fs.joinpath(dir, ".vscode", "settings.json")
  return exists(vscode) and table.concat(vim.fn.readfile(vscode), "\n"):find('"intellij.projects"', 1, true) ~= nil
end

-- リポジトリの一番上が読み込めるならそこ。読み込めなければ（Gradle がサブフォルダにだけある）、リポジトリの中で
-- いちばん外の settings.gradle(.kts)、それも無ければいちばん外の build.gradle(.kts)・pom.xml のあるフォルダ。
-- 内側の build.gradle（マルチプロジェクトの各モジュール）を root にすると、そのモジュールしか読み込まない
local function root_of(file)
  local top = vim.fs.root(file, ".git")
  if top and is_build_root(top) then
    return top
  end
  local opts = { upward = true, path = vim.fs.dirname(file), stop = top and vim.fs.dirname(top), limit = math.huge }
  local found = vim.fs.find({ "settings.gradle.kts", "settings.gradle" }, opts)
  if #found == 0 then
    found = vim.fs.find({ "build.gradle.kts", "build.gradle", "pom.xml" }, opts)
  end
  return found[#found] and vim.fs.dirname(found[#found])
end

-- lsp-router は root ごとに、--system-path …/instances/<root のパスの sha256 の先頭 16 文字> でサーバーを起動する。
-- 索引も workspaces/<同じ文字列> に置く
local function hash_of(root)
  return vim.fn.sha256(root):sub(1, 16)
end

-- 動いているサーバー（{ [hash] = true }）。root が読み取れない行（kotlin-lsp の版が上がって形が変わった、など）も、
-- 別の root のサーバーとして数える（数え漏らすと上限が効かなくなる）。
-- パターンの [k]・[-] は、このパターンを含むコマンドに当たらないようにするため
local function servers()
  local found = {}
  for _, line in ipairs(vim.fn.systemlist({ "pgrep", "-fl", "[k]otlin-server-.*[-]-multi-client" })) do
    found[line:match("/instances/(%x+)") or line] = true
  end
  return found
end

-- 起動中の印を取る。印はフォルダで、作れたら取れた（作るのは 1 つしか成功しない）
local function try_lock()
  vim.fn.mkdir(state, "p")
  if vim.uv.fs_mkdir(lock, tonumber("700", 8)) then
    return true
  end
  local stat = vim.uv.fs_stat(lock)
  if stat and os.time() - stat.mtime.sec > lock_stale then
    vim.uv.fs_rmdir(lock)
    return vim.uv.fs_mkdir(lock, tonumber("700", 8)) == true
  end
  return false
end

-- この Neovim が起動し、最初の読み込みがまだ終わっていないサーバーの root。ここにあるあいだ、起動中の印を持っている
local starting = {} ---@type table<string, true>

local function finish_start(root)
  if starting[root] then
    starting[root] = nil
    vim.uv.fs_rmdir(lock)
  end
end

-- Neovim を閉じるときは、クライアントの終わり（on_exit）を待たないので、ここで印を外す。
-- 外さないと、次にサーバーを起動するときに、印が無効になるまで（lock_stale 秒）黙って待つことになる
vim.api.nvim_create_autocmd("VimLeavePre", {
  group = vim.api.nvim_create_augroup("lsp_kotlin", { clear = true }),
  desc = "Kotlin の LSP の起動中の印を外す",
  callback = function()
    for root in pairs(starting) do
      finish_start(root)
    end
  end,
})

local function has_client(root, except_id)
  return vim.iter(vim.lsp.get_clients({ name = "kotlin", _uninitialized = true })):any(function(client)
    return client.root_dir == root and client.id ~= except_id and not client:is_stopped()
  end)
end

-- サーバーを使ってよいかを決め、よければ on_dir(root) を呼ぶ。動いているサーバーがあればそれを使う。
-- 新しく起動するなら、起動中の印を取ってから数える（数えてから起動が見えるまでのあいだに、ほかが起動して上限を超えないように）。
-- 印が取れなければ、1 秒ごとに取り直す。印が無効になる（lock_stale 秒）より少し長く待っても取れなければ、知らせてあきらめる
local function start_when_allowed(root, on_dir, tries)
  if has_client(root) or starting[root] or servers()[hash_of(root)] then
    return on_dir(root)
  end
  if not try_lock() then
    if tries < lock_stale + 30 then
      vim.defer_fn(function()
        start_when_allowed(root, on_dir, tries + 1)
      end, 1000)
    else
      vim.notify("Kotlin の LSP を始めませんでした。ほかのサーバーの起動が終わりません。:e で開き直してください", vim.log.levels.WARN)
    end
    return
  end
  local running = servers()
  if running[hash_of(root)] then
    vim.uv.fs_rmdir(lock)
    return on_dir(root)
  end
  local count = vim.tbl_count(running)
  if count >= max_servers then
    vim.uv.fs_rmdir(lock)
    vim.notify(
      ("Kotlin の LSP を始めませんでした。ほかのリポジトリのサーバーが %d 個動いています（メモリのため %d 個まで）。閉じてから :e で開き直してください"):format(count, max_servers),
      vim.log.levels.WARN
    )
    return
  end
  starting[root] = true
  on_dir(root)
end

-- 使う kotlin-lsp の bin フォルダ。mise の全体の設定のもの（latest）を、起動するたびにホームで調べる。
-- プロジェクトのフォルダで調べると、そのプロジェクトの mise.toml を読み、信頼していなければ失敗する（clone した直後など）
local function bin_dir()
  local result = vim.system({ "mise", "where", "kotlin-lsp" }, { cwd = home, text = true }):wait()
  if result.code ~= 0 then
    return nil
  end
  return vim.fn.glob(vim.fs.joinpath(vim.trim(result.stdout), "kotlin-server-*", "bin"), false, true)[1]
end

-- stamp のファイルが 1 日以上前のもの（か、無い）なら、触って true を返す
local function once_a_day(stamp)
  local stat = vim.uv.fs_stat(stamp)
  if stat and os.time() - stat.mtime.sec < 24 * 60 * 60 then
    return false
  end
  vim.fn.mkdir(vim.fs.dirname(stamp), "p")
  vim.fn.writefile({}, stamp)
  return true
end

-- 期限が 7 日以内なら知らせる。新しい版が出ていれば上げ方を、まだ出ていなければそう伝える（出るまで間が空くことがある）
local function check_license(bin)
  if not once_a_day(vim.fs.joinpath(state, "license-checked")) then
    return
  end
  vim.system({ bin .. "/kotlin-lsp", "license", "status" }, { text = true }, function(status)
    local days = tonumber((status.stdout or ""):match("%((%d+) days? left%)"))
    if not days or days > 7 then
      return
    end
    vim.system({ "mise", "outdated", "kotlin-lsp", "--json" }, { cwd = home, text = true }, function(outdated)
      local ok, json = pcall(vim.json.decode, outdated.stdout or "")
      local newer = ok and type(json) == "table" and json["kotlin-lsp"] and json["kotlin-lsp"].latest
      local next_step = newer and ("`mise upgrade kotlin-lsp` で %s に上げてください"):format(newer)
        or "新しい版はまだ出ていません"
      vim.schedule(function()
        vim.notify(("kotlin-lsp の期限まで、あと %d 日です。%s"):format(days, next_step), vim.log.levels.WARN)
      end)
    end)
  end)
end

-- "$/progress" の終わり（end）には title が無いので、"Importing"（ビルドの読み込みと索引作り）の token を覚えておく
local importing = {} ---@type table<string, true>

---@type vim.lsp.Config
return {
  filetypes = { "kotlin" },
  -- root の .vscode/settings.json の intellij.projects を読ませる（上のコメント）。公式のドキュメントには無い値で、
  -- VS Code の拡張が使っているもの。Claude Code のプラグインにも同じ値を書いている。lsp-router は最初のクライアントの値を使う
  init_options = { projects = { { type = "subproject", path = "." } } },
  root_dir = function(bufnr, on_dir)
    local file = vim.api.nvim_buf_get_name(bufnr)
    -- ファイルだけ。jar:// は lua/config/lsp.lua で、飛ぶ前のサーバーにつなぐ
    if not vim.startswith(file, "/") then
      return
    end
    local root = root_of(file)
    -- Claude Code はシンボリックリンクを解いたパスを root として送る（サーバーはそのパスで分ける）ので、合わせる
    root = root and vim.uv.fs_realpath(root)
    if not root or vim.startswith(root, "/private/tmp/") then
      return
    end
    -- 起動中の印を待っているあいだに、バッファが閉じられることがある
    start_when_allowed(root, function(r)
      if vim.api.nvim_buf_is_loaded(bufnr) then
        on_dir(r)
      else
        finish_start(r)
      end
    end, 0)
  end,
  cmd = function(dispatchers, config)
    local bin = bin_dir()
    if not bin then
      -- kotlin-lsp が入っていない。error() にすると通知が出るので、すぐに正常に終わるコマンドを起動して、知らせずに LSP を止める
      finish_start(config.root_dir)
      return vim.lsp.rpc.start({ "true" }, dispatchers)
    end
    check_license(bin)
    -- lsp-router は root で動かす（Claude Code も、起動したフォルダ = root で動かす）。
    -- GUI から起動した Neovim には .zshenv の GRADLE_USER_HOME が無く、サーバーの Gradle が ~/.gradle を使ってしまうので、渡す。
    -- ANDROID_HOME・ANDROID_USER_HOME も同じで、無いと Android のプロジェクトを読み込めない（SDK が見つからない）か、~/.android を使う
    local data = vim.env.XDG_DATA_HOME or vim.fs.joinpath(home, ".local", "share")
    return vim.lsp.rpc.start({ bin .. "/lsp-router", "--server-launcher", bin .. "/kotlin-lsp" }, dispatchers, {
      cwd = config.root_dir,
      env = {
        GRADLE_USER_HOME = vim.env.GRADLE_USER_HOME or vim.fs.joinpath(data, "gradle"),
        ANDROID_HOME = vim.env.ANDROID_HOME or vim.fs.joinpath(data, "android", "sdk"),
        ANDROID_USER_HOME = vim.env.ANDROID_USER_HOME or vim.fs.joinpath(data, "android", "user"),
      },
    })
  end,
  -- 古い索引とログを片付ける（1 日 1 回。中で判断する）。サーバーが動き出してから動かす。
  -- 片付けは動いているサーバーのものを残すので、これから使う root の索引が古くても消さない
  on_init = function()
    local cleanup = vim.fn.expand("~/.local/bin/kotlin-lsp-cleanup")
    if vim.fn.executable(cleanup) == 1 then
      vim.system({ cleanup })
    end
  end,
  handlers = {
    -- この Neovim が起動したサーバーの最初の読み込みが終わったら、起動中の印を外す
    ["$/progress"] = function(err, result, ctx, config)
      vim.lsp.handlers["$/progress"](err, result, ctx, config)
      local value = result and result.value
      if type(value) ~= "table" then
        return
      end
      local key = ctx.client_id .. ":" .. tostring(result.token)
      if value.kind == "begin" and value.title == "Importing" then
        importing[key] = true
      elseif value.kind == "end" and importing[key] then
        importing[key] = nil
        local client = vim.lsp.get_client_by_id(ctx.client_id)
        if client then
          finish_start(client.root_dir)
        end
      end
    end,
  },
  -- 最初の読み込みが終わる前にクライアントが終わったら（起動に失敗した、閉じた）、起動中の印を外す
  on_exit = function(_, _, client_id)
    vim.schedule(function()
      for root in pairs(starting) do
        if not has_client(root, client_id) then
          finish_start(root)
        end
      end
    end)
  end,
}
