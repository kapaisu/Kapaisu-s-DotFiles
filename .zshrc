[[ -o interactive && "$(</proc/$PPID/comm)" == kitty && -z $TMUX ]] && fastfetch

typeset -U path PATH
path=("$HOME/.local/bin" "$HOME/.cargo/bin" $path)

export EDITOR=nvim VISUAL=nvim PAGER=less
export LESS='-R -F -i -J -x4 --mouse'
export MANPAGER="sh -c 'col -bx | bat -l man -p'"
export MANROFFOPT='-c'
export BAT_THEME=ansi
export LS_COLORS='di=1;97:ln=36:or=4;31:mi=4;31:ex=31:so=90:pi=90:bd=90:cd=90:su=1;31:sg=1;31:tw=1;97:ow=1;97:st=1;97'
export EZA_COLORS='sc=0:bu=4:im=0:vi=0:mu=0:lo=0:cr=31:do=0:co=90:tm=90:cm=90:da=90:uu=37:un=31:gu=90:gn=90:sn=37:sb=90:ur=37:uw=37:ux=31:ue=31:gr=90:gw=90:gx=90:tr=90:tw=90:tx=90:xx=90:lp=36:ga=37:gm=31:gd=31:gv=37:gt=37'

export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow --exclude .git'
export FZF_CTRL_T_COMMAND=$FZF_DEFAULT_COMMAND
export FZF_ALT_C_COMMAND='fd --type d --hidden --follow --exclude .git'
export FZF_DEFAULT_OPTS="--layout=reverse --height=45% --info=inline-right --no-separator --no-scrollbar \
--prompt='> ' --pointer='>' --marker='+' \
--color=bg:-1,bg+:#141414,fg:#8a8a8a,fg+:#ffffff,hl:#ff2e3e,hl+:#ff2e3e,query:#ffffff \
--color=info:#5c5c5c,prompt:#ff2e3e,pointer:#ff2e3e,marker:#ff2e3e,spinner:#5c5c5c,header:#5c5c5c,border:#2a2a2a,gutter:-1"
export FZF_CTRL_T_OPTS="--preview 'bat -pp --color=always --line-range :200 {}'"
export FZF_ALT_C_OPTS="--preview 'eza -T -L 2 --color=always {}'"

HISTFILE=~/.zsh_history
HISTSIZE=100000
SAVEHIST=100000
setopt EXTENDED_HISTORY SHARE_HISTORY HIST_IGNORE_ALL_DUPS HIST_IGNORE_SPACE HIST_REDUCE_BLANKS HIST_VERIFY HIST_FIND_NO_DUPS
setopt AUTO_CD AUTO_PUSHD PUSHD_IGNORE_DUPS PUSHD_SILENT INTERACTIVE_COMMENTS NO_BEEP EXTENDED_GLOB NOCASEGLOB NOCASEMATCH

WORDCHARS=${WORDCHARS//[\/.-]}

zmodload zsh/complist
autoload -Uz compinit
() {
    local dump=${XDG_CACHE_HOME:-$HOME/.cache}/zsh/zcompdump
    mkdir -p ${dump:h}
    if [[ -n $dump(#qN.mh+24) || ! -f $dump ]]; then
        compinit -d $dump
    else
        compinit -C -d $dump
    fi
}
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|[._-]=* r:|=*' 'l:|=* r:|=*'
zstyle ':completion:*' list-colors ${(s.:.)LS_COLORS}
zstyle ':completion:*' group-name ''
zstyle ':completion:*' squeeze-slashes true
zstyle ':completion:*' use-cache on
zstyle ':completion:*' cache-path ${XDG_CACHE_HOME:-$HOME/.cache}/zsh/compcache
zstyle ':completion:*:descriptions' format '%F{8}%d%f'
zstyle ':completion:*:warnings' format '%F{1}no match%f'
zstyle ':completion:*:*:kill:*:processes' command 'ps -u $USER -o pid,%cpu,comm'

bindkey -e
autoload -Uz up-line-or-beginning-search down-line-or-beginning-search edit-command-line
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
zle -N edit-command-line
bindkey '^[[A' up-line-or-beginning-search
bindkey '^[[B' down-line-or-beginning-search
bindkey '^[[1;5C' forward-word
bindkey '^[[1;5D' backward-word
bindkey '^[[H' beginning-of-line
bindkey '^[[F' end-of-line
bindkey '^[[3~' delete-char
bindkey '^H' backward-kill-word
bindkey '^Z' undo
bindkey '^X^E' edit-command-line
bindkey -M menuselect '^[[Z' reverse-menu-complete

alias ls='eza --group-directories-first'
alias ll='eza -l --group-directories-first --git --time-style=long-iso'
alias la='eza -la --group-directories-first --git --time-style=long-iso'
alias lt='eza -T -L 2 --git-ignore'
alias cat='bat -pp'
alias grep='grep --color=auto'
alias diff='diff --color=auto'
alias ip='ip -color=auto'
alias mkdir='mkdir -p'
alias df='df -h'
alias du='du -h'
alias free='free -h'
alias ..='cd ..'
alias ...='cd ../..'
alias v='nvim'
alias g='git'
alias gs='git status -sb'
alias gl='git log --oneline --graph --decorate -20'
alias gd='git diff'
alias ports='ss -tulpn'
alias conns='ss -tupn state established'
alias addrs='ip -brief address'
alias routes='ip route'

mkcd() { mkdir -p "$1" && cd "$1" }
serve() { python -m http.server "${1:-8000}" --bind "${2:-127.0.0.1}" }
b64e() { printf '%s' "$*" | base64 -w0; echo }
b64d() { printf '%s' "$*" | base64 -d; echo }
urle() { python -c 'import sys,urllib.parse as u;print(u.quote(" ".join(sys.argv[1:]),safe=""))' "$@" }
urld() { python -c 'import sys,urllib.parse as u;print(u.unquote(" ".join(sys.argv[1:])))' "$@" }
genpass() { LC_ALL=C tr -dc 'A-Za-z0-9!@#%^*_+=-' </dev/urandom | head -c "${1:-24}"; echo }
hashes() { local a; for a in md5 sha1 sha256 sha512; do printf '%-7s %s\n' $a "$(${a}sum < "$1" | cut -d' ' -f1)"; done }
myip() { curl -fsS https://am.i.mullvad.net/json | jq -r '"\(.ip)  \(.city), \(.country)  mullvad: \(.mullvad_exit_ip)"' }
fe() { local f; f=$(fzf --preview 'bat -pp --color=always --line-range :200 {}') && $EDITOR "$f" }
flatpak() {
    if [[ $1 == override && "$*" == *org.vinegarhq.Sober* && "$*" == *nosocket=wayland* ]]; then
        print -u2 "blocked: Sober must stay on native Wayland or the camera cursor escapes the window"
        return 1
    fi
    command flatpak "$@"
}
fkill() { local p; p=$(ps -u $USER -o pid=,comm=,args= | fzf -m --header='kill' | awk '{print $1}') && [[ -n $p ]] && kill ${=p} }
extract() {
    case "$1" in
        *.tar.gz|*.tgz)   tar xzf "$1" ;;
        *.tar.xz|*.txz)   tar xJf "$1" ;;
        *.tar.zst)        tar --zstd -xf "$1" ;;
        *.tar.bz2|*.tbz2) tar xjf "$1" ;;
        *.tar)            tar xf "$1" ;;
        *.gz)             gunzip "$1" ;;
        *.xz)             unxz "$1" ;;
        *.zst)            unzstd "$1" ;;
        *.bz2)            bunzip2 "$1" ;;
        *.zip)            unzip "$1" ;;
        *.7z)             7z x "$1" ;;
        *.rar)            unrar x "$1" ;;
        *)                print -u2 "extract: unknown archive: $1"; return 1 ;;
    esac
}

source <(fzf --zsh)
eval "$(zoxide init zsh)"
eval "$(starship init zsh)"

ZSH_AUTOSUGGEST_STRATEGY=(history completion)
ZSH_AUTOSUGGEST_BUFFER_MAX_SIZE=64
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=#4a4a4a'
source /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh

ZSH_HIGHLIGHT_HIGHLIGHTERS=(main brackets)
source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
ZSH_HIGHLIGHT_STYLES[default]='none'
ZSH_HIGHLIGHT_STYLES[unknown-token]='fg=#ff2e3e'
ZSH_HIGHLIGHT_STYLES[reserved-word]='fg=#d4d4d4'
ZSH_HIGHLIGHT_STYLES[command]='fg=#59d499'
ZSH_HIGHLIGHT_STYLES[builtin]='fg=#59d499'
ZSH_HIGHLIGHT_STYLES[alias]='fg=#59d499'
ZSH_HIGHLIGHT_STYLES[suffix-alias]='fg=#ffffff'
ZSH_HIGHLIGHT_STYLES[function]='fg=#59d499'
ZSH_HIGHLIGHT_STYLES[precommand]='fg=#ff2e3e'
ZSH_HIGHLIGHT_STYLES[commandseparator]='fg=#5c5c5c'
ZSH_HIGHLIGHT_STYLES[redirection]='fg=#5c5c5c'
ZSH_HIGHLIGHT_STYLES[path]='fg=#d4d4d4,underline'
ZSH_HIGHLIGHT_STYLES[path_prefix]='fg=#d4d4d4,underline'
ZSH_HIGHLIGHT_STYLES[globbing]='fg=#8a8a8a'
ZSH_HIGHLIGHT_STYLES[history-expansion]='fg=#8a8a8a'
ZSH_HIGHLIGHT_STYLES[single-hyphen-option]='fg=#8a8a8a'
ZSH_HIGHLIGHT_STYLES[double-hyphen-option]='fg=#8a8a8a'
ZSH_HIGHLIGHT_STYLES[single-quoted-argument]='fg=#e8c26a'
ZSH_HIGHLIGHT_STYLES[double-quoted-argument]='fg=#e8c26a'
ZSH_HIGHLIGHT_STYLES[dollar-quoted-argument]='fg=#e8c26a'
ZSH_HIGHLIGHT_STYLES[back-quoted-argument]='fg=#e8c26a'
ZSH_HIGHLIGHT_STYLES[dollar-double-quoted-argument]='fg=#d4d4d4'
ZSH_HIGHLIGHT_STYLES[assign]='fg=#8a8a8a'
ZSH_HIGHLIGHT_STYLES[comment]='fg=#5c5c5c'
ZSH_HIGHLIGHT_STYLES[arg0]='fg=#59d499'
ZSH_HIGHLIGHT_STYLES[bracket-error]='fg=#ff2e3e'
ZSH_HIGHLIGHT_STYLES[bracket-level-1]='fg=#8a8a8a'
ZSH_HIGHLIGHT_STYLES[bracket-level-2]='fg=#e8c26a'
ZSH_HIGHLIGHT_STYLES[bracket-level-3]='fg=#d4d4d4'
