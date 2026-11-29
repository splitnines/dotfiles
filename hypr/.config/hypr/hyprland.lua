-- i3-inspired Hyprland config for Hyprland's Lua configuration API.
-- i3's Mod1 is Alt, not Super.
local mod = "ALT"
local home = "/home/rickey"

-- Replace the wildcard with host-specific hl.monitor(...) entries if needed.
-- The i3 file ~/.config/local/i3/config.local cannot be sourced here.
hl.monitor({
    output = "",
    mode = "preferred",
    position = "auto",
    scale = "auto",
})

hl.config({
    general = {
        layout = "dwindle",
        gaps_in = 6,
        gaps_out = 2,
        border_size = 1,
        col = {
            active_border = "rgba(61afefff)",
            inactive_border = "rgba(282c34ff)",
        },
    },
    dwindle = {
        preserve_split = true,
    },
    decoration = {
        rounding = 0,
        shadow = { enabled = false },
        blur = { enabled = false },
    },
    animations = {
        enabled = false,
    },
    input = {
        follow_mouse = 1,
    },
    misc = {
        force_default_wallpaper = 0,
        disable_hyprland_logo = true,
    },
})

-- Application placement and floating-window equivalents of i3 for_window.
-- Check classes with: hyprctl clients
hl.window_rule({
    name = "chromium-workspace",
    match = { class = "^(chromium|Chromium)$" },
    workspace = "4",
})
hl.window_rule({
    name = "thunderbird-workspace",
    match = { class = "^(thunderbird|Thunderbird)$" },
    workspace = "2",
})
hl.window_rule({
    name = "floating-terminal",
    match = { class = "^floating-term$" },
    float = true,
    size = "1100 700",
    move = "center",
})
hl.window_rule({
    name = "ffplay-camera",
    match = { class = "^ffplay$" },
    float = true,
    size = "306 174",
})
hl.window_rule({
    name = "flameshot",
    match = { class = "^(flameshot|Flameshot)$" },
    float = true,
    size = "1000 700",
    move = "center",
})

-- Startup: hyprland.start runs at session start, not on every config reload.
hl.on("hyprland.start", function()
    -- Wayland replacements for Polybar, hsetroot, xss-lock, and X11 clipboard.
    hl.exec_cmd("waybar")
    hl.exec_cmd("swaybg -c '#000000'")
    hl.exec_cmd("dunst")
    hl.exec_cmd("nm-applet")
    hl.exec_cmd("wl-paste -t text --watch clipman store")
    hl.exec_cmd("swayidle -w timeout 900 'swaylock -f -c 000000' timeout 915 'hyprctl dispatch dpms off' resume 'hyprctl dispatch dpms on' before-sleep
waylock -f -c 000000'")

    -- i3 starts on workspace 1, then launches these applications.
    hl.dispatch(hl.dsp.focus({ workspace = 1 }))
    hl.exec_cmd("thunderbird")
    hl.exec_cmd("st")
    hl.exec_cmd("chromium")
end)

local function run(keys, command, options)
    hl.bind(keys, hl.dsp.exec_cmd(command), options)
end

-- Notifications and audio.
run(mod .. " + SHIFT + A", "dunstctl history-pop")
run("XF86AudioRaiseVolume", "wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 5%+", { locked = true, repeating = true })
run("XF86AudioLowerVolume", "wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 5%-", { locked = true, repeating = true })
run("XF86AudioMute", "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle", { locked = true })
run("XF86AudioMicMute", "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle", { locked = true })
run(mod .. " + F1", "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle")
run("F2", "wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 5%-", { repeating = true })
run("F3", "wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 5%+", { repeating = true })
run(mod .. " + F4", "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle")

-- Brightness, keyboard lighting, and personal scripts.
run("F6", "brightnessctl set +5%", { repeating = true })
run("F5", "brightnessctl set 5%-", { repeating = true })
run(mod .. " + F9", "brightnessctl --device='tpacpi::kbd_backlight' set 2")
run(mod .. " + SHIFT + F9", "brightnessctl --device='tpacpi::kbd_backlight' set 0")
run(mod .. " + SHIFT + B", home .. "/.local/bin/btt")
run(mod .. " + SHIFT + F4", home .. "/.local/bin/camera-stream")
run(mod .. " + SHIFT + F5", home .. "/.local/bin/ffrecord")
run(mod .. " + Z", home .. "/.local/bin/sk")

-- Programs and launchers.
run(mod .. " + T", "kitty")
run(mod .. " + Return", "kitty tmux new-session")
run(mod .. " + SHIFT + Return", "kitty --class floating-term tmux new-session")
run(mod .. " + C", "kitty --class floating-term bc")
run(mod .. " + SHIFT + S", home .. "/.local/bin/bspell-rofi")
run(mod .. " + D", "rofi -config " .. home .. "/.config/rofi/config.rasi -show drun")
run(mod .. " + SHIFT + D", "rofi -config " .. home .. "/.config/rofi/config.rasi -show run")
run(mod .. " + period", "rofi -modi emoji -show emoji")
run(mod .. " + Escape", [[rofi -show power-menu -modi power-menu:rofi-power-menu -theme-str 'window { width: 12%; height: 15%; }']])
run(mod .. " + P", home .. "/.local/bin/passmenu-rofi")
run(mod .. " + SHIFT + W", home .. "/.local/bin/weather-select")
run(mod .. " + B", home .. "/.local/bin/browser-open")

-- Window management.
hl.bind(mod .. " + Q", hl.dsp.window.close())
hl.bind(mod .. " + F", hl.dsp.window.fullscreen({ mode = "fullscreen" }))
hl.bind(mod .. " + S", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mod .. " + SHIFT + space", hl.dsp.group.toggle())

-- Alt + drag, as with i3's floating_modifier.
hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

local directions = {
    H = "left",  J = "down", K = "up",   L = "right",
    left = "left", down = "down", up = "up", right = "right",
}
for key, direction in pairs(directions) do
    hl.bind(mod .. " + " .. key, hl.dsp.focus({ direction = direction }))
    hl.bind(mod .. " + SHIFT + " .. key,
        hl.dsp.window.move({ direction = direction }))
end

-- i3 workspace numbers 1–10; the 0 key selects workspace 10.
for i = 1, 10 do
    local key = i % 10
    hl.bind(mod .. " + " .. key, hl.dsp.focus({ workspace = i }))
    hl.bind(mod .. " + SHIFT + " .. key,
        hl.dsp.window.move({ workspace = i }))
end

-- i3 scratchpad's closest Hyprland equivalent: a special workspace.
hl.bind(mod .. " + SHIFT + minus",
    hl.dsp.window.move({ workspace = "special:scratchpad" }))
hl.bind(mod .. " + minus",
    hl.dsp.workspace.toggle_special("scratchpad"))

-- i3-style resize mode. Alt+R enters; Return, Escape, or Alt+R exits.
hl.bind(mod .. " + R", hl.dsp.submap("resize"))
hl.define_submap("resize", function()
    local steps = {
        H = { -5,  0 }, left  = { -5,  0 },
        J = {  0,  5 }, down  = {  0,  5 },
        K = {  0, -5 }, up    = {  0, -5 },
        L = {  5,  0 }, right = {  5,  0 },
    }
    for key, step in pairs(steps) do
        hl.bind(key,
            hl.dsp.window.resize({
                x = step[1], y = step[2], relative = true,
            }),
            { repeating = true })
    end
    hl.bind("Return", hl.dsp.submap("reset"))
    hl.bind("Escape", hl.dsp.submap("reset"))
    hl.bind(mod .. " + R", hl.dsp.submap("reset"))
end)

run("Print", "flameshot gui")
run(mod .. " + SHIFT + C", "hyprctl reload")
