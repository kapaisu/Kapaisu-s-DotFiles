<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/readme/header-dark.svg">
  <img alt="kapaisu" src="assets/readme/header-light.svg" width="100%">
</picture>

<br>
<br>

Hyprland on Arch, set in ink. Black paper, grey type, and one white mark wherever your attention should go.

<br>

<img alt="the desktop sheet with a large clock and an ssh host key randomart" src="assets/readme/sheet.png" width="100%">

<br>
<br>

## the bar

Written in [quickshell](https://quickshell.org). It floats as a row of black islands, and every island has one job.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/readme/bar-dark.svg">
  <img alt="the bar with each island labelled" src="assets/readme/bar-light.svg" width="100%">
</picture>

<dl>
  <dt>workspaces</dt>
  <dd>A tick for each open window. The white pill stretches like liquid when you switch: the front edge leaves first and the back edge catches up.</dd>
  <dt>clock</dt>
  <dd>Ticking seconds, the date and UTC. When music plays, a small visualiser and the track slide in front of it.</dd>
  <dt>metrics</dt>
  <dd>Live CPU bars and a network sparkline.</dd>
  <dt>tunnel</dt>
  <dd>VPN relay, ping, firewall state and open ports. The border turns red while anything is exposed.</dd>
  <dt>status</dt>
  <dd>Wi-Fi with the network name masked, Bluetooth and volume. Click it for the control panel.</dd>
</dl>

<br>

## the sheet

The desktop itself is a live sheet. Every screen gets the big clock and the randomart of the machine's SSH host key. The main screen also gets CPU history, network, the VPN tunnel drawn as moving packets, open ports, disk, memory and a cava visualiser.

<img alt="cpu history, one column per second" src="assets/readme/cpu.png" width="100%">

<br>

## the launcher

<kbd>SUPER</kbd> <kbd>SPACE</kbd> opens every app as a curved row of cards. Type to search, use the arrows to turn it, press enter to launch.

<img alt="the launcher carousel" src="assets/readme/launcher.png" width="100%">

<br>

## themes

ink is the default. Five more swap in live, and one command moves Hyprland, the bar, kitty, swaync, rofi, fastfetch and hyprlock together.

<img alt="six theme specimens" src="assets/readme/themes.svg" width="100%">

```sh
~/.config/waybar/scripts/theme-switch.sh redhat
```

<br>

## install

Arch only. It expects yay to be there or installable.

```sh
git clone https://github.com/kapaisu/Kapaisu-s-DotFiles ~/my-hyprland-dotfiles
cd ~/my-hyprland-dotfiles
bash install.sh
```

The installer pulls `packages-core.txt`, asks about kitty, zsh and neovim, links every config into `~/.config`, copies the wallpapers and starts you on ink. Log out, then run `uwsm start hyprland`.

Configs are symlinks, so edits in the repo apply right away. `bash uninstall.sh` removes only the links that point back here.

<br>

## keys

<kbd>SUPER</kbd> <kbd>SPACE</kbd> launcher<br>
<kbd>SUPER</kbd> <kbd>Z</kbd> terminal<br>
<kbd>SUPER</kbd> <kbd>X</kbd> close<br>
<kbd>SUPER</kbd> <kbd>L</kbd> lock<br>
<kbd>SUPER</kbd> <kbd>V</kbd> clipboard history<br>
<kbd>SUPER</kbd> <kbd>N</kbd> notifications<br>
<kbd>SUPER</kbd> <kbd>Q</kbd> screenshot, with <kbd>SHIFT</kbd> for a window or <kbd>ALT</kbd> for an area<br>
<kbd>SUPER</kbd> <kbd>SHIFT</kbd> <kbd>W</kbd> wallpaper picker<br>
<kbd>SUPER</kbd> <kbd>I</kbd> everything else

<br>

## shatter

`plugins/shatter` is a small Hyprland plugin. Closing a window cracks it from the cursor and throws the pieces off with spin and gravity. Drop one window into another and the neighbour gets knocked, then springs back.

```sh
cd plugins/shatter && make
hyprctl plugin load "$PWD/shatter.so"
```

It loads at login and is built against your Hyprland headers, so run `make` again after every upgrade. Tune `close`, `impact`, `duration`, `force`, `gravity` and `impact_strength` under `plugin.shatter`.

<br>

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

<br>

## when something breaks

<dl>
  <dt>the bar is missing</dt>
  <dd><code>qs -c ink log</code></dd>
  <dt>hyprland shows config errors</dt>
  <dd><code>hyprctl configerrors</code></dd>
  <dt>shatter will not load</dt>
  <dd>Rebuild it with <code>make</code> after a Hyprland update.</dd>
  <dt>icons show as boxes</dt>
  <dd>Install <code>ttf-ibm-plex</code> and a Nerd Font, then <code>fc-cache -f</code>.</dd>
  <dt>neovim has no LSP</dt>
  <dd>Open <code>:Mason</code> and let the first install finish.</dd>
</dl>

<br>

<img alt="" src="assets/readme/cava.png" width="320">

<sub>kapaisu. Apache 2.0, see <a href="LICENSE">LICENSE</a>.</sub>
