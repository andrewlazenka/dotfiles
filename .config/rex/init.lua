-- Match tmux's prefix; press Ctrl+Space twice to send it to the terminal.
rex.bind("ctrl+space>ctrl+space", "pane.send_key", { key = "ctrl+space" })
rex.bind("ctrl+space>s", "session.switch")
rex.bind("cmd+s", "session.switch")
rex.bind("ctrl+space>c", "client.tab.new")
rex.bind("ctrl+space>n", "client.tab.next")
rex.bind("ctrl+space>p", "client.tab.previous")
rex.bind("ctrl+space>shift+5", "pane.split", { direction = "right" })
rex.bind("ctrl+space>shift+'", "pane.split", { direction = "down" })
rex.bind("ctrl+space>z", "pane.zoom")
rex.bind("ctrl+space>x", "pane.close")

rex.action{
    name = "open_project",
    title = "Open Project",
    description = "Pick a project and open or reattach to its agents, Neovim, and terminals workspace.",
    category = "Session",
    run = function(ctx)
        local window = assert(rex.session.new_window{
            window_label = "Open Project",
            focus = true,
            layout = rex.layout.block{
                flavor = "com.superlogical.terminal.shell",
                options = {
                    shell = "none",
                    command = { "/bin/zsh", "-lic", "rex_launch" },
                },
            },
        })
        rex.client.queue("session.select", {
            session_id = ctx.session_id,
            window_id = window.window_id,
        })
        rex.client.queue("client.tab.goto", { index = -1 })
        return window
    end,
}
rex.bind("ctrl+space>o", "open_project")

-- Native launcher (palette prompts): host → project → open or reattach.
-- `rex do launch_project host=homelab cwd=/home/andrew/code/org/repo` skips the prompts.
local config_dir = debug.getinfo(1, "S").source:match("^@(.*)/[^/]*$")
if config_dir then package.path = config_dir .. "/?.lua;" .. package.path end
local launcher = require("launcher")

rex.action{
    name = "launch_project",
    title = "Launch Project…",
    description = "Pick a host and a project, then open or reattach to its agents, Neovim, and terminals session.",
    category = "Session",
    keywords = "project open launch host remote homelab session workspace",
    args = { host = "string?", cwd = "string?" },
    run = function(ctx, args)
        local host = args.host
        if host == nil then
            local why
            host, why = launcher.pick_host()
            if host == nil then return { cancelled = why } end
        end
        local cwd, dirs = args.cwd, nil
        if cwd == nil then
            local why
            cwd, why, dirs = launcher.pick_project(host, ctx)
            if cwd == nil then return { cancelled = why } end
        end
        local result = launcher.open(host, cwd, dirs, ctx)
        launcher.show(ctx, result)
        return result
    end,
}
rex.bind("cmd+p", "launch_project")

-- A fresh pi agent in a new window of the current session, started in the
-- focused terminal's directory (falls back to the shell's default, ~).
local function focused_cwd(ctx)
    if ctx.block_id == nil then return nil end
    local proc = rex.call("com.superlogical.terminal.process", {
        session_id = ctx.session_id,
        block_id = ctx.block_id,
        args = {},
    })
    if proc == nil then return nil end
    return (proc.foreground and proc.foreground.cwd) or (proc.ancestors and proc.ancestors[1] and proc.ancestors[1].cwd)
end

rex.action{
    name = "new_pi",
    title = "New Pi Session",
    description = "Open a new window in the current session running a blank pi agent.",
    category = "Session",
    keywords = "pi agent new window blank",
    run = function(ctx)
        local options = {
            shell = "none",
            command = { "/usr/bin/env", "zsh", "-lic", "exec pi" },
        }
        options.cwd = focused_cwd(ctx)
        -- No window/block label: a label hides the terminal title, which pi
        -- (and the auto-session-name extension) use to name the tab.
        local window = assert(rex.session.new_window{
            focus = true,
            layout = rex.layout.block{
                flavor = "com.superlogical.terminal.shell",
                options = options,
            },
        })
        -- The app ignores session.select for a window it hasn't heard about yet,
        -- so give it a moment to receive the new window before selecting it.
        -- (rex.sleep is script-only, so shell out for the pause.)
        rex.exec({ "sleep", "0.3" }, { timeout = 2 })
        rex.client.queue("session.select", {
            session_id = ctx.session_id,
            window_id = window.window_id,
        })
        return window
    end,
}
rex.bind("ctrl+space>a", "new_pi")

-- Optional: setup/rexweb.sh installs this machine-local module.
local has_rexweb, rexweb = pcall(function() return require("rexweb") end)
if has_rexweb then rexweb.setup{} end
