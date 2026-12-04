dofile(os.getenv("HOME") .. "/.config/hypr/theme.lua")

hl.config({ cursor = { no_hardware_cursors = true } })

hl.layer_rule({ match = { namespace = "rofi"                  }, blur = true })
hl.layer_rule({ match = { namespace = "swaync-notification-window" }, animation = "slide top" })
hl.layer_rule({ match = { namespace = "swaync-control-center" }, animation = "slide top" })
hl.layer_rule({ match = { namespace = "wlogout"               }, blur = true, animation = "fade" })
hl.layer_rule({ match = { namespace = "waybar" }, blur = true, ignore_alpha = 0 })
hl.layer_rule({ name = "anyrun-blur", match = { namespace = "^anyrun$" }, blur = true, ignore_alpha = 0 })
hl.layer_rule({ name = "slurp-no-anim", match = { namespace = "^selection$" }, no_anim = true })
hl.layer_rule({ name = "ink-launcher", match = { namespace = "^ink-launcher$" }, blur = true, ignore_alpha = 0, no_anim = true })
hl.layer_rule({ name = "ink-dash", match = { namespace = "^ink-dash$" }, no_anim = true })
