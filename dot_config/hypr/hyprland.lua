-- https://wiki.hypr.land/Configuring/Start/

-- MONITORS
-- https://wiki.hypr.land/Configuring/Basics/Monitors/
hl.monitor({
    output   = "HDMI-A-1",
    mode     = "1920x1080@100",
    position = "0x0",
    scale    = "1",
    transform = 1,
})

hl.monitor({
    output   = "DP-2",
    mode     = "2560x1440@180",
    position = "1080x240",
    scale    = "1",
})

-- PROGRAM VARS
local terminal    = "kitty --single-instance"
local fileManager = "strata"

-- cuts rot's memory: one render thread, and jemalloc hands freed memory back
local rot = "env QSG_RENDER_LOOP=basic MALLOC_CONF=background_thread:true,dirty_decay_ms:1000,muzzy_decay_ms:0"
-- stops qs loading mesa next to nvidia; skipped once the nvidia driver is gone
local nvidiaEgl = io.open("/usr/share/glvnd/egl_vendor.d/10_nvidia.json")
if nvidiaEgl then
    nvidiaEgl:close()
    rot = rot .. " __EGL_VENDOR_LIBRARY_FILENAMES=/usr/share/glvnd/egl_vendor.d/10_nvidia.json"
end
rot = rot .. " qs -c rot"

-- AUTOSTART
-- https://wiki.hypr.land/Configuring/Basics/Autostart/
hl.on("hyprland.start", function ()
hl.exec_cmd(rot)
hl.exec_cmd("wl-clip-persist --clipboard regular")
hl.exec_cmd("wl-paste --type text --watch cliphist store")
hl.exec_cmd("wl-paste --type image --watch cliphist store")
hl.exec_cmd("equrv --daemon")
end)

-- ENV VARS
-- https://wiki.hypr.land/Configuring/Advanced-and-Cool/Environment-variables/
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")

hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_TYPE", "wayland")
hl.env("XDG_SESSION_DESKTOP", "Hyprland")

hl.env("QT_QPA_PLATFORMTHEME", "gtk3")
hl.env("QT_QPA_PLATFORM", "wayland;xcb")

-- GTK4 4.24: leave blur to Hyprland instead of requesting an empty blur region.
-- https://github.com/hyprwm/Hyprland/discussions/16507
hl.env("GDK_WAYLAND_DISABLE", "ext_background_effect_manager_v1")
-- Nautilus uses D-Bus activation for viewers, which does not inherit its environment.
hl.on("hyprland.start", function ()
    hl.exec_cmd("dbus-update-activation-environment --systemd GDK_WAYLAND_DISABLE=ext_background_effect_manager_v1")
end)

-- PERMISSIONS
-- https://wiki.hypr.land/Configuring/Advanced-and-Cool/Permissions/
-- requires a Hyprland restart

-- LOOK AND FEEL 
-- https://wiki.hypr.land/Configuring/Basics/Variables/
hl.config({
    general = {
        gaps_in  = 0,
        gaps_out = 0,

        border_size = 0,

        col = {
            active_border   = "0xff46443e",
            inactive_border = "0xff2b2a27",
        },
        resize_on_border = false,
        allow_tearing = false,
        layout = "scrolling",
    },

    decoration = {
        rounding       = 0, -- 10
        rounding_power = 2,

        active_opacity   = 0.9,
        inactive_opacity = 0.9, -- 0.9

        shadow = {
            enabled      = true,
          range        = 4,
          render_power = 2,
          color        = 0xee1a1a1a,
        },

        blur = {
            enabled   = true,
          size      = 8,
          passes    = 3,
          vibrancy  = 0.1696,
          popups    = true,
        },
    },

    animations = {
        enabled = true,
    }
})

hl.layer_rule({
    name = "rot",
    match = {
        namespace = "^rot-(bar|drop|osd|launcher|notifs|capture|polkit)$",
    },
    no_anim = true,
    ignore_alpha = 0.5,
    blur = true,
    blur_popups = true,
})

-- blur only the wallpaper, like tiled windows do, so the bar matches them
hl.layer_rule({
    name = "rot-xray",
    match = { namespace = "^rot-(bar|drop)$" },
    xray = true,
})

-- higher order draws first, keeping the popouts' shadows under the bar
hl.layer_rule({
    name = "rot-drop",
    match = { namespace = "^rot-drop$" },
    order = 1,
})

-- slurp's selection box would still be fading out when grim takes the screenshot
hl.layer_rule({
    name = "slurp",
    match = { namespace = "^selection$" },
    no_anim = true,
})

-- error: wide color gamut is enabled but the display is not in 10bit mode
-- without this, full screen would turn the monitor off then on again
hl.config({
    render = {
        cm_auto_hdr = 0,
    },
})


-- curves and animations https://wiki.hypr.land/Configuring/Advanced-and-Cool/Animations/
hl.curve("easeOutQuint",   { type = "bezier", points = { {0.23, 1},    {0.32, 1}    } })
hl.curve("easeInOutCubic", { type = "bezier", points = { {0.65, 0.05}, {0.36, 1}    } })
hl.curve("linear",         { type = "bezier", points = { {0, 0},       {1, 1}       } })
hl.curve("almostLinear",   { type = "bezier", points = { {0.5, 0.5},   {0.75, 1}    } })
hl.curve("quick",          { type = "bezier", points = { {0.15, 0},    {0.1, 1}     } })

-- springs
hl.curve("easy",           { type = "spring", mass = 0.6, stiffness = 878.5, dampening = 59.29 })

-- animation block
hl.animation({ leaf = "global",        enabled = true,  speed = 10,   bezier = "default" })
hl.animation({ leaf = "border",        enabled = true,  speed = 5.39, bezier = "easeOutQuint" })
hl.animation({ leaf = "windows",       enabled = true,  speed = 4.79, spring = "easy" })
hl.animation({ leaf = "windowsIn",     enabled = true,  speed = 4.1,  spring = "easy",         style = "popin 87%" })
hl.animation({ leaf = "windowsOut",    enabled = true,  speed = 1.49, bezier = "linear",       style = "popin 87%" })
hl.animation({ leaf = "fadeIn",        enabled = true,  speed = 1.73, bezier = "almostLinear" })
hl.animation({ leaf = "fadeOut",       enabled = true,  speed = 1.46, bezier = "almostLinear" })
hl.animation({ leaf = "fade",          enabled = true,  speed = 3.03, bezier = "quick" })
hl.animation({ leaf = "layers",        enabled = true,  speed = 3.81, bezier = "easeOutQuint" })
hl.animation({ leaf = "layersIn",      enabled = true,  speed = 4,    bezier = "easeOutQuint", style = "fade" })
hl.animation({ leaf = "layersOut",     enabled = true,  speed = 1.5,  bezier = "linear",       style = "fade" })
hl.animation({ leaf = "fadeLayersIn",  enabled = true,  speed = 1.79, bezier = "almostLinear" })
hl.animation({ leaf = "fadeLayersOut", enabled = true,  speed = 1.39, bezier = "almostLinear" })
hl.animation({ leaf = "workspaces",    enabled = true,  speed = 1.94, bezier = "almostLinear" }) -- Removed style = "fade" to restore sliding
hl.animation({ leaf = "workspacesIn",  enabled = true,  speed = 1.21, bezier = "almostLinear" }) -- Removed style = "fade"
hl.animation({ leaf = "workspacesOut", enabled = true,  speed = 1.94, bezier = "almostLinear" }) -- Removed style = "fade"
hl.animation({ leaf = "zoomFactor",    enabled = true,  speed = 7,    bezier = "quick" })

-- https://wiki.hypr.land/Configuring/Layouts/Dwindle-Layout/
-- unused as scrolling is enabled
hl.config({
    dwindle = {
        preserve_split = true, -- You probably want this
    },
})

-- https://wiki.hypr.land/Configuring/Layouts/Scrolling-Layout/
hl.config({
    scrolling = {
        fullscreen_on_one_column = true,
	explicit_column_widths = "0.5, 1.0"
    },
})

----------------
----  MISC  ----
----------------

hl.config({
    misc = {
        -- lets a restarted shell take over the lock if it crashed while locked
        allow_session_lock_restore = true,
        force_default_wallpaper = -1,    -- Set to 0 or 1 to disable the anime mascot wallpapers
            disable_hyprland_logo   = false, -- If true disables the random hyprland logo / anime girl background. :(
    },
})


---------------
---- INPUT ----
---------------

hl.config({
    input = {
        kb_layout  = "us",
        kb_variant = "",
        kb_model   = "",
        kb_options = "",
        kb_rules   = "",

        follow_mouse = 1,

        sensitivity = 0, -- -1.0 - 1.0, 0 means no modification.

        touchpad = {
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
-- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Devices/ for more
hl.device({
    name        = "huion-huion-tablet_h640p",
    output = "DP-2",
    transform = 2
})

-- KEYBINDINGS
local mainMod = "SUPER" 

-- core shortcuts 
hl.bind(mainMod .. " + RETURN", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + Q", hl.dsp.window.close())
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(fileManager))
hl.bind("SUPER + Space", hl.dsp.exec_cmd("qs -c rot ipc call launcher toggle"))
hl.bind("SUPER + SHIFT + S", hl.dsp.exec_cmd("qs -c rot ipc call capture toggle"))

-- maximize + fullscreen
hl.bind(mainMod .. " + SHIFT  + F", hl.dsp.window.fullscreen({ action = "toggle" }))
hl.bind(mainMod .. " + F", hl.dsp.layout("colresize +conf"))
hl.bind(mainMod .. " + minus", hl.dsp.layout("colresize -0.1"), { repeating = true })
hl.bind(mainMod .. " + equal", hl.dsp.layout("colresize +0.1"), { repeating = true })

-- move focus
hl.bind(mainMod .. " + left",  hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + up",    hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + down",  hl.dsp.focus({ direction = "down" }))

-- swap/move windows
hl.bind(mainMod .. " + SHIFT + left",  hl.dsp.window.move({ direction = "l" }))
hl.bind(mainMod .. " + SHIFT + right", hl.dsp.window.move({ direction = "r" }))
hl.bind(mainMod .. " + SHIFT + up",    hl.dsp.window.move({ direction = "u" }))
hl.bind(mainMod .. " + SHIFT + down",  hl.dsp.window.move({ direction = "d" }))

-- layout/window toggles
hl.bind(mainMod .. " + V", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + P", hl.dsp.window.pseudo())
hl.bind(mainMod .. " + J", hl.dsp.layout("togglesplit"))    -- dwindle only
hl.bind(mainMod .. " + M", hl.dsp.exec_cmd("command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'"))

-- workspaces
for i = 1, 10 do
    local key = i % 10 -- 10 maps to key 0
    hl.bind(mainMod .. " + " .. key,              hl.dsp.focus({ workspace = i}))
    hl.bind(mainMod .. " + SHIFT + " .. key,     hl.dsp.window.move({ workspace = i }))
    end

    -- special workspace (scratchpad)
    hl.bind(mainMod .. " + S",         hl.dsp.workspace.toggle_special("magic"))

    -- scroll through existing workspacey 
    hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
    hl.bind(mainMod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))

    -- move/resize windows
    hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
    hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

    -- multimedia keys for volume and brightness
    hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
    hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),      { locked = true, repeating = true })
    hl.bind("XF86AudioMute",        hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),     { locked = true, repeating = true })
    hl.bind("XF86AudioMicMute",     hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),   { locked = true, repeating = true })
    hl.bind("XF86MonBrightnessUp",  hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"),                  { locked = true, repeating = true })
    hl.bind("XF86MonBrightnessDown",hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"),                  { locked = true, repeating = true })

    -- requires playerctl
    hl.bind("XF86AudioNext",  hl.dsp.exec_cmd("playerctl next"),       { locked = true })
    hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
    hl.bind("XF86AudioPlay",  hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
    hl.bind("XF86AudioPrev",  hl.dsp.exec_cmd("playerctl previous"),   { locked = true })


    --------------------------------
    ---- WINDOWS AND WORKSPACES ----
    --------------------------------

    -- See https://wiki.hypr.land/Configuring/Basics/Window-Rules/
    -- and https://wiki.hypr.land/Configuring/Basics/Workspace-Rules/

    -- Example window rules that are useful

    -- Open Sushi at 75% of the monitor size; keep previews floating and opaque.
    hl.window_rule({
        name = "sushi-opaque",
        match = { class = "^org\\.gnome\\.NautilusPreviewer$" },
        float = true,
        center = true,
        size = { "(monitor_w*0.75)", "(monitor_h*0.75)" },
        opacity = "1.0 override 1.0 override 1.0 override",
    })

    -- kitty.conf sets background_opacity, which keeps the text opaque.
    hl.window_rule({
        name = "kitty-opaque",
        match = { class = "^kitty$" },
        opacity = "1.0 override 1.0 override 1.0 override",
    })

    -- Screenshot editor pops up over the workspace instead of tiling.
    hl.window_rule({
        name = "satty-popup",
        match = { class = "^com\\.gabm\\.satty$" },
        float = true,
        center = true,
        size = { "(monitor_w*0.75)", "(monitor_h*0.75)" },
        opacity = "1.0 override 1.0 override 1.0 override",
    })

    local suppressMaximizeRule = hl.window_rule({
        -- Ignore maximize requests from all apps. You'll probably like this.
        name  = "suppress-maximize-events",
        match = { class = ".*" },

        suppress_event = "maximize",
    })
    -- suppressMaximizeRule:set_enabled(false)

    hl.window_rule({
        -- Fix some dragging issues with XWayland
        name  = "fix-xwayland-drags",
        match = {
            class      = "^$",
            title      = "^$",
            xwayland   = true,
            float      = true,
            fullscreen = false,
            pin        = false,
        },

        no_focus = true,
    })

    -- Hyprland-run windowrule
    hl.window_rule({
        name  = "move-hyprland-run",
        match = { class = "hyprland-run" },

        move  = "20 monitor_h-120",
        float = true,
    })
