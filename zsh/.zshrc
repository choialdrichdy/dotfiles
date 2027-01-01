# Performance test - uncomment as needed
# zmodload zsh/zprof

# Keep the first occurrence of each directory, including scalar assignments.
typeset -U PATH path FPATH fpath

# GPG pinentry needs the current terminal
export GPG_TTY=$(tty)

# Fix SSH auth socket for tmux
if [ -z "$REX_BLOCK" ] && [ -n "$SSH_AUTH_SOCK" ] && [ "$SSH_AUTH_SOCK" != "$HOME/.ssh/ssh_auth_sock" ]; then
    rm -f "$HOME/.ssh/ssh_auth_sock"
    ln -sf "$SSH_AUTH_SOCK" "$HOME/.ssh/ssh_auth_sock"
    export SSH_AUTH_SOCK="$HOME/.ssh/ssh_auth_sock"
fi
# =========================================================
# Plugin Manager
# =========================================================
ZINIT_HOME="${XDG_DATA_HOME:-${HOME}/.local/share}/zinit/zinit.git"

# Install Zinit, if it is not there
if [ ! -d "$ZINIT_HOME" ]; then
    mkdir -p "$(dirname $ZINIT_HOME)"
    git clone https://github.com/zdharma-continuum/zinit.git "$ZINIT_HOME"
fi

source "${ZINIT_HOME}/zinit.zsh"

zinit light zsh-users/zsh-syntax-highlighting
zinit light zsh-users/zsh-completions
zinit light zsh-users/zsh-autosuggestions
zinit light Aloxaf/fzf-tab

zinit snippet OMZP::git
zinit snippet OMZP::aws
zinit snippet OMZP::kubectl
zinit snippet OMZP::kubectx

# Load completion system
autoload -Uz compinit && compinit

# Initialize completion with cached metadata file
# compinit -d "$XDG_CACHE_HOME/zsh/zcompdump"

zinit cdreplay -q

# =========================================================
# History
# =========================================================

HISTSIZE=100000
HISTFILE=~/.zsh_history
SAVEHIST=$HISTSIZE

setopt sharehistory  # also appends to the history file
setopt hist_ignore_space
setopt hist_ignore_all_dups
setopt hist_save_no_dups
setopt hist_find_no_dups

# =========================================================
# Shell behaviour
# =========================================================

setopt AUTOCD
setopt NOBEEP
setopt NUMERIC_GLOB_SORT  # sort file10 after file9, not after file1

# =========================================================
# Completion Styling
# =========================================================
# Make completion case-insensitive
# Example: "doc" can complete to "Documents"
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'  # lowercase input matches upper and lower
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*' menu no
zstyle ':fzf-tab:complete:cd:*' fzf-preview 'ls --color $realpath'
zstyle ':fzf-tab:complete:__zoxide_z:*' fzf-preview 'ls --color $realpath'

# =========================================================
# fzf config
# =========================================================

export FZF_DEFAULT_COMMAND='fd --type f --hidden --strip-cwd-prefix'  # strip-cwd-prefix removes the leading ./ from results

# Ctrl-T uses fd
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"

# UI
export FZF_DEFAULT_OPTS='
  --height=60%
  --layout=reverse
  --border=rounded
  --prompt="  "
  --pointer="  "
  --preview-window=right:65%:wrap:border-left
'

export _FZF_PREVIEW_CMD='bat --color=always --style=plain,numbers --line-range=:500 {}'
export FZF_CTRL_T_OPTS="--preview '$_FZF_PREVIEW_CMD'"

# Ctrl+F: file picker excluding hidden files
_fzf_file_no_hidden() {
  local cmd result
  cmd="${FZF_DEFAULT_COMMAND/--hidden /}"
  result=$(eval "${cmd:-find . -type f}" | fzf --preview "$_FZF_PREVIEW_CMD") \
    && LBUFFER+="$result"  # LBUFFER is the text left of the cursor
  zle reset-prompt
}
zle -N _fzf_file_no_hidden

# =========================================================
# Bindings
# =========================================================
bindkey -e
bindkey '^p' history-search-backward
bindkey '^n' history-search-forward
bindkey '^f' _fzf_file_no_hidden
bindkey '^u' backward-kill-line  # match bash/readline: delete to start of line, not the whole line

# =========================================================
# Aliases
# =========================================================
# Better ls
alias ls='eza --icons'

# Detailed listing
alias ll='eza -lh --icons --git'

# Detailed listing including hidden files
alias la='eza -lah --icons --git'

# Tree view
alias tree='eza --tree --icons'

# Reuse ls completions for eza (avoids defining a separate completion function)
compdef eza=ls

# Core utilities
alias diff='diff --color=auto'
alias df='df -h'

alias lg='lazygit'

# Navigation
alias -- -='cd -'  # -- prevents - being parsed as a flag; cd - jumps to previous directory

lf() { # zsh follow lf navigation
    local tmp dir
    tmp=$(mktemp)
    command lf -last-dir-path="$tmp" "$@"
    if [ -f "$tmp" ]; then
        dir=$(cat "$tmp")
        rm -f "$tmp"
        [ -d "$dir" ] && [ "$dir" != "$(pwd)" ] && cd "$dir"
    fi
}

# Editor
alias vim='nvim'
alias n='nvim'

# Git
# alias glog='PAGER="less -F -X" git log'                              # -F quit if one screen, -X no clear on exit
# alias gadog='PAGER="less -F -X" git log --all --decorate --oneline --graph'
# alias dotfiles='git --git-dir=$HOME/.dotfiles --work-tree=$HOME'

# Tmux
alias t='tmux'
alias ta='tmux attach'
alias tk='tmux kill-session -t'
alias tks='tmux kill-server'

# =========================================================
# Shell integrations
# =========================================================
eval "$(mise activate zsh)"
source <(fzf --zsh)
eval "$(starship init zsh)"
if command -v direnv >/dev/null 2>&1; then eval "$(direnv hook zsh)"; fi

# worktrunk integration
if command -v wt >/dev/null 2>&1; then eval "$(command wt config shell init zsh)"; fi

# zoxide: keep last. --cmd cd makes `cd` itself zoxide-aware (and adds `cdi`).
eval "$(zoxide init zsh --cmd cd)"

# autoload -U +X bashcompinit && bashcompinit
# complete -o nospace -C /home/aldrich/.local/share/mise/installs/terragrunt/1.1.4/terragrunt_linux_amd64 terragrunt
#
# Performance test - uncomment as needed
# zprof

