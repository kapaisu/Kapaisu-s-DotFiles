hl.window_rule({
    name  = "suppress-maximize-events",
    match = { class = ".*" },
    suppress_event = "maximize",
})

hl.window_rule({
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

hl.window_rule({
    name  = "move-hyprland-run",
    match = { class = "hyprland-run" },
    move  = "20 monitor_h-120",
    float = true,
})

hl.window_rule({
    name        = "burpsuite-main",
    match       = { class = "^(burp-StartBurp)$" },
    no_max_size = true,
    min_size    = { 600, 400 },
})

hl.window_rule({
    name   = "burpsuite-dialogs-modal",
    match  = { class = "^(burp-StartBurp)$", modal = true },
    float  = true,
    center = true,
    size   = { 1100, 760 },
})

hl.window_rule({
    name   = "burpsuite-dialogs-title",
    match  = {
        class = "^(burp-StartBurp)$",
        title = "^(.*Settings.*|.*Preferences.*|.*Options.*|.*Dialog.*)$",
    },
    float  = true,
    center = true,
    size   = { 1100, 760 },
})

hl.window_rule({
    name   = "spotify-float",
    match  = { class = "^(Spotify)$" },
    float  = true,
    size   = { 1100, 720 },
    center = true,
})

hl.window_rule({
    name   = "nm-connection-editor-popup",
    match  = { class = "^(nm-connection-editor|Nm-connection-editor)$" },
    float  = true,
    center = true,
    size   = { 920, 640 },
})

hl.window_rule({
    name   = "floating-terminal-tools",
    match  = { class = "^(floating-tool)$" },
    float  = true,
    center = true,
    size   = { 900, 620 },
})

hl.window_rule({
    name   = "keybind-help",
    match  = { class = "^(keybind-help)$" },
    float  = true,
    center = true,
    size   = { 880, 840 },
    pin    = true,
})

hl.window_rule({
    name    = "minecraft-noblur-class",
    match   = { class = "^(Minecraft.*|com-mojang-.*|net-minecraft-.*|Prism.*|prismlauncher|MultiMC.*|multimc)$" },
    no_blur = true,
    no_shadow = true,
    rounding = 0,
})
hl.window_rule({
    name    = "minecraft-noblur-title",
    match   = { title = "^(Minecraft.*)$" },
    no_blur = true,
    no_shadow = true,
    rounding = 0,
})

hl.window_rule({
    name    = "fullscreen-noblur",
    match   = { fullscreen = true },
    no_blur = true,
})

hl.window_rule({
    name  = "space-float-class",
    match = { class = "^(org.kde.ark|com.github.rafostar.Clapper|app.drey.Warp|net.davidotek.pupgui2|yad|pavucontrol|org.pulseaudio.pavucontrol|blueman-manager|nm-applet|org.kde.polkit-kde-authentication-agent-1|file-roller|it.mijorus.smile|fsearch|eog|Mojosetup|com.rafaelmardojai.Blanket)$" },
    float = true,
})
hl.window_rule({
    name  = "space-float-title",
    match = { title = "^(Media viewer|Open File|Create Automatic Playlist|Nextcloud|wlroots - WL.*)$" },
    float = true,
})
