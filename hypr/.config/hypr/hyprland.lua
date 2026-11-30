------------------
---- MONITORS ----
------------------

-- local display_layout: internal 1920x1080 at (0,0), external at (1920,0).
-- Hyprland calls these connectors eDP-1 and HDMI-A-1 on this host.
hl.monitor({
    output = "eDP-1", mode = "1920x1080@60", position = "0x0", scale = 1,
})
hl.monitor({
    output = "HDMI-A-1", mode = "1920x1080@60", position = "1920x0", scale = 1,
})

-------------------
---- AUTOSTART ----
-------------------
hl.on("hyprland.start", function()
    hl.exec_cmd("hypridle")
    hl.exec_cmd("waybar")
    hl.exec_cmd("dunst")
    hl.exec_cmd("nm-applet")
    hl.exec_cmd("thunderbird")
    hl.exec_cmd("kitty")
    hl.exec_cmd("chromium")
end)


-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------

-- See https://wiki.hypr.land/configuring/core/environment-variables/

hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")

-----------------------
----- PERMISSIONS -----
-----------------------

-- See https://wiki.hypr.land/configuring/core/advanced-configuration/permissions/
-- Please note permission changes here require a Hyprland restart and are not applied on-the-fly
-- for security reasons

-- hl.config({
--   ecosystem = {
--     enforce_permissions = true,
--   },
-- })

-- hl.permission("/usr/(bin|local/bin)/grim", "screencopy", "allow")
-- hl.permission("/usr/(lib|libexec|lib64)/xdg-desktop-portal-hyprland", "screencopy", "allow")
-- hl.permission("/usr/(bin|local/bin)/hyprpm", "plugin", "allow")


-----------------------
---- LOOK AND FEEL ----
-----------------------

-- Refer to https://wiki.hypr.land/configuring/core/config-options/
hl.config({
    general = {
        gaps_in          = 4,
        gaps_out         = 6,
        border_size      = 1,
        col              = {
            active_border   = "rgba(61afefff)", -- OneDark blue
            inactive_border = "rgba(282c34ff)", -- OneDark background
        },
        resize_on_border = true,
        allow_tearing    = false,
        layout           = "dwindle",
    },

    decoration = {
        rounding         = 3,
        rounding_power   = 2,
        active_opacity   = 1.0,
        inactive_opacity = 1.0,
        shadow           = {
            enabled      = false,
            range        = 4,
            render_power = 3,
            color        = 0xee1a1a1a,
        },
        blur             = {
            enabled  = false,
            size     = 3,
            passes   = 1,
            vibrancy = 0.1696,
        },
    },
    animations = {
        enabled = true,
    },
})

-- Default curves and animations, see https://wiki.hypr.land/configuring/core/animations/
hl.curve("easeOutQuint", { type = "bezier", points = { { 0.23, 1 }, { 0.32, 1 } } })
hl.curve("easeInOutCubic", { type = "bezier", points = { { 0.65, 0.05 }, { 0.36, 1 } } })
hl.curve("linear", { type = "bezier", points = { { 0, 0 }, { 1, 1 } } })
hl.curve("almostLinear", { type = "bezier", points = { { 0.5, 0.5 }, { 0.75, 1 } } })
hl.curve("quick", { type = "bezier", points = { { 0.15, 0 }, { 0.1, 1 } } })

-- Default springs
hl.curve("easy", { type = "spring", mass = 1, stiffness = 238.1191, damping = 24.21279333 })

hl.animation({ leaf = "global", enabled = true, speed = 10, bezier = "default" })
hl.animation({ leaf = "border", enabled = true, speed = 5.39, bezier = "easeOutQuint" })
hl.animation({ leaf = "windows", enabled = true, speed = 4.79, spring = "easy" })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 4.1, spring = "easy", style = "popin 87%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 1.49, bezier = "linear", style = "popin 87%" })
hl.animation({ leaf = "fadeIn", enabled = true, speed = 1.73, bezier = "almostLinear" })
hl.animation({ leaf = "fadeOut", enabled = true, speed = 1.46, bezier = "almostLinear" })
hl.animation({ leaf = "fade", enabled = true, speed = 3.03, bezier = "quick" })
hl.animation({ leaf = "layers", enabled = true, speed = 3.81, bezier = "easeOutQuint" })
hl.animation({ leaf = "layersIn", enabled = true, speed = 4, bezier = "easeOutQuint", style = "fade" })
hl.animation({ leaf = "layersOut", enabled = true, speed = 1.5, bezier = "linear", style = "fade" })
hl.animation({ leaf = "fadeLayersIn", enabled = true, speed = 1.79, bezier = "almostLinear" })
hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 1.39, bezier = "almostLinear" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 1.94, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesIn", enabled = true, speed = 1.21, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesOut", enabled = true, speed = 1.94, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "zoomFactor", enabled = true, speed = 7, bezier = "quick" })

-- Ref https://wiki.hypr.land/configuring/core/rules/workspace-rules/
-- "Smart gaps" / "No gaps when only"
-- uncomment all if you wish to use that.
-- hl.workspace_rule({ workspace = "w[tv1]", gaps_out = 0, gaps_in = 0 })
-- hl.workspace_rule({ workspace = "f[1]",   gaps_out = 0, gaps_in = 0 })
-- hl.window_rule({
--     name  = "no-gaps-wtv1",
--     match = { float = false, workspace = "w[tv1]" },
--     border_size = 0,
--     rounding    = 0,
-- })
-- hl.window_rule({
--     name  = "no-gaps-f1",
--     match = { float = false, workspace = "f[1]" },
--     border_size = 0,
--     rounding    = 0,
-- })

-- See https://wiki.hypr.land/configuring/layouts/dwindle-layout/ for more
hl.config({
    dwindle = {
        preserve_split = true, -- You probably want this
    },
})

-- See https://wiki.hypr.land/configuring/layouts/master-layout/ for more
hl.config({
    master = {
        new_status = "master",
    },
})

-- See https://wiki.hypr.land/configuring/layouts/scrolling-layout/ for more
hl.config({
    scrolling = {
        fullscreen_on_one_column = true,
    },
})

----------------
----  MISC  ----
----------------

hl.config({
    misc = {
        force_default_wallpaper  = 0, -- plain background until a Wayland wallpaper tool is installed
        disable_hyprland_logo    = true,
        disable_splash_rendering = true,
        background_color         = 0xff000000
    },
})


----------------
---- LAYERS ----
----------------

hl.config({
    layers = {
        allow_new_top_layers_over_existing_fullscreen = true, -- Set to false to make newly mapped top layers render below existing covering fullscreen window
    },
})


---------------
---- INPUT ----
---------------

hl.config({
    input = {
        kb_layout    = "us",
        kb_variant   = "",
        kb_model     = "",
        kb_options   = "",
        kb_rules     = "",

        follow_mouse = 1,

        sensitivity  = 0, -- -1.0 - 1.0, 0 means no modification.

        touchpad     = {
            natural_scroll = false,
        },
    },
})

hl.gesture({
    fingers = 3,
    direction = "horizontal",
    action = "workspace"
})

-- Example per-device config
-- See https://wiki.hypr.land/configuring/core/devices/ for more
hl.device({
    name        = "epic-mouse-v1",
    sensitivity = -0.5,
})

---------------------
---- KEYBINDINGS ----
---------------------

local mainMod = "ALT"

-- Hyprland-only logout shortcut retained so Super+M still returns to SDDM.
hl.bind("SUPER + M",
    hl.dsp.exec_cmd("command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'"))

hl.bind("SUPER + L", hl.dsp.exec_cmd("pidof hyprlock >/dev/null || hyprlock"))

-- Laptop multimedia keys for volume and LCD brightness
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"),
    { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),
    { locked = true, repeating = true })
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),
    { locked = true, repeating = true })
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),
    { locked = true, repeating = true })
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"), { locked = true, repeating = true })

-- Requires playerctl
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })



-- Applications and launchers.
local home = os.getenv("HOME")
hl.bind(mainMod .. " + T", hl.dsp.exec_cmd("kitty"))
hl.bind(mainMod .. " + Return", hl.dsp.exec_cmd("kitty tmux new-session"))
hl.bind(mainMod .. " + SHIFT + Return", hl.dsp.exec_cmd("kitty --class floating-term tmux new-session"))
hl.bind(mainMod .. " + C", hl.dsp.exec_cmd("kitty --class floating-term bc"))
hl.bind(mainMod .. " + SHIFT + B", hl.dsp.exec_cmd(home .. "/.local/bin/btt"))
hl.bind(mainMod .. " + P", hl.dsp.exec_cmd(home .. "/.local/bin/passmenu-rofi"))
hl.bind(mainMod .. " + SHIFT + A", hl.dsp.exec_cmd("dunstctl history-pop"))
hl.bind(mainMod .. " + D", hl.dsp.exec_cmd("rofi -config " .. home .. "/.config/rofi/config.rasi -show drun"))
hl.bind(mainMod .. " + SHIFT + D", hl.dsp.exec_cmd("rofi -config " .. home .. "/.config/rofi/config.rasi -show run"))
hl.bind(mainMod .. " + period", hl.dsp.exec_cmd("rofi -modi emoji -show emoji"))
hl.bind(mainMod .. " + Escape",
    hl.dsp.exec_cmd(
        [[rofi -show power-menu -modi power-menu:rofi-power-menu -theme-str 'window { width: 12%; height: 15%; }']]))

-- Camera preview (floating/pinned by the window rule below) and recording toggle.
hl.bind(mainMod .. " + SHIFT + F4", hl.dsp.exec_cmd(home .. "/.local/bin/camera-stream"))
hl.bind(mainMod .. " + SHIFT + F5", hl.dsp.exec_cmd(home .. "/.local/bin/ffrecord-wayland"))

-- Window control.
hl.bind(mainMod .. " + Q", hl.dsp.window.close())
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen({ mode = "fullscreen" }))
hl.bind(mainMod .. " + S", hl.dsp.window.float({ action = "toggle" }))
-- i3's focus mode_toggle: alternate between tiled and floating windows.
-- Prefer the most recently focused window of the other type on this workspace.
hl.bind(mainMod .. " + space", function()
    local current = hl.get_active_window()
    if not current or not current.monitor then return end

    local workspace = hl.get_active_special_workspace(current.monitor)
        or hl.get_active_workspace(current.monitor)
    if not workspace then return end

    local target, best_rank
    for _, window in ipairs(hl.get_windows({ monitor = current.monitor })) do
        if window.floating ~= current.floating and window.visible and not window.hidden
            and window.workspace and (window.pinned or window.workspace.id == workspace.id) then
            local rank = window.focus_history_id
            if rank < 0 then rank = math.huge end -- Never focused: use only as a fallback.
            if not target or rank < best_rank then
                target, best_rank = window, rank
            end
        end
    end
    if target then hl.dispatch(hl.dsp.focus({ window = target })) end
end)
hl.bind(mainMod .. " + SHIFT + space", hl.dsp.group.toggle()) -- tabbed approximation
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })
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

for key, direction in pairs({
    H = "left", J = "down", K = "up", L = "right",
    left = "left", down = "down", up = "up", right = "right",
}) do
    hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ direction = direction }))
    hl.bind(mainMod .. " + SHIFT + " .. key,
        hl.dsp.window.move({ direction = direction }))
end

for i = 1, 10 do
    local key = i % 10 -- Alt+0 means workspace 10.
    hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ workspace = i }))
    hl.bind(mainMod .. " + SHIFT + " .. key,
        hl.dsp.window.move({ workspace = i }))
end

-- Hyprland special workspace approximates the i3 scratchpad.
hl.bind(mainMod .. " + SHIFT + minus",
    hl.dsp.window.move({ workspace = "special:scratchpad" }))
hl.bind(mainMod .. " + minus", hl.dsp.workspace.toggle_special("scratchpad"))

-- Resize mode. Escape, Return, or Alt+R returns to normal keybindings.
hl.bind(mainMod .. " + R", hl.dsp.submap("resize"))
hl.define_submap("resize", function()
    for key, delta in pairs({
        H = { -5, 0 }, J = { 0, 5 }, K = { 0, -5 }, L = { 5, 0 },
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

-- Audio, brightness and keyboard backlight.
hl.bind(mainMod .. " + F1", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"))
hl.bind("F2", hl.dsp.exec_cmd("wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 5%-"), { repeating = true })
hl.bind("F3", hl.dsp.exec_cmd("wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 5%+"), { repeating = true })
hl.bind(mainMod .. " + F4", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"))
hl.bind("F5", hl.dsp.exec_cmd("brightnessctl set 5%-"), { repeating = true })
hl.bind("F6", hl.dsp.exec_cmd("brightnessctl set +5%"), { repeating = true })
hl.bind(mainMod .. " + F9", hl.dsp.exec_cmd("brightnessctl --device='tpacpi::kbd_backlight' set 2"))
hl.bind(mainMod .. " + SHIFT + F9", hl.dsp.exec_cmd("brightnessctl --device='tpacpi::kbd_backlight' set 0"))

-- Flameshot may require portal setup on Wayland; try it before relying on it.
hl.bind("Print", hl.dsp.exec_cmd("flameshot gui"))
hl.bind(mainMod .. " + SHIFT + R", hl.dsp.exec_cmd("hyprctl reload"))
-- i3 split h/v, focus parent, sticky, and focus mode_toggle have no
-- direct equivalent in this dwindle layout; no fake binds.
-- Alt+Shift+R (i3 restart) is intentionally left unset; Super+M logs out.

--------------------------------
---- WINDOWS AND WORKSPACES ----
--------------------------------

-- See https://wiki.hypr.land/configuring/core/rules/

-- Ignore maximize requests from all apps
local suppressMaximizeRule = hl.window_rule({
    name           = "suppress-maximize-events",
    match          = { class = ".*" },

    suppress_event = "maximize",
})
suppressMaximizeRule:set_enabled(true)

-- Fix some dragging issues with XWayland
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

-- move gsimplecal to the correct location
hl.window_rule({
    name  = "calendar-below-waybar",
    match = { class = "^gsimplecal$" },
    float = true,
    move  = "(monitor_w-window_w)/2 30",
})

-- Layer rules also return a handle.
-- local overlayLayerRule = hl.layer_rule({
--     name  = "no-anim-overlay",
--     match = { namespace = "^my-overlay$" },
--     no_anim = true,
-- })
-- overlayLayerRule:set_enabled(false)

-- Hyprland-run windowrule
hl.window_rule({
    name  = "move-hyprland-run",
    match = { class = "hyprland-run" },

    move  = "20 monitor_h-120",
    float = true,
})

-- assign apps to a workspace
hl.window_rule({
    name = "chromium-ws4",
    match = { class = "^(chromium|Chromium)$" },
    workspace = "4",
})
hl.window_rule({
    name = "thunderbird-ws2",
    match = { class = "^org[.]mozilla[.]Thunderbird$" },
    workspace = "2",
})

-- floating terminal
hl.window_rule({
    name = "floating-term",
    match = { class = "^floating-term$" },
    float = true,
    size = "1100 700",
    move = "(monitor_w-window_w)/2 (monitor_h-window_h)/2",
})

-- Camera preview: floating on the selected monitor, visible on its workspaces.
-- Alt+left-drag moves it; pinned windows are not cloned across monitors.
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
    size = "1000 700",
    move = "(monitor_w-window_w)/2 (monitor_h-window_h)/2",
})
