local home    = os.getenv("HOME")
local mainMod = "SUPER"

local terminal    = "kitty"
local fileManager = "yazi"
local browser     = "firefox"
local notes       = "obsidian"
local editor      = "code"
local editorAlt   = "subl"
local colorPicker = "hyprpicker"
local launcher    = home .. "/.config/hypr/scripts/launcher.sh"
local menu        = home .. "/.local/bin/rofi-launcher -show drun -modi 'drun,window,clipboard:" .. home .. "/.local/bin/rofi-clipboard'"

hl.bind(mainMod .. " + Z",           hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + B",           hl.dsp.exec_cmd(browser))
hl.bind(mainMod .. " + SHIFT + B",   hl.dsp.exec_cmd("firefox -P pentest --no-remote"))
hl.bind(mainMod .. " + O",           hl.dsp.exec_cmd(notes))
hl.bind(mainMod .. " + E",           hl.dsp.exec_cmd(editor))
hl.bind(mainMod .. " + ALT + V",     hl.dsp.exec_cmd(editorAlt))
hl.bind(mainMod .. " + SPACE",       hl.dsp.exec_cmd(launcher))
hl.bind(mainMod .. " + D",           hl.dsp.exec_cmd("equicord"))
hl.bind(mainMod .. " + R",           hl.dsp.exec_cmd("flatpak run --socket=wayland --env=SDL_VIDEODRIVER=wayland org.vinegarhq.Sober"))
hl.bind(mainMod .. " + P",           hl.dsp.exec_cmd("sh -c '" .. colorPicker .. " | wl-copy'"))
hl.bind(mainMod .. " + SHIFT + P",   hl.dsp.exec_cmd(home .. "/.config/waybar/scripts/idle-toggle.sh"))
hl.bind(mainMod .. " + SHIFT + A",   hl.dsp.exec_cmd(home .. "/.local/bin/rofi-launcher -show emoji"))
hl.bind(mainMod .. " + V",           hl.dsp.exec_cmd(home .. "/.local/bin/rofi-launcher -show clipboard -modi 'clipboard:" .. home .. "/.local/bin/rofi-clipboard'"))

hl.bind(mainMod .. " + SHIFT + W",   hl.dsp.exec_cmd(home .. "/.local/bin/rofi-wallpaper"))

hl.bind(mainMod .. " + X",         hl.dsp.window.close())
hl.bind(mainMod .. " + SHIFT + X", hl.dsp.window.kill())

hl.bind(mainMod .. " + M", function()
    hl.dispatch(hl.dsp.window.resize({ x = 1100, y = 720, relative = false }))
    hl.dispatch(hl.dsp.window.center())
end)
hl.bind(mainMod .. " + SHIFT + M", function()
    hl.dispatch(hl.dsp.window.resize({ x = 1500, y = 820, relative = false }))
    hl.dispatch(hl.dsp.window.center())
end)

hl.bind(mainMod .. " + SHIFT + V",   hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + F",           hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }))
hl.bind(mainMod .. " + ALT + F",     hl.dsp.window.fullscreen({ mode = "maximized",  action = "toggle" }))

hl.bind(mainMod .. " + ALT + J", hl.dsp.layout("togglesplit"))

hl.bind(mainMod .. " + J", hl.dsp.exec_cmd("env OPPA_NATIVE_WAYLAND=1 JAVA_TOOL_OPTIONS=-Dorg.lwjgl.glfw.libname=/usr/lib/libglfw.so " .. home .. "/justiceclient/launcher/release/justiceclient-0.3.0.AppImage"))

hl.bind("ALT + Tab",         hl.dsp.window.cycle_next())
hl.bind("ALT + SHIFT + Tab", hl.dsp.window.cycle_next({ next = false }))

hl.bind(mainMod .. " + left",  hl.dsp.focus({ direction = "left"  }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + up",    hl.dsp.focus({ direction = "up"    }))
hl.bind(mainMod .. " + down",  hl.dsp.focus({ direction = "down"  }))

hl.bind(mainMod .. " + SHIFT + left",  hl.dsp.window.move({ direction = "left"  }))
hl.bind(mainMod .. " + SHIFT + right", hl.dsp.window.move({ direction = "right" }))
hl.bind(mainMod .. " + SHIFT + up",    hl.dsp.window.move({ direction = "up"    }))
hl.bind(mainMod .. " + SHIFT + down",  hl.dsp.window.move({ direction = "down"  }))
hl.bind(mainMod .. " + SHIFT + H",     hl.dsp.window.move({ direction = "left"  }))
hl.bind(mainMod .. " + SHIFT + L",     hl.dsp.window.move({ direction = "right" }))
hl.bind(mainMod .. " + SHIFT + K",     hl.dsp.window.move({ direction = "up"    }))
hl.bind(mainMod .. " + SHIFT + J",     hl.dsp.window.move({ direction = "down"  }))

hl.bind(mainMod .. " + CTRL + right", hl.dsp.window.resize({ x =  30, y =   0, relative = true }), { repeating = true })
hl.bind(mainMod .. " + CTRL + left",  hl.dsp.window.resize({ x = -30, y =   0, relative = true }), { repeating = true })
hl.bind(mainMod .. " + CTRL + up",    hl.dsp.window.resize({ x =   0, y = -30, relative = true }), { repeating = true })
hl.bind(mainMod .. " + CTRL + down",  hl.dsp.window.resize({ x =   0, y =  30, relative = true }), { repeating = true })
hl.bind(mainMod .. " + CTRL + L",     hl.dsp.window.resize({ x =  30, y =   0, relative = true }), { repeating = true })
hl.bind(mainMod .. " + CTRL + H",     hl.dsp.window.resize({ x = -30, y =   0, relative = true }), { repeating = true })
hl.bind(mainMod .. " + CTRL + K",     hl.dsp.window.resize({ x =   0, y = -30, relative = true }), { repeating = true })
hl.bind(mainMod .. " + CTRL + J",     hl.dsp.window.resize({ x =   0, y =  30, relative = true }), { repeating = true })

hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

for i = 1, 10 do
    local key = i % 10
    hl.bind(mainMod .. " + " .. key,             hl.dsp.focus({ workspace = i }))
    hl.bind(mainMod .. " + SHIFT + " .. key,     hl.dsp.window.move({ workspace = i }))
    hl.bind(mainMod .. " + CTRL + " .. key,      hl.dsp.window.move({ workspace = i, follow = false }))
end

hl.bind(mainMod .. " + S",         hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))

hl.bind(mainMod .. " + Tab",         hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + SHIFT + Tab", hl.dsp.focus({ workspace = "previous" }))

hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))

hl.bind(mainMod .. " + L",      hl.dsp.exec_cmd("hyprlock"))
hl.bind(mainMod .. " + ALT + L", hl.dsp.exec_cmd(home .. "/.config/hypr/scripts/shader.sh"))
hl.bind(mainMod .. " + ESCAPE", hl.dsp.exec_cmd(
    "wlogout -p layer-shell" ..
    " -C " .. home .. "/.config/wlogout/style.css" ..
    " -l " .. home .. "/.config/wlogout/layout" ..
    " -b 5"
))

hl.bind("CTRL + ESCAPE", hl.dsp.exec_cmd("sh -c 'killall waybar || waybar'"))

hl.bind(mainMod .. " + Q",         hl.dsp.exec_cmd(home .. "/.config/hypr/scripts/screenshot.sh full"))
hl.bind(mainMod .. " + SHIFT + Q", hl.dsp.exec_cmd(home .. "/.config/hypr/scripts/screenshot.sh window"))
hl.bind(mainMod .. " + ALT + Q",   hl.dsp.exec_cmd(home .. "/.config/hypr/scripts/screenshot.sh area"))

hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd(home .. "/.config/hypr/scripts/osd-volume up"),   { locked = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd(home .. "/.config/hypr/scripts/osd-volume down"), { locked = true })
hl.bind("XF86AudioMicMute",     hl.dsp.exec_cmd(home .. "/.config/hypr/scripts/osd-volume mic"),  { locked = true })
hl.bind("XF86AudioMute",        hl.dsp.exec_cmd(home .. "/.config/hypr/scripts/osd-volume mute"), { locked = true })

hl.bind("XF86AudioPlay",  hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioNext",  hl.dsp.exec_cmd("playerctl next"),       { locked = true })
hl.bind("XF86AudioPrev",  hl.dsp.exec_cmd("playerctl previous"),   { locked = true })

hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd(home .. "/.config/hypr/scripts/osd-brightness up"),   { locked = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd(home .. "/.config/hypr/scripts/osd-brightness down"), { locked = true })

hl.bind(mainMod .. " + N", hl.dsp.exec_cmd("swaync-client -t"))

hl.bind(mainMod .. " + I", hl.dsp.exec_cmd(
    "kitty --class keybind-help --override font_size=10 -e " ..
    home .. "/.config/hypr/scripts/keybind-help.sh"
))

hl.bind(mainMod .. " + SHIFT + I", hl.dsp.exec_cmd(home .. "/.config/waybar/scripts/theme-switch.sh matrix"))
hl.bind(mainMod .. " + CTRL + I",  hl.dsp.exec_cmd(home .. "/.config/waybar/scripts/theme-switch.sh space"))
