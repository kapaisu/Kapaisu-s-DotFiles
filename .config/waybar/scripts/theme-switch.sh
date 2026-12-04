#!/bin/bash
theme="${1:-macchiato}"

export WAYLAND_DISPLAY="${WAYLAND_DISPLAY:-wayland-1}"
export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"

case "$theme" in
    matrix)
        wall_dir="$HOME/.config/assets/backgrounds/blackhat"
        ;;
    redhat)
        wall_dir="$HOME/.config/assets/backgrounds/redhat"
        ;;
    blackbox)
        wall_dir="$HOME/.config/assets/backgrounds/blackbox"
        ;;
    ink)
        wall_dir="$HOME/.config/assets/backgrounds/ink"
        ;;
    *)
        wall_dir="$HOME/.config/assets/backgrounds/whitehat"
        ;;
esac

layout=default
[[ "$theme" == space || "$theme" == redhat || "$theme" == blackbox || "$theme" == ink ]] && layout=$theme
ln -sf "$HOME/.config/waybar/config-${layout}.jsonc"  "$HOME/.config/waybar/config.jsonc"
ln -sf "$HOME/.config/waybar/style-${layout}.css"     "$HOME/.config/waybar/style.css"
[[ -f "$HOME/.config/waybar/themes/${theme}.css" ]] && ln -sf "$HOME/.config/waybar/themes/${theme}.css" "$HOME/.config/waybar/theme.css"
ln -sf "$HOME/.config/fastfetch/config-${theme}.jsonc" "$HOME/.config/fastfetch/config.jsonc"
ln -sf "$HOME/.config/rofi/colors-${theme}.rasi"      "$HOME/.config/rofi/colors.rasi"
launcher=default
[[ -f "$HOME/.config/rofi/launcher-${theme}.rasi" ]] && launcher=$theme
ln -sf "launcher-${launcher}.rasi" "$HOME/.config/rofi/launcher.rasi"
for app in anyrun wlogout; do
    style=default
    [[ -f "$HOME/.config/$app/themes/${theme}.css" ]] && style=$theme
    ln -sf "themes/${style}.css" "$HOME/.config/$app/style.css"
done
ln -sf "$HOME/.config/kitty/themes/${theme}.conf"     "$HOME/.config/kitty/theme.conf"
ln -sf "$HOME/.config/swaync/themes/${theme}.css"     "$HOME/.config/swaync/theme.css"
rm -f "$HOME/.config/swaync/style.css"
cp "$HOME/.config/swaync/themes/${theme}.css"         "$HOME/.config/swaync/style.css"
ln -sf "$HOME/.config/hypr/themes/${theme}.lua"  "$HOME/.config/hypr/theme.lua"
ln -sf "$HOME/.config/hypr/themes/hyprlock-${theme}.conf" "$HOME/.config/hypr/hyprlock.conf"
printf '%s' "$wall_dir" > "$HOME/.config/rofi/.wall_dir"

current=$(readlink -f "$HOME/.config/rofi/.current_wallpaper" 2>/dev/null)
if [[ "$current" != "$(readlink -f "$wall_dir")"/* ]]; then
    wall=$(find "$wall_dir" -maxdepth 1 -type f \
        \( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" -o -iname "*.webp" \) \
        | shuf -n1)
    if [[ -n "$wall" ]]; then
        ln -sf "$wall" "$HOME/.config/rofi/.current_wallpaper"
        setsid awww img "$wall" \
            --transition-type fade --transition-fps 240 --transition-duration 0.5 \
            >/tmp/theme-switch.log 2>&1 &
    fi
fi

hyprctl reload >/tmp/hypr-theme-switch.log 2>&1 || true
setsid "$HOME/.config/hypr/scripts/ink-shell.sh" >/dev/null 2>&1 &
pkill -SIGUSR1 -x kitty 2>/dev/null || true
setsid "$HOME/.config/swaync/restart" >/tmp/swaync-theme-switch.log 2>&1 &
if pgrep -x anyrun >/dev/null; then
    pkill -x anyrun
    setsid anyrun daemon >/dev/null 2>&1 &
fi

killall -SIGUSR2 waybar
