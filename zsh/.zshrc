# ~/.zshrc
[[ -o interactive ]] || return

# Terminal and vi command-line editing
if [[ -t 0 ]]; then
    stty -echoctl 2>/dev/null || true
    stty stop undef 2>/dev/null || true
fi
bindkey -v

# disable highlighting of pasted text
zle_highlight=('paste:none')

# blinking cursor in viins, block in vicmd
function zle-keymap-select() {
    if [[ $KEYMAP == vicmd ]]; then
        print -n '\e[2 q'
    else
        print -n '\e[5 q'
    fi
}
zle -N zle-keymap-select

function zle-line-init() { zle -K viins; print -n '\e[5 q'; }
zle -N zle-line-init

function zle-line-finish() { print -n '\e[2 q'; }
zle -N zle-line-finish

setopt AUTO_CD GLOB_DOTS EXTENDED_GLOB DOT_GLOB

# Detect OS once for PATH and prompt
detect_os() {
    if [[ -r /etc/os-release ]]; then
        ( source /etc/os-release; print -r -- "$ID" )
    fi
}
OS=$(detect_os)

# PATH: keep inherited entries (including system-managed paths), without duplicates.
typeset -U path PATH
path=( /sbin /bin /usr/local/sbin /usr/local/bin /usr/sbin /usr/bin $path )
for p in "$HOME/.local/bin" "$HOME/.cargo/bin" /usr/local/go/bin; do
    [[ -d $p ]] && path+=( "$p" )
done

# OS specific settings
if [[ $OS == arch && -d $HOME/.local/share/npm/bin ]]; then
    path+=( "$HOME/.local/share/npm/bin" )
fi

if [[ $OS == ubuntu ]]; then
    for p in /snap/bin "$HOME/.local/share/pi-node/current/bin"; do
        [[ -d $p ]] && path=( "$p" $path )
    done
fi

is_wsl=0
if grep -qi microsoft /proc/version 2>/dev/null; then
    is_wsl=1
    for p in /usr/lib/wsl/lib /mnt/c/WINDOWS/System32 /mnt/c/WINDOWS; do
        [[ -d $p ]] && path+=( "$p" )
    done
fi

export PATH

# Optional local environment
[[ -f $HOME/.config/shell/myenv ]] && source "$HOME/.config/shell/myenv"

# History
HISTFILE="$HOME/.local/state/zsh/zsh_history"
[[ -d ${HISTFILE:h} ]] || mkdir -p -- "${HISTFILE:h}"
HISTSIZE=50000
SAVEHIST=50000
setopt APPEND_HISTORY SHARE_HISTORY HIST_IGNORE_SPACE HIST_IGNORE_ALL_DUPS
setopt HIST_SAVE_NO_DUPS HIST_EXPIRE_DUPS_FIRST EXTENDED_HISTORY
source <(fzf --zsh) # ctrl-r for history search

# Directory stack
setopt AUTO_PUSHD PUSHD_SILENT PUSHD_IGNORE_DUPS
zmodload zsh/complist
autoload -Uz compinit
mkdir -p -- "$HOME/.cache/zsh"
compinit -d "$HOME/.cache/zsh/zcompdump"

# Directory colors and OneDark shell colors
if command -v dircolors >/dev/null 2>&1; then
    if [[ -f $HOME/.config/shell/dircolors-onedark ]]; then
        eval "$(dircolors -b "$HOME/.config/shell/dircolors-onedark")"
    elif [[ -f $HOME/.dircolors ]]; then
        eval "$(dircolors -b "$HOME/.dircolors")"
    else
        eval "$(dircolors -b)"
    fi
fi

if [[ -s $HOME/.config/shell/onedark-colors.sh ]]; then
    source "$HOME/.config/shell/onedark-colors.sh"
fi

# Tab completion
LISTMAX=500
zstyle ':completion:*' menu select
zstyle ':completion:*' verbose yes
zstyle ':completion:*:descriptions' format '%F{yellow}-- %d --%f'
zstyle ':completion:*' group-name ''
zstyle ':completion:*:cd:*' completer _complete _approximate
zstyle ':completion:*' select-prompt '%S%p'
zstyle ':completion:*:default' list-colors ${(s.:.)LS_COLORS}
zstyle ':completion:*' use-cache on
zstyle ':completion:*' cache-path "$HOME/.cache/zsh/zcompcache"
setopt AUTO_MENU AUTO_LIST COMPLETE_IN_WORD ALWAYS_TO_END
# unsetopt MENU_COMPLETE
setopt AUTO_PARAM_SLASH LIST_PACKED

# define g for git tab-complete
if command -v git >/dev/null 2>&1; then
    compdef g=git
fi

# Keybindings
autoload -Uz up-line-or-beginning-search down-line-or-beginning-search
autoload -Uz edit-command-line
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
zle -N edit-command-line
for map in viins vicmd; do
    bindkey -M "$map" '^[[A' up-line-or-beginning-search # up arrow
    bindkey -M "$map" '^[[B' down-line-or-beginning-search # down arrow
    bindkey -M "$map" '^[[Z' reverse-menu-complete # shift+tab 
    bindkey -M "$map" '^Xe' edit-command-line
done
bindkey -M viins '^a' beginning-of-line
bindkey -M viins '^e' end-of-line
bindkey -M viins "^k" up-line-or-beginning-search
bindkey -M viins "^j" down-line-or-beginning-search
bindkey -M menuselect '^j' down-line-or-history
bindkey -M menuselect '^k' up-line-or-history
bindkey '^_' undo
bindkey -s '^g' 'git add . && git commit -m ""\e[D'
bindkey -s '^Xr' $'exec zsh\r'

# use y to yank text to clipboard
vi-yank-to-clipboard() {
    zle vi-yank
    if command -v wl-copy >/dev/null 2>&1; then
        print -rn -- "$CUTBUFFER" | wl-copy
    fi
}
zle -N vi-yank-to-clipboard
bindkey -M vicmd 'y' vi-yank-to-clipboard

# copy the contents of the command line to the clipboard
copy-to-clipboard() {
    if command -v wl-copy >/dev/null 2>&1; then
        echo -n $BUFFER | wl-copy
    fi
}
zle -N copy-to-clipboard
bindkey '^y' copy-to-clipboard

# load zmv
autoload zmv

# ssh agent
SSH_ENV="$HOME/.ssh/agent_env"
SSH_BOOTSTRAP="$HOME/.ssh/ssh_agent.sh"
if [[ -x $SSH_BOOTSTRAP ]]; then
    "$SSH_BOOTSTRAP"
    [[ -f $SSH_ENV ]] && source "$SSH_ENV" >/dev/null
fi

# Use pinentry-tty if in a terminal and the gui if not
if command -v gpg-connect-agent >/dev/null 2>&1 && [[ -t 1 ]]; then
    export GPG_TTY="$(tty)"
    gpg-connect-agent updatestartuptty /bye >/dev/null 2>&1 || true
fi

# Python venv auto-activation
auto_venv_path=''
auto_venv_pwd=''

find_venv_dir() {
    local dir name

    dir=$PWD
    while [[ $dir != / ]]; do
        for name in .venv venv env; do
            if [[ -f $dir/$name/bin/activate ]]; then
                print -r -- "$dir/$name"
                return 0
            fi
        done
        dir=${dir:h}
    done
    return 1
}

auto_venv() {
    local found_venv

    [[ $PWD == $auto_venv_pwd ]] && return 0

    auto_venv_pwd=$PWD
    found_venv=$(find_venv_dir 2>/dev/null) || found_venv=''

    if [[ -n $auto_venv_path && $found_venv != $auto_venv_path ]]; then
        if (( $+functions[deactivate] )); then
            deactivate >/dev/null 2>&1 || true
        else
            path=( ${path:#$auto_venv_path/bin} )
            unset VIRTUAL_ENV
        fi
        auto_venv_path=''
    fi

    [[ -n $found_venv ]] || return 0
    [[ -n ${VIRTUAL_ENV:-} && -z $auto_venv_path ]] && return 0
    if [[ ${VIRTUAL_ENV:-} != $found_venv ]]; then
        source "$found_venv/bin/activate" || return
    fi
    auto_venv_path=$found_venv
}

# Prompt
os_icon() {
    case $OS in
        arch)
            if [[ "$is_wsl" -eq 1 ]]; then
                print -n ''
            else 
                print -n ' '
            fi
            ;;
        ubuntu) 
            print -n ' ' ;;
        *) 
            print -n '@' ;;
    esac
}
OS_ICON=$(os_icon)

git_branch_name() {
    git symbolic-ref --quiet --short HEAD 2>/dev/null ||
        git rev-parse --short HEAD 2>/dev/null || return 0
}

git_is_dirty() {
    [[ -n $(git status --porcelain=v1 --ignore-submodules=all 2>/dev/null) ]]
}

set_prompt() {
    local prompt_color info_color branch_color venv_color dirty_color
    local dollar branch git_segment venv_segment

    prompt_color='%F{8}'
    info_color='%F{4}'
    branch_color='%F{1}'
    venv_color='%F{2}'
    dirty_color='%F{208}'
    pointer='❯'

    if (( EUID == 0 )); then
        prompt_color='%F{12}'
        info_color='%F{1}'
        branch_color='%F{4}'
        pointer='#'
    fi

    venv_segment=''
    [[ -n ${VIRTUAL_ENV:-} ]] && \
        if [[ "$is_wsl" -eq 1 ]]; then
            venv_segment="${venv_color}${prompt_color}"
        else
            venv_segment="${venv_color} ${prompt_color}"
        fi

    git_segment=''
    branch=$(git_branch_name)
    if [[ -n $branch ]]; then
        branch=${branch//\%/%%}
        git_segment=" ${branch_color}${branch}"
        if git_is_dirty; then
            if [[ $OS_ICON == '@' ]]; then
                git_segment+=" ${dirty_color} !! "
            else
                git_segment+=" ${dirty_color}${OS_ICON} "
            fi
        fi
        git_segment+='%f'
    fi
    PS1=$'\n'
    PS1+="${prompt_color}${venv_segment}${info_color}%n${OS_ICON}%m "
    # PS1+="${prompt_color}${info_color}%~${prompt_color}${git_segment}"
    PS1+="${prompt_color}${info_color}%~${prompt_color}${git_segment} %F{0}.%f"
    PS1+=$'\n'
    PS1+="${info_color}${pointer}%f "
}

autoload -Uz add-zsh-hook
add-zsh-hook precmd auto_venv
add-zsh-hook precmd set_prompt

# pager, editor, fzf
export PAGER=less
export LESS='-R -X -F --use-color'
export LESS_TERMCAP_me=$'\e[0m'
export LESS_TERMCAP_se=$'\e[0m'
export LESS_TERMCAP_ue=$'\e[0m'
export LESS_TERMCAP_md=$'\e[38;2;97;175;239m\e[1m'
export LESS_TERMCAP_mr=$'\e[38;2;198;120;221m'
export LESS_TERMCAP_us=$'\e[38;2;152;195;121m'
export LESS_TERMCAP_so=$'\e[48;2;40;44;52m\e[38;2;229;192;123m'

# man page viewing 
export GROFF_NO_SGR=1
export MANPAGER=$PAGER

# bat theme
export BAT_THEME=OneHalfDark

# The one, true editor
export EDITOR=nvim VISUAL=nvim

# fzf defaults
export FZF_DEFAULT_OPTS='
  --height=100%
  --border=sharp
  --prompt="❯ "
  --margin=1,3
  --padding=1
  --tiebreak=length,begin,index
  --color=fg:#abb2bf,fg+:#ffffff,hl:#e5c07b,hl+:#e5c07b
  --color=info:#56b6c2,prompt:#61afef,pointer:#98c379
  --color=marker:#98c379,spinner:#e06c75,header:#61afef
  --color=border:#3e4451,label:#61afef
'

# leave one terminal row unused for tab complete
tab_with_prompt_room() {
    local tty_state
    tty_state=$(stty -F /dev/tty -g 2>/dev/null) || {
        zle expand-or-complete
        return
    }
    stty -F /dev/tty -isig
    local LINES=$(( LINES > 3 ? LINES - 1 : LINES ))
    { zle expand-or-complete } always { stty -F /dev/tty "$tty_state" }
}
zle -N tab_with_prompt_room
bindkey -M menuselect '^C' send-break
for map in viins vicmd; do
    bindkey -M "$map" '^I' tab_with_prompt_room
done

#
# functions
#
# fzf cd history
cdh() {
    local dir
    command -v fzf >/dev/null 2>&1 || return 1
    dir=$(dirs -v | fzf --prompt='jump to dir ❯ ' | awk '{print $2}') || return
    [[ -n $dir ]] || return
    cd "${dir/#\~/$HOME}"
}

# fzf history picker
fh() {
    local cmd
    command -v fzf >/dev/null 2>&1 || return 1
    cmd=$(fc -l 1 | fzf --tac --no-sort --prompt='history ❯ ' |
        sed 's/^[[:space:]]*[0-9*]*[[:space:]]*//') || return
    [[ -n $cmd ]] && eval "$cmd"
}

# fzf picker with with preview
fv() {
    local file
    command -v fzf >/dev/null 2>&1 || return 1
    file=$(find . -type f | fzf \
        --preview 'bat --style=numbers --color=always {} 2>/dev/null || cat {}' \
        --preview-window=up:50%:wrap --prompt='select file ❯ ' --exit-0) || return
    [[ -n $file ]] && xdg-open "$file"
}

# fzf directory picker
fcd() {
    local search_path dir prompt
    command -v find >/dev/null 2>&1 && \
        command -v fzf >/dev/null 2>&1 && \
        command -v xdg-open >/dev/null 2>&1 || return 1
    search_path="${1-$HOME}"
    prompt="cd ❯ "
    dir=$(find "$search_path" -type d -print 2>/dev/null | \
        fzf --prompt="$prompt") || return
    [[ -d $dir ]] && cd "$dir"
}

# fzf process killer
fk() {
    command -v fzf >/dev/null 2>&1 || return 1
    ps -ef | sed 1d | fzf -m --prompt='kill process ❯ ' |
        awk '{print $2}' | xargs -r kill -9
}

# copy to clipboard
y() { 
    if [[ "${XDG_SESSION_TYPE:-}" == wayland ]] && command -v wl-copy >/dev/null 2>&1; then
        wl-copy
    else
        command -v xclip >/dev/null 2>&1 && xclip -selection clipboard;
    fi
}

# toggle screenkey
sk() {
    if pgrep -x screenkey >/dev/null; then
        pkill -x screenkey
    else
        screenkey -g '1920x300+1900+20' -s large >/dev/null 2>&1 &
    fi
}

# list tmux session
tl() { command -v tmux >/dev/null 2>&1 && tmux list-sessions | column -t; }

# man page search
ms () {
    for cmd in fzf awk xargs; do
        command -v $cmd >/dev/null 2>&1 || return 1
    done

    man -k . | fzf --exact --nth=1 \
        --prompt='man page search ❯ ' |
        awk '{gsub(/[()]/, "", $2); printf "%s %s", $2, $1}' |
        xargs -r man
}

# open a PFD in zathura and detach
z () {
    if command -v zathura >/dev/null 2>&1; then
        nohup zathura "$1" >/dev/null 2>&1 &
    else
        echo "error: zathura not found"
    fi
}

# check git status of remote
gsr () {
    git fetch && git status -sb
}

# Aliases
alias ....="cd ../../.."
alias ...="cd ../.."
alias ..="cd .."
alias bat='bat --style=plain --theme="OneHalfDark" --pager="less -RFX"'
alias bt='bluetoothctl'
alias btC='bluetoothctl devices Connected'
alias btc='bluetoothctl connect'
alias btd='bluetoothctl disconnect'
alias btl='bluetoothctl devices'
alias chprompt='source ~/.local/bin/chprompt'
alias feh='feh --image-bg black --auto-zoom --scale-down'
alias ff="fastfetch"
alias g='git'
alias ga='git add .'
alias gb='git --no-pager branch'
alias gc='git commit'
alias gcm='git commit -m'
alias gco='git checkout'
alias gd='git diff | nvim -R -'
alias gf='git fetch'
alias gm='git merge'
alias grep='grep --color=auto'
alias gs='git status'
alias h='history 1'
alias hl='rg --passthru'
alias l='ls --color=auto'
alias la='ls -A'
alias le='less -X'
alias ll='ls -Alh'
alias ls='ls --color=auto'
alias md="mkdir -p"
alias micc='arecord -f cd -vv -D default /dev/null'
alias montage='feh --image-bg black --montage'
alias nv='nvim'
command -v xdg-open >/dev/null 2>&1 &&
    alias open='xdg-open'
alias p="ping"
alias pull='git pull'
alias push='git push'
alias py='python3'
alias q='exit'
alias rcd="script -m advanced"
alias rs="rsync -avzr"
alias slides='feh --image-bg black -D 3 --auto-zoom --scale-down'
alias t="telnet"
alias ta="tmux attach -t"
alias ts="tailscale"
alias vim="nvim"
# alias z='zathura'

# Load local aliases
if [[ -f $HOME/.config/shell/local_aliases ]]; then
    source "$HOME/.config/shell/local_aliases"
fi
