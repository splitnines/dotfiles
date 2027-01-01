-- MONITORS
-- Laptop screen on the left
hl.monitor({
    output = "eDP-1", mode = "preferred", position = "0x0", scale = 1,
})

-- External monitor on the right
hl.monitor({
    output = "HDMI-A-1", mode = "preferred", position = "1920x0", scale = 1,
})
-- hl.monitor({
--     output = "", mode = "preferred", position = "auto", scale = 1,
-- })

-- AUTOSTART
hl.on("hyprland.start", function()
    hl.exec_cmd("hypridle")
    hl.exec_cmd("waybar")
    hl.exec_cmd("dunst")
    hl.exec_cmd("thunderbird")
    hl.exec_cmd("kitty")
    hl.exec_cmd("firefox")
    hl.exec_cmd("wl-clip-persist -c both")
end)

-- ENVIRONMENT VARIABLES
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")

-- CONFIG
hl.config({
    input      = {
        follow_mouse = 2,
    },
    render     = {
        cm_auto_hdr = 0,
    },
    general    = {
        layout           = "scrolling",
        gaps_in          = 4,
        gaps_out         = 2,
        border_size      = 1,
        col              = {
            active_border   = "rgba(3a698fff)",
            inactive_border = "rgba(263b4dff)",
        },
        resize_on_border = true,
    },
    group      = {
        col = {
            border_active = "rgba(61afefff)",
            border_inactive = "rgba(263b4dff)",
        },
    },
    decoration = {
        rounding         = 8,
        rounding_power   = 3,
        active_opacity   = 1.0,
        inactive_opacity = 1.0,
        blur             = {
            enabled = false,
        },
    },
    -- dwindle    = {
    --     preserve_split = true,
    -- },
    misc       = {
        force_default_wallpaper  = 0,
        disable_hyprland_logo    = true,
        disable_splash_rendering = true,
        background_color         = 0x000000
    },
})

-- CURVES
hl.curve("easeOutQuint", { type = "bezier", points = { { 0.23, 1 }, { 0.32, 1 } } })
hl.curve("linear", { type = "bezier", points = { { 0, 0 }, { 1, 1 } } })
hl.curve("almostLinear", { type = "bezier", points = { { 0.5, 0.5 }, { 0.75, 1 } } })
hl.curve("quick", { type = "bezier", points = { { 0.15, 0 }, { 0.1, 1 } } })
hl.curve("easy", { type = "spring", mass = 1, stiffness = 700, damping = 50 })

-- ANIMATIONS
hl.animation({ leaf = "global", enabled = true, speed = 10, bezier = "default" })
hl.animation({ leaf = "border", enabled = true, speed = 5.39, bezier = "easeOutQuint" })
hl.animation({ leaf = "windows", enabled = true, speed = 2.47, bezier = "linear", style = "popin 87%", spring = "easy" })
hl.animation({ leaf = "fade", enabled = true, speed = 2.62, bezier = "quick" })
hl.animation({ leaf = "layers", enabled = true, speed = 3.81, bezier = "easeOutQuint" })
hl.animation({ leaf = "fadeLayers", enabled = true, speed = 1.59, bezier = "almostLinear" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 2.47, bezier = "almostLinear", style = "slide" })
hl.animation({ leaf = "zoomFactor", enabled = true, speed = 7, bezier = "quick" })

-- GESTURES
hl.gesture({
    fingers = 3,
    direction = "horizontal",
    action = "workspace"
})

-- KEYBINDINGS
local mainMod = "ALT"
local home = os.getenv("HOME")

hl.bind(mainMod .. " + F1", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"))
hl.bind("F2", hl.dsp.exec_cmd("wpctl set-volume -l 2.0 @DEFAULT_AUDIO_SINK@ 10%-"),
    { repeating = true })
hl.bind("F3", hl.dsp.exec_cmd("wpctl set-volume -l 2.0 @DEFAULT_AUDIO_SINK@ 10%+"),
    { repeating = true })
hl.bind(mainMod .. " + SHIFT + F4", hl.dsp.exec_cmd(home .. "/.local/bin/camera-stream"))
hl.bind("F5", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"), { locked = true, repeating = true })
hl.bind(mainMod .. " + SHIFT + F5", hl.dsp.exec_cmd(home .. "/.local/bin/ffrecord-wayland"))
hl.bind("F6", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"), { locked = true, repeating = true })
hl.bind("F9", hl.dsp.exec_cmd("brightnessctl --device='tpacpi::kbd_backlight' set 2"))
hl.bind(mainMod .. " + F9", hl.dsp.exec_cmd("brightnessctl --device='tpacpi::kbd_backlight' set 0"))
hl.bind(mainMod .. " + Return", hl.dsp.exec_cmd("kitty --class floating-term"))
hl.bind(mainMod .. " + Escape",
    hl.dsp.exec_cmd(
        [[rofi -show power-menu -modi power-menu:rofi-power-menu -theme-str 'window { width: 12%; height: 18%; }']]))
hl.bind(mainMod .. " + space", hl.dsp.window.cycle_next())
hl.bind(mainMod .. " + SHIFT + minus",
    hl.dsp.window.move({ workspace = "special:scratchpad" }))
hl.bind(mainMod .. " + minus", hl.dsp.workspace.toggle_special("scratchpad"))
hl.bind("Print", hl.dsp.exec_cmd("flameshot gui"))
hl.bind(mainMod .. " + SHIFT + A", hl.dsp.exec_cmd("dunstctl history-pop"))
hl.bind(mainMod .. " + B", hl.dsp.exec_cmd(home .. "/.local/bin/browser-open"))
hl.bind(mainMod .. " + SHIFT + B", hl.dsp.exec_cmd(home .. "/.local/bin/btt"))
hl.bind(mainMod .. " + C", hl.dsp.exec_cmd("kitty --class bc-term bc -q"))
hl.bind(mainMod .. " + D", hl.dsp.exec_cmd("rofi -config " .. home .. "/.config/rofi/config.rasi -show drun"))
hl.bind(mainMod .. " + SHIFT + D", hl.dsp.exec_cmd("rofi -config " .. home .. "/.config/rofi/config.rasi -show run"))
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd("kitty --class floating-term ranger"))
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen({ mode = "maximized" }))
hl.bind(mainMod .. " + M", hl.dsp.exec_cmd("kitty --class floating-term zsh -ic 'exec ms'"))
hl.bind(mainMod .. " + N", hl.dsp.exec_cmd("dunstctl set-paused toggle"))
hl.bind(mainMod .. " + P",
    hl.dsp.exec_cmd(home .. "/.local/bin/passmenu-rofi -theme-str 'window { width: 20%; height: 26%; }'"))
hl.bind(mainMod .. " + Q", hl.dsp.window.close())

hl.bind(mainMod .. " + R", hl.dsp.submap("resize"))
hl.define_submap("resize", function()
    for key, delta in pairs({
        h = { -5, 0 }, j = { 0, 5 }, k = { 0, -5 }, l = { 5, 0 },
        left = { -5, 0 }, down = { 0, 5 }, up = { 0, -5 }, right = { 5, 0 },
    }) do
        hl.bind(key, hl.dsp.window.resize({
            x = delta[1], y = delta[2], relative = true,
        }), { repeating = true })
    end
    hl.bind("Return", hl.dsp.submap("reset"))
    hl.bind("Escape", hl.dsp.submap("reset"))
    hl.bind(mainMod .. " + R", hl.dsp.submap("reset"))
end)

hl.bind(mainMod .. " + SHIFT + R", hl.dsp.exec_cmd("hyprctl reload"))

local float_geometry = {}

hl.bind(mainMod .. " + S", function()
    local win = hl.get_active_window()
    if not win then return end

    local id = win.stable_id

    if win.floating then
        -- Save floating geometry before returning to tiled mode
        float_geometry[id] = {
            x = win.at.x or win.at[1],
            y = win.at.y or win.at[2],
            w = win.size.x or win.size[1],
            h = win.size.y or win.size[2],
        }

        hl.dispatch(hl.dsp.window.float({ action = "toggle" }))
    else
        -- Switch to floating mode
        hl.dispatch(hl.dsp.window.float({ action = "toggle" }))

        local geo = float_geometry[id]

        if geo then
            -- Restore previous floating geometry
            hl.dispatch(hl.dsp.window.resize({
                x = geo.w, y = geo.h,
            }))
            hl.dispatch(hl.dsp.window.move({
                x = geo.x, y = geo.y, relative = false,
            }))
        else
            -- First time floating this window
            hl.dispatch(hl.dsp.window.resize({ x = 1000, y = 700 }))
            hl.dispatch(hl.dsp.window.center())
        end
    end
end)

hl.bind(mainMod .. " + T", hl.dsp.exec_cmd("kitty"))

hl.bind(mainMod .. " + X", function()
    local current = hl.get_active_monitor()
    if not current then return end

    for _, monitor in ipairs(hl.get_monitors()) do
        if monitor.id ~= current.id then
            hl.dispatch(hl.dsp.workspace.move({ monitor = monitor.id }))
            return
        end
    end
end)

-- map h, j, k and l
for key, direction in pairs({
    H = "left", J = "down", K = "up", L = "right",
    left = "left", down = "down", up = "up", right = "right",
}) do
    hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ direction = direction }))
    hl.bind(mainMod .. " + SHIFT + " .. key,
        hl.dsp.window.move({ direction = direction }))
end

-- map numbers to workspaces
for i = 1, 10 do
    local key = i % 10
    hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ workspace = i }))
    hl.bind(mainMod .. " + SHIFT + " .. key,
        hl.dsp.window.move({ workspace = i }))
end

hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- WINDOWS AND WORKSPACES
local suppressMaximizeRule = hl.window_rule({
    name           = "suppress-maximize-events",
    match          = { class = ".*" },

    suppress_event = "maximize",
})
suppressMaximizeRule:set_enabled(true)

-- WINDOW RULES
hl.window_rule({
    name     = "fix-xwayland-drags",
    match    = {
        class      = "^$",
        title      = "^$",
        xwayland   = true,
        float      = true,
        fullscreen = false,
        pin        = false,
    },
    no_focus = true,
})

hl.window_rule({
    name  = "calendar-below-waybar",
    match = { class = "^gsimplecal$" },
    float = true,
    move  = "(monitor_w-window_w)/2 50",
})

hl.window_rule({
    name  = "move-hyprland-run",
    match = { class = "hyprland-run" },
    move  = "20 monitor_h-120",
    float = true,
})

hl.window_rule({
    name = "firefox-ws4",
    match = { class = "^(firefox|Firefox)$" },
    workspace = "4 silent",
})

hl.window_rule({
    name = "thunderbird-ws2",
    match = { class = "^org[.]mozilla[.]Thunderbird$" },
    workspace = "2 silent",
})

hl.window_rule({
    name = "floating-term",
    match = { class = "^floating-term$" },
    float = true,
    size = "1100 700",
    move = "(monitor_w-window_w)/2 (monitor_h-window_h)/2",
})

hl.window_rule({
    name = "bc-term",
    match = { class = "^bc-term$" },
    float = true,
    size = "500 300",
    move = "(monitor_w-window_w)/2 (monitor_h-window_h)/2",
})

hl.window_rule({
    name = "ffplay-camera",
    match = { class = "^ffplay$" },
    float = true,
    pin = true,
    size = "306 174",
})

hl.window_rule({
    name = "flameshot",
    match = { class = "^[Ff]lameshot$" },
    float = true,
    border_size = 0,
    dim_around = true,
    no_shadow = true,
    size = "1000 700",
    move = "(monitor_w-window_w)/2 (monitor_h-window_h)/2",
})
