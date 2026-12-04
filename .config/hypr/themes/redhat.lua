hl.config({
    general = {
        gaps_in  = 4,
        gaps_out = 8,

        border_size = 1,

        col = {
            active_border   = "rgba(e8e3d8b0)",
            inactive_border = "rgba(2c2a26ff)",
        },

        resize_on_border = true,
        allow_tearing    = false,
        layout           = "dwindle",
    },

    decoration = {
        rounding = 0,

        active_opacity   = 1.0,
        inactive_opacity = 1.0,
        dim_special      = 0.5,

        shadow = { enabled = false },

        blur = {
            enabled           = true,
            size              = 4,
            passes            = 2,
            new_optimizations = true,
            xray              = true,
            noise             = 0.0,
            vibrancy          = 0.0,
            brightness        = 0.7,
        },
    },

    animations = { enabled = true },

    dwindle = {
        preserve_split = true,
    },

    misc = {
        force_default_wallpaper  = 0,
        disable_hyprland_logo    = true,
        disable_splash_rendering = true,
        focus_on_activate        = true,
        animate_manual_resizes   = false,
        close_special_on_empty   = true,
        vrr                      = 0,
        size_limits_tiled        = true,
        background_color         = "rgb(131211)",
    },
})

hl.curve("settle", { type = "bezier", points = { { 0.22, 1.0 }, { 0.36, 1.0 } } })

hl.animation({ leaf = "windows",          enabled = true,  speed = 2.5, bezier = "settle", style = "popin 98%" })
hl.animation({ leaf = "windowsOut",       enabled = true,  speed = 1.5, bezier = "settle", style = "popin 98%" })
hl.animation({ leaf = "windowsMove",      enabled = true,  speed = 2.5, bezier = "settle" })
hl.animation({ leaf = "border",           enabled = false })
hl.animation({ leaf = "borderangle",      enabled = false })
hl.animation({ leaf = "fade",             enabled = true,  speed = 2.5, bezier = "settle" })
hl.animation({ leaf = "layers",           enabled = true,  speed = 2,   bezier = "settle", style = "fade" })
hl.animation({ leaf = "workspaces",       enabled = true,  speed = 3,   bezier = "settle", style = "slidevert" })
hl.animation({ leaf = "specialWorkspace", enabled = true,  speed = 3,   bezier = "settle", style = "slidevert" })
