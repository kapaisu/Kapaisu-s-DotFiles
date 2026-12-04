hl.config({
    general = {
        gaps_in  = 8,
        gaps_out = 16,

        border_size = 1,

        col = {
            active_border   = "rgba(a89984de)",
            inactive_border = "rgba(a8998480)",
        },

        resize_on_border = true,
        allow_tearing    = false,
        layout           = "dwindle",
    },

    decoration = {
        rounding = 16,
        screen_shader = os.getenv("HOME") .. "/.config/hypr/shaders/crt.frag",

        active_opacity   = 1.0,
        inactive_opacity = 1.0,
        dim_special      = 0.0,

        shadow = {
            enabled      = true,
            range        = 8,
            render_power = 2,
            color        = "rgba(1a1a1aa6)",
        },

        blur = {
            enabled           = true,
            size              = 2,
            passes            = 3,
            new_optimizations = true,
            xray              = false,
            contrast          = 0.7,
            brightness        = 0.5,
            noise             = 0.4,
            vibrancy          = 1.0,
            vibrancy_darkness = 0.0,
            special           = true,
        },
    },

    animations = { enabled = true },

    debug = { damage_tracking = 1 },

    dwindle = {
        preserve_split = true,
    },

    misc = {
        force_default_wallpaper  = 0,
        disable_hyprland_logo    = true,
        disable_splash_rendering = true,
        focus_on_activate        = true,
        animate_manual_resizes   = true,
        close_special_on_empty   = true,
        vrr                      = 0,
        size_limits_tiled        = true,
    },
})

hl.curve("wind",   { type = "bezier", points = { { 0.02, 0.9 }, { 0.1, 1.03 } } })
hl.curve("winIn",  { type = "bezier", points = { { 0.1,  1.1 }, { 0.1, 1.1  } } })
hl.curve("winOut", { type = "bezier", points = { { 0.2, -0.2 }, { 0.0, 1.0  } } })
hl.curve("liner",  { type = "bezier", points = { { 1.0,  1.0 }, { 1.0, 1.0  } } })

hl.animation({ leaf = "windows",     enabled = true, speed = 6,  bezier = "wind",   style = "slide" })
hl.animation({ leaf = "windowsIn",   enabled = true, speed = 12, bezier = "winIn",  style = "popin" })
hl.animation({ leaf = "windowsOut",  enabled = true, speed = 12, bezier = "winOut", style = "popin" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 5,  bezier = "wind",   style = "slide" })
hl.animation({ leaf = "border",      enabled = false })
hl.animation({ leaf = "borderangle", enabled = false })
hl.animation({ leaf = "fade",        enabled = true, speed = 10, bezier = "default" })
hl.animation({ leaf = "workspaces",  enabled = true, speed = 20, bezier = "wind" })
