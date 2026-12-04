hl.monitor({ output = "HDMI-A-1", mode = "1920x1080@240", position = "0x0",    scale = 1 })
hl.monitor({ output = "DP-2",     mode = "1920x1080@240", position = "1920x0", scale = 1 })
hl.monitor({ output = "",         mode = "preferred",     position = "auto",   scale = "auto" })


local home        = os.getenv("HOME")
local terminal    = "kitty"
local fileManager = "yazi"
local menu        = home .. "/.local/bin/rofi-launcher -show drun -modi 'drun,window,clipboard:" .. home .. "/.local/bin/rofi-clipboard'"
local browser     = "firefox"
local notes       = "obsidian"
local editor      = "code"
local colorPicker = "hyprpicker"


hl.env("XCURSOR_SIZE",      "24")
hl.env("HYPRCURSOR_SIZE",   "24")
hl.env("XCURSOR_THEME",     "Oxygen_White")

hl.env("MOZ_ENABLE_WAYLAND", "1")

hl.env("LIBVA_DRIVER_NAME",            "radeonsi")
hl.env("XDG_SESSION_TYPE",             "wayland")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")

hl.env("QT_QPA_PLATFORM",                    "wayland")
hl.env("QT_QPA_PLATFORMTHEME",               "kde")
hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION","1")
hl.env("QT_AUTO_SCREEN_SCALE_FACTOR",        "1")

hl.env("GDK_BACKEND",    "wayland,x11,*")
hl.env("SDL_VIDEODRIVER", "wayland")
hl.env("CLUTTER_BACKEND", "wayland")

hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_DESKTOP",  "Hyprland")


require("conf.autostart")
require("conf.appearance")
require("conf.input")
require("conf.keybinds")
require("conf.windowrules")

hl.window_rule({
    match = {
        class = "^(linusware.*)$",
    },
    no_blur = true,
})

hl.window_rule({
    match = {
        title = "^(linusware_overlay)$",
    },
    no_blur = true,
})
