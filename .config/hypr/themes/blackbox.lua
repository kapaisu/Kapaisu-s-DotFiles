hl.config({
    general = {
        gaps_in  = 4,
        gaps_out = 8,
        border_size = 1,
        col = {
            active_border   = "rgba(ff2e3eff)",
            inactive_border = "rgba(2a2a2aff)",
        },
        resize_on_border = true,
        allow_tearing    = false,
        layout           = "dwindle",
    },

    decoration = {
        rounding = 0,
        active_opacity   = 1.0,
        inactive_opacity = 1.0,
        dim_special      = 0.6,
        shadow = { enabled = false },
        blur = {
            enabled = true,
            size = 4,
            passes = 2,
            new_optimizations = true,
            xray = true,
            brightness = 0.6,
            noise = 0.0,
            vibrancy = 0.0,
        },
    },

    animations = { enabled = true },
    dwindle = { preserve_split = true },

    misc = {
        force_default_wallpaper  = 0,
        disable_hyprland_logo    = true,
        disable_splash_rendering = true,
        focus_on_activate        = true,
        animate_manual_resizes   = false,
        close_special_on_empty   = true,
        vrr                      = 0,
        size_limits_tiled        = true,
        background_color         = "rgb(000000)",
    },
})

hl.curve("pop",    { type = "bezier", points = { { 0.12, 0.95 }, { 0.18, 1.04 } } })
hl.curve("spring", { type = "bezier", points = { { 0.3, 1.16 }, { 0.6, 1.0 } } })
hl.curve("expo",   { type = "bezier", points = { { 0.16, 1.0 }, { 0.3, 1.0 } } })
hl.curve("drop",   { type = "bezier", points = { { 0.4, 0.0 }, { 0.2, 1.0 } } })

hl.animation({ leaf = "windowsIn",        enabled = true,  speed = 4.5, bezier = "pop",    style = "popin 72%" })
hl.animation({ leaf = "windowsOut",       enabled = true,  speed = 2.2, bezier = "drop",   style = "popin 88%" })
hl.animation({ leaf = "windowsMove",      enabled = true,  speed = 4.2, bezier = "spring", style = "slide" })
hl.animation({ leaf = "fadeIn",           enabled = true,  speed = 2.8, bezier = "expo" })
hl.animation({ leaf = "fadeOut",          enabled = true,  speed = 1.8, bezier = "drop" })
hl.animation({ leaf = "fadeSwitch",       enabled = true,  speed = 3,   bezier = "expo" })
hl.animation({ leaf = "fadeDim",          enabled = true,  speed = 3,   bezier = "expo" })
hl.animation({ leaf = "border",           enabled = true,  speed = 3.5, bezier = "expo" })
hl.animation({ leaf = "borderangle",      enabled = false })
hl.animation({ leaf = "layersIn",         enabled = true,  speed = 3,   bezier = "pop",    style = "popin 90%" })
hl.animation({ leaf = "layersOut",        enabled = true,  speed = 1.8, bezier = "drop",   style = "fade" })
hl.animation({ leaf = "fadeLayersIn",     enabled = true,  speed = 2.5, bezier = "expo" })
hl.animation({ leaf = "fadeLayersOut",    enabled = true,  speed = 1.8, bezier = "drop" })
hl.animation({ leaf = "workspaces",       enabled = true,  speed = 4,   bezier = "expo",   style = "slidefade 18%" })
hl.animation({ leaf = "specialWorkspace", enabled = true,  speed = 4,   bezier = "expo",   style = "slidefadevert 22%" })
