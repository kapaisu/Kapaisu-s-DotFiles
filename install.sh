#!/usr/bin/env bash
set -euo pipefail

figlet -f slant "kapaisu" 2>/dev/null || true
echo "   dotfiles installer"
echo

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'; CYAN='\033[0;36m'; NC='\033[0m'
info()  { echo -e "  ${GREEN}ok${NC}  $*"; }
warn()  { echo -e "  ${YELLOW}!${NC}  $*"; }
die()   { echo -e "  ${RED}✗  $*${NC}" >&2; exit 1; }
step()  { echo -e "\n${CYAN}▶ $*${NC}"; }
ask_yn() { local _a; read -rp "  $1 [Y/n] " _a; [[ -z "$_a" || "$_a" =~ ^[Yy]$ ]]; }

[[ "$EUID" -eq 0 ]]         && die "Do not run as root."
command -v pacman &>/dev/null || die "pacman not found, this installer is Arch Linux only."
[[ -f "$DOTFILES/packages-core.txt" ]]     || die "packages-core.txt not found in $DOTFILES"
[[ -f "$DOTFILES/packages-optional.txt" ]] || die "packages-optional.txt not found in $DOTFILES"

echo -e "  Dotfiles from: ${CYAN}$DOTFILES${NC}"
echo
echo "  Components that will be configured:"
echo "    Hyprland 0.55+    Wayland compositor (Lua config)"
echo "    Waybar            status bar"
echo "    Rofi              app launcher, clipboard picker, emoji"
echo "    Kitty             terminal (optional)"
echo "    swaync            notification center"
echo "    wlogout           session logout screen"
echo "    Fastfetch         system fetch"
echo "    btop              system monitor"
echo "    Neovim            text editor (lazy.nvim, LSP, Treesitter) (optional)"
echo "    Zsh + Oh My Zsh   shell (powerlevel10k, autosuggestions, syntax highlight) (optional)"
echo "    hyprlock          lock screen"
echo "    hypridle          idle / power management daemon"
echo "    yazi              terminal file manager (via kitty, optional)"
echo "    awww              wallpaper daemon"
echo "    cliphist          clipboard history (wl-paste)"
echo "    extras            cava, extra fonts, vim, figlet, cmatrix, imv, ncdu... (optional)"
echo
echo "  Assets (copied to $HOME/.config/assets):"
echo "    Wallpapers            whitehat/ + blackhat/ backgrounds"
echo "    wlogout icons         lock, logout, power, sleep, restart"
echo "    Icon + GTK theme      install via yay (not bundled in repo)"
echo
read -rp "  Proceed? [y/N] " confirm
[[ "$confirm" =~ ^[Yy]$ ]] || { echo "Aborted."; exit 0; }

echo
if ask_yn "Install Kitty terminal?";  then INSTALL_KITTY=true; else INSTALL_KITTY=false; fi
if ask_yn "Install Zsh + Oh My Zsh?"; then INSTALL_ZSH=true;   else INSTALL_ZSH=false;   fi
if ask_yn "Install Neovim?";          then INSTALL_NVIM=true;   else INSTALL_NVIM=false;  fi
if ask_yn "Install extras (cava, extra fonts, vim, figlet, cmatrix, imv, ncdu...)?"; then INSTALL_EXTRAS=true; else INSTALL_EXTRAS=false; fi
echo

SKIP_PKGS=()
$INSTALL_KITTY  || SKIP_PKGS+=(kitty yazi)
$INSTALL_ZSH    || SKIP_PKGS+=(zsh zsh-autosuggestions zsh-completions zsh-syntax-highlighting zsh-theme-powerlevel10k-git)
$INSTALL_NVIM   || SKIP_PKGS+=(neovim lazygit nodejs npm python-pip)
$INSTALL_EXTRAS || SKIP_PKGS+=(figlet cmatrix hunspell-it ttf-firacode-nerd ttf-cascadia-code-nerd ttf-cascadia-mono-nerd ttf-iosevka-nerd ttf-iosevkaterm-nerd ttf-fira-mono ttf-fira-sans cava easyeffects vim ex-vi-compat imv ncdu iotop vimix-cursors)

step "1/6  Checking packages"

total=0
missing=()
while IFS= read -r line; do
    [[ "$line" =~ ^[[:space:]]*# || -z "${line// }" ]] && continue
    pkg="${line%%#*}"
    pkg="${pkg//[[:space:]]}"
    [[ -z "$pkg" ]] && continue
    [[ " ${SKIP_PKGS[*]} " == *" $pkg "* ]] && continue
    (( total++ )) || true
    pacman -Q "$pkg" &>/dev/null || missing+=("$pkg")
done < <(cat "$DOTFILES/packages-core.txt" "$DOTFILES/packages-optional.txt")

installed=$(( total - ${#missing[@]} ))
echo "  $installed / $total packages already installed"

if [[ ${#missing[@]} -gt 0 ]]; then
    warn "${#missing[@]} missing packages:"
    printf '      %s\n' "${missing[@]}"
    echo
    if ! command -v yay &>/dev/null; then
        warn "yay not found, install it first: https://github.com/Jguer/yay"
        warn "Skipping package install."
    else
        read -rp "  Install missing packages with yay? [y/N] " answer
        if [[ "$answer" =~ ^[Yy]$ ]]; then
            yay -S --needed "${missing[@]}"
        else
            warn "Skipping. Some features may not work."
        fi
    fi
else
    info "All $total packages present."
fi

link() {
    local src="$1" dst="$2"
    if [[ -L "$dst" && "$(readlink "$dst")" == "$src" ]]; then
        info "already linked  $dst"
        return
    fi
    if [[ -e "$dst" && ! -L "$dst" ]]; then
        warn "backing up  $dst to ${dst}.bak"
        mv "$dst" "${dst}.bak"
    fi
    [[ -L "$dst" ]] && rm "$dst"
    mkdir -p "$(dirname "$dst")"
    ln -sf "$src" "$dst"
    info "linked  $src  to  $dst"
}

step "2/6  Symlinking $HOME/.config dirs"
link "$DOTFILES/.config/hypr"       "$HOME/.config/hypr"
link "$DOTFILES/.config/waybar"     "$HOME/.config/waybar"
if $INSTALL_KITTY; then
    link "$DOTFILES/.config/kitty" "$HOME/.config/kitty"
    link "$DOTFILES/.config/yazi"  "$HOME/.config/yazi"
fi
link "$DOTFILES/.config/swaync"     "$HOME/.config/swaync"
link "$DOTFILES/.config/rofi"       "$HOME/.config/rofi"
link "$DOTFILES/.config/fastfetch"  "$HOME/.config/fastfetch"
link "$DOTFILES/.config/wlogout"    "$HOME/.config/wlogout"
link "$DOTFILES/.config/btop"       "$HOME/.config/btop"
link "$DOTFILES/.config/anyrun"     "$HOME/.config/anyrun"
link "$DOTFILES/.config/tmux"       "$HOME/.config/tmux"
link "$DOTFILES/.config/quickshell" "$HOME/.config/quickshell"
link "$DOTFILES/.config/gtk-3.0"    "$HOME/.config/gtk-3.0"
link "$DOTFILES/.config/gtk-4.0"    "$HOME/.config/gtk-4.0"
link "$DOTFILES/.config/swappy"     "$HOME/.config/swappy"
link "$DOTFILES/.config/starship.toml" "$HOME/.config/starship.toml"
if $INSTALL_NVIM;  then link "$DOTFILES/.config/nvim"  "$HOME/.config/nvim";  fi

if $INSTALL_ZSH; then
    step "3/6  Setting up Zsh"

    if [[ ! -d "$HOME/.oh-my-zsh" ]]; then
        info "Installing Oh My Zsh..."
        RUNZSH=no CHSH=no sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
        info "Oh My Zsh installed"
    else
        info "Oh My Zsh already present"
    fi

    link "$DOTFILES/.zshrc" "$HOME/.zshrc"

    if [[ "$SHELL" != "$(command -v zsh)" ]]; then
        chsh -s "$(command -v zsh)"
        info "Default shell changed to zsh (takes effect on next login)"
    else
        info "Default shell already zsh"
    fi

    echo
    warn "First zsh launch will run 'p10k configure' to set up the prompt."
    warn "zsh-autosuggestions and zsh-syntax-highlighting must be available"
    warn "as oh-my-zsh plugins, see README if they are missing."

else
    info "Skipping Zsh setup."
fi

step "4/6  Symlinking $HOME/.local/bin scripts"

mkdir -p "$HOME/.local/bin"
for script in "$DOTFILES/.local/bin/"*; do
    [[ -f "$script" ]] || continue
    chmod +x "$script"
    link "$script" "$HOME/.local/bin/$(basename "$script")"
done

step "5/6  Copying assets to $HOME/.config/assets"
if [[ ! -d "$HOME/.config/assets" ]]; then
    echo "  Copying assets (backgrounds, wlogout icons)..."
    cp -R "$DOTFILES/assets" "$HOME/.config/assets"
    info "assets copied to $HOME/.config/assets"
else
    echo "  Syncing new files into $HOME/.config/assets (existing files untouched)..."
    cp -Rn "$DOTFILES/assets/." "$HOME/.config/assets/"
    info "assets synced"
fi
echo
echo "  Icon theme and GTK theme, install separately if needed:"
echo "    yay -S tela-circle-icon-theme-dracula-git"
echo "    yay -S catppuccin-gtk-theme-mocha"

step "6/6  Initializing ink theme"
echo "  Running theme-switch.sh ink"
bash "$DOTFILES/.config/waybar/scripts/theme-switch.sh" ink 2>/dev/null || true
info "theme initialized"

echo
echo -e "${GREEN}  installed. log out and back in, then run uwsm start hyprland${NC}"
