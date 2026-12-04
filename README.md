<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/readme/header-dark.svg">
  <img alt="kapaisu" src="assets/readme/header-light.svg" width="100%">
</picture>

<br>

Hyprland on Arch, set in ink. Black paper, grey type, and one white mark wherever your attention should go.

<img alt="the ink desktop" src="assets/readme/desktop.png" width="100%">

<br>

## ink

The bar is written in [quickshell](https://quickshell.org), not waybar. It floats as a row of black islands with the wallpaper showing through the gaps, and every island has one job.

<table>
  <tr><td><b>workspaces</b></td><td>numbered slots with a tick for each open window. The white pill stretches like liquid when you switch: the front edge leaves first and the back edge catches up.</td></tr>
  <tr><td><b>clock</b></td><td>time with ticking seconds, the date and UTC. When music plays, a small visualiser and the track slide in front of it.</td></tr>
  <tr><td><b>metrics</b></td><td>live CPU bars and a network sparkline.</td></tr>
  <tr><td><b>tunnel</b></td><td>VPN relay and ping, firewall state and open ports. The border turns red while anything is exposed.</td></tr>
  <tr><td><b>status</b></td><td>Wi-Fi with the network name masked, Bluetooth and volume. Click it for the control panel.</td></tr>
  <tr><td><b>tray</b></td><td>running apps, then the unread count on its own.</td></tr>
</table>

Behind the windows sits a desktop sheet with CPU, network, the tunnel drawn as moving packets, exposure, disk, memory and a cava visualiser. `SUPER + SPACE` opens the app grid.

## themes

ink is the default. Five more swap in live, with no restart:

```sh
~/.config/waybar/scripts/theme-switch.sh ink
```

<table>
  <tr><td><code>ink</code></td><td>monochrome, IBM Plex Mono, the quickshell bar</td></tr>
  <tr><td><code>blackbox</code></td><td>pure black with boxed terminal panels and a wallpaper rendered from a hexdump of the running kernel</td></tr>
  <tr><td><code>redhat</code></td><td>near black with a single red accent, set in Red Hat type</td></tr>
  <tr><td><code>space</code></td><td>warm grey borders and soft gruvbox tones</td></tr>
  <tr><td><code>macchiato</code></td><td>Catppuccin Macchiato with waybar</td></tr>
  <tr><td><code>matrix</code></td><td>red on black</td></tr>
</table>

One command moves Hyprland, the bar, kitty, swaync, rofi, fastfetch and hyprlock together.

## install

Arch only. It expects yay to be there or installable.

```sh
git clone https://github.com/kapaisu/Kapaisu-s-DotFiles ~/my-hyprland-dotfiles
cd ~/my-hyprland-dotfiles
bash install.sh
```

The installer pulls the packages in `packages-core.txt`, asks about kitty, zsh and neovim, links every config into `~/.config`, copies the wallpapers and starts you on ink. Log out, then run `uwsm start hyprland`.

Configs are symlinks, so edits in the repo apply right away. `bash uninstall.sh` removes only the links that point back into this repo.

## keys

<table>
  <tr><td><code>SUPER + SPACE</code></td><td>launcher</td></tr>
  <tr><td><code>SUPER + Z</code></td><td>terminal</td></tr>
  <tr><td><code>SUPER + X</code></td><td>close window</td></tr>
  <tr><td><code>SUPER + L</code></td><td>lock</td></tr>
  <tr><td><code>SUPER + V</code></td><td>clipboard history</td></tr>
  <tr><td><code>SUPER + N</code></td><td>notifications</td></tr>
  <tr><td><code>SUPER + Q</code></td><td>screenshot, add <code>SHIFT</code> for a window or <code>ALT</code> for an area</td></tr>
  <tr><td><code>SUPER + SHIFT + W</code></td><td>wallpaper picker</td></tr>
  <tr><td><code>SUPER + I</code></td><td>every other bind</td></tr>
</table>

## shatter

`plugins/shatter` is a small Hyprland plugin. Closing a window cracks it from the cursor and throws the pieces off with spin and gravity. Dropping one window into another knocks the neighbour, and it springs back.

```sh
cd plugins/shatter && make
hyprctl plugin load "$PWD/shatter.so"
```

It loads at login. It is built against your Hyprland headers, so run `make` again after every Hyprland upgrade. Tune it with `close`, `impact`, `duration`, `force`, `gravity` and `impact_strength` under `plugin.shatter`.

## layout

```
.config/
  hypr/          compositor, lua config, themes, scripts
  quickshell/    the ink bar, desktop sheet, launcher, control panel
  waybar/        bar for the other themes, plus the theme switcher
  kitty/  nvim/  tmux/  yazi/  btop/  fastfetch/
  rofi/  anyrun/  swaync/  wlogout/  gtk-3.0/  gtk-4.0/
.local/bin/      rofi launcher, clipboard and wallpaper picker
plugins/shatter/ the window shatter plugin
assets/          wallpapers
```

## when something breaks

<table>
  <tr><td>bar is missing</td><td><code>qs -c ink log</code></td></tr>
  <tr><td>hyprland config errors</td><td><code>hyprctl configerrors</code></td></tr>
  <tr><td>shatter will not load</td><td>rebuild it with <code>make</code> after a Hyprland update</td></tr>
  <tr><td>icons show as boxes</td><td>install <code>ttf-ibm-plex</code> and a Nerd Font, then <code>fc-cache -f</code></td></tr>
  <tr><td>neovim has no LSP</td><td>open <code>:Mason</code> and let it finish the first install</td></tr>
</table>

<br>

<sub>Apache 2.0, see <a href="LICENSE">LICENSE</a>.</sub>
