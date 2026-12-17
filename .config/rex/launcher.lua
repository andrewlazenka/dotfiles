-- Native project launcher: pick a host, then a project, then open or
-- reattach to its agents / nvim / terminals session on that host.
local M = {}

local LOCAL = "local"
local TERMINAL = "com.superlogical.terminal"
local SHELL = "com.superlogical.terminal.shell"

-- In a remote session's action context, Rex routes even unscoped rex.call
-- requests to ctx.server. Use the on-machine CLI to reach the local server.
local function local_cli()
    -- Rex.app's server may run without rex on PATH.
    local bundled = os.getenv("HOME") .. "/Library/Application Support/com.superlogical.rex/"
        .. "RexServer/Versions/Current/Rex Server.app/Contents/MacOS/rex"
    local file = io.open(bundled, "r")
    if not file then return "rex" end
    file:close()
    return bundled
end

local function local_call(method, args)
    local r, err = rex.exec({ local_cli(), "--autostart=false", "api", "call", method,
        args and rex.json.encode(args) or "{}" }, {
        env = { REX_SERVER = false },
        timeout = 5,
    })
    if not r then return nil, err end
    if not r.ok then return nil, r.stderr ~= "" and r.stderr or ("rex exited with code " .. r.code) end
    return rex.json.decode(r.stdout)
end

local function api(host, ctx)
    if host ~= LOCAL then return rex.server(host) end
    if ctx and ctx.server then return { call = local_call } end
    return rex
end

local function check(result, err, what)
    if result == nil then error(what .. ": " .. tostring(err), 0) end
    return result
end

-- A home directory (macOS, Linux, or root) rather than a code project.
function M.is_home(cwd)
    cwd = cwd:gsub("/+$", "")
    return cwd == os.getenv("HOME") or cwd:match("^/Users/[^/]+$") ~= nil
        or cwd:match("^/home/[^/]+$") ~= nil or cwd == "/root"
end

local function basename(path)
    return path:match("([^/]+)$") or path
end

-- Session label: the project's directory name, or org/project when another
-- project on the same host (in `dirs`) has the same directory name.
function M.label(cwd, dirs)
    if M.is_home(cwd) then return "home" end
    cwd = cwd:gsub("/+$", "")
    local name = basename(cwd)
    local label = name
    for _, dir in ipairs(dirs or {}) do
        dir = dir:gsub("/+$", "")
        if dir ~= cwd and basename(dir) == name then
            label = cwd:match("([^/]+/[^/]+)$") or name
            break
        end
    end
    assert(#label <= 128, "project label is too long")
    return label
end

local function sessions_by_label(srv)
    local list, err = srv.call("session.list")
    check(list, err, "session.list")
    local by_label = {}
    for _, s in ipairs(list.sessions or {}) do
        if s.label then by_label[s.label] = s.session_id end
    end
    return by_label
end

-- Directory listing ---------------------------------------------------------

local function is_visible(name)
    return name:sub(1, 1) ~= "."
end

local function sorted(names)
    table.sort(names, function(a, b) return a:lower() < b:lower() end)
    return names
end

-- Local: `find` is fast and needs no terminal block.
local function local_projects()
    local home = os.getenv("HOME")
    local r = check(rex.exec({ "find", home .. "/code", "-mindepth", "2", "-maxdepth", "2",
        "-type", "d", "-not", "-path", "*/.*" }, { timeout = 10 }), nil, "find")
    local dirs = {}
    for line in r.stdout:gmatch("[^\n]+") do dirs[#dirs + 1] = line end
    return sorted(dirs), home
end

-- Remote: rex.exec only runs locally, so borrow a terminal block on the remote
-- server and ask it to list directories (com.superlogical.terminal.list_dir).
-- If the host has no sessions yet, a throwaway one is created and destroyed.
-- fn must not raise (pcall would block Rex's pausing calls); it returns
-- results or nil, err.
local function with_remote_block(srv, fn)
    local list, err = srv.call("session.list")
    check(list, err, "session.list")
    for _, s in ipairs(list.sessions or {}) do
        srv.call("session.attach", { session_id = s.session_id })
        local blocks = srv.call("session.list_blocks", { session_id = s.session_id })
        for _, b in ipairs(blocks and blocks.blocks or {}) do
            if b.creator_name == TERMINAL then
                local a, b2 = fn(s.session_id, b.block_id)
                srv.call("session.detach", { session_id = s.session_id })
                return a, b2
            end
        end
        srv.call("session.detach", { session_id = s.session_id })
    end

    local tmp, cerr = srv.call("session.create", {
        label = "launcher-tmp",
        initial_windows = { { layout = rex.layout.block{ flavor = SHELL } } },
    })
    check(tmp, cerr, "session.create")
    local a, b2 = fn(tmp.session_id, tmp.initial_windows[1].block_ids[1])
    srv.call("session.destroy", { session_id = tmp.session_id })
    return a, b2
end

local function remote_projects(srv)
    return with_remote_block(srv, function(sid, bid)
        local function ls(path)
            local r, err = srv.call(TERMINAL .. ".list_dir",
                { session_id = sid, block_id = bid, args = { path = path } })
            if r == nil then
                rex.log("warn", "launcher: list_dir " .. path .. ": " .. tostring(err))
                return { status = "error", entries = {} }
            end
            return r
        end
        local root = ls("~/code")
        if root.status ~= "ok" then return {}, root.home end
        local dirs = {}
        for _, org in ipairs(root.entries or {}) do
            if is_visible(org.name) then
                local sub = ls(root.path .. "/" .. org.name)
                for _, repo in ipairs(sub.status == "ok" and sub.entries or {}) do
                    if is_visible(repo.name) then
                        dirs[#dirs + 1] = sub.path .. "/" .. repo.name
                    end
                end
            end
        end
        return sorted(dirs), root.home
    end)
end

-- Prompts -------------------------------------------------------------------

function M.pick_host()
    local items = { { id = LOCAL, title = "Local", subtitle = "This machine", icon = "terminal" } }
    for _, label in ipairs(rex.servers()) do
        items[#items + 1] = { id = label, title = label, icon = "server" }
    end
    return rex.ui.pick{
        title = "Launch project on…",
        placeholder = "Filter hosts",
        confirm = "Choose host",
        items = items,
    }
end

function M.projects(host)
    local dirs, home
    if host == LOCAL then dirs, home = local_projects() else dirs, home = remote_projects(api(host)) end
    return dirs or {}, home
end

-- Returns the chosen directory (or nil, why) and the project list it came from.
function M.pick_project(host, ctx)
    local srv = api(host, ctx)
    local dirs, home = M.projects(host)
    local running = sessions_by_label(srv)

    local open, closed = {}, {}
    for _, dir in ipairs(dirs) do
        local is_open = running[M.label(dir, dirs)] ~= nil
        local item = {
            id = dir,
            title = dir:match("([^/]+)$") or dir,
            subtitle = (home and home ~= "" and dir:sub(1, #home) == home) and ("~" .. dir:sub(#home + 1)) or dir,
            icon = is_open and "star" or "folder",
            detail = is_open and "open" or nil,
        }
        table.insert(is_open and open or closed, item)
    end
    for _, item in ipairs(closed) do open[#open + 1] = item end

    -- Static first option: work from the home directory, outside any project.
    if home and home ~= "" then
        local home_open = running["home"] ~= nil
        table.insert(open, 1, {
            id = home,
            title = "Home",
            subtitle = "~ · no project",
            icon = "person",
            detail = home_open and "open" or nil,
        })
    end

    local choice, why = rex.ui.pick{
        title = "Open project" .. (host == LOCAL and "" or (" on " .. host)),
        placeholder = "Filter projects, or type a path",
        confirm = "Open",
        allow_other = true,
        items = open,
    }
    if type(choice) == "table" then
        local path = choice.text:gsub("^%s+", ""):gsub("%s+$", "")
        if home and home ~= "" then path = path:gsub("^~", home) end
        choice = path
    end
    return choice, why, dirs
end

-- Opening -------------------------------------------------------------------

local function terminal(cwd, command)
    return rex.layout.block{
        flavor = SHELL,
        label = command or "shell",
        -- Interactive login zsh loads PATH and mise; /usr/bin/env finds zsh on macOS and Linux.
        options = {
            cwd = cwd,
            shell = "none",
            command = command and { "/usr/bin/env", "zsh", "-lic", "exec " .. command }
                or { "/usr/bin/env", "zsh", "-li" },
        },
    }
end

-- dirs is the host's project list, used to spot name collisions. It is
-- fetched when left out (e.g. `rex do launch_project host=… cwd=…`).
function M.open(host, cwd, dirs, ctx)
    local srv = api(host, ctx)
    if dirs == nil and not M.is_home(cwd) then dirs = M.projects(host) end
    local label = M.label(cwd, dirs)
    local session_id = sessions_by_label(srv)[label]
    local window_id
    local created = session_id == nil
    if created then
        local windows = {
            { window_label = "agents", layout = rex.layout.horizontal(0.5, terminal(cwd, "pi"), terminal(cwd, "claude")) },
            { window_label = "nvim", layout = terminal(cwd, "nvim") },
        }
        -- Home isn't a git repo, so it gets no lazygit tab.
        if not M.is_home(cwd) then
            windows[#windows + 1] = { window_label = "lazygit", layout = terminal(cwd, "lazygit") }
        end
        windows[#windows + 1] = { window_label = "shell", layout = terminal(cwd) }
        local session, err = srv.call("session.create", {
            label = label,
            initial_windows = windows,
        })
        check(session, err, "session.create")
        session_id = session.session_id
        window_id = session.initial_windows[1].window_id
    end
    return { host = host, session_id = session_id, window_id = window_id, created = created, cwd = cwd }
end

-- Show the session in the Rex app. Local sessions go through the client that
-- ran the action; remote sessions are shown by asking that remote server to
-- tell the same app (matched by its label) to select it.
function M.show(ctx, result)
    local args = { session_id = result.session_id, window_id = result.window_id }
    if result.host == LOCAL then
        rex.client.queue("session.select", args)
        return
    end

    local my_label
    local mine = api(LOCAL, ctx).call("client.list")
    for _, c in ipairs(mine and mine.clients or {}) do
        if c.client_id == ctx.client_id then my_label = c.info and c.info.label end
    end

    local srv = api(result.host)
    local remote = check(srv.call("client.list"), nil, "client.list")
    local target
    for _, c in ipairs(remote.clients or {}) do
        if c.info and c.info.kind == "app" then
            if my_label == nil or c.info.label == my_label then
                target = c.client_id
                break
            end
        end
    end
    if target == nil then
        rex.log("warn", "launch_project: no Rex app connected to " .. result.host .. " to show the session")
        return
    end
    local _, err = srv.call("client.perform", { client_id = target, action = "session.select", args = args })
    if err then rex.log("warn", "launch_project: session.select on " .. result.host .. ": " .. tostring(err)) end
end

M.LOCAL = LOCAL
return M
