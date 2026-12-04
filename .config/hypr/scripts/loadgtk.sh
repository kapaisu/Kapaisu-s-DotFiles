#!/bin/sh
config="${XDG_CONFIG_HOME:-$HOME/.config}/gtk-3.0/settings.ini"
[ -f "$config" ] || exit 1

get() { grep "^$1=" "$config" | sed 's/^[^=]*=//'; }

schema="org.gnome.desktop.interface"
gsettings set "$schema" color-scheme prefer-dark
gsettings set "$schema" gtk-theme "$(get gtk-theme-name)"
gsettings set "$schema" icon-theme "$(get gtk-icon-theme-name)"
gsettings set "$schema" cursor-theme "$(get gtk-cursor-theme-name)"
gsettings set "$schema" cursor-size "$(get gtk-cursor-theme-size)"
gsettings set "$schema" font-name "$(get gtk-font-name)"
