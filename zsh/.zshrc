# --- tmux: attach to main session
if [[ -z "$TMUX" && -o interactive ]]; then
  if ! tmux has-session -t main 2>/dev/null; then
    exec tmux new-session -s main
  elif ! tmux list-clients -t main 2>/dev/null | grep -q .; then
    exec tmux attach-session -t main
  fi
fi

# --- Environment
export ROCM_PATH=/opt/rocm
export HSA_OVERRIDE_GFX_VERSION=10.3.0
# set global Qt Font variable (fixes OpenCV requiring QtFont)
export QT_QPA_FONTDIR=/usr/share/fonts/TTF
. "$HOME/.cargo/env"
export PATH="$HOME/.local/bin:$PATH"

# sudo password prompt with a lock icon (Nerd Font, U+F023)
export SUDO_PROMPT=$' [sudo] password for %p: '

# fzf uses fd (fast, respects .gitignore)
export FZF_DEFAULT_COMMAND='fd --type f --hidden --exclude .git'
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
export FZF_ALT_C_COMMAND='fd --type d --hidden --exclude .git'

# --- Zinit
ZINIT_HOME="${XDG_DATA_HOME:-${HOME}/.local/share}/zinit/zinit.git"
if [ ! -d "$ZINIT_HOME" ]; then
   mkdir -p "$(dirname $ZINIT_HOME)"
   git clone https://github.com/zdharma-continuum/zinit.git "$ZINIT_HOME"
fi
source "${ZINIT_HOME}/zinit.zsh"

# vi-mode
ZVM_VI_INSERT_ESCAPE_BINDKEY=jj # ESC stays bound as well
ZVM_LINE_INIT_WIDGET="zle-line-init"
zinit ice depth=1; zinit light jeffreytse/zsh-vi-mode

zinit light zsh-users/zsh-completions

# Snippets
zinit snippet OMZL::git.zsh
zinit snippet OMZP::git
zinit snippet OMZP::sudo
zinit snippet OMZP::archlinux
zinit snippet OMZP::aws
zinit snippet OMZP::kubectl
zinit snippet OMZP::command-not-found

# Completions
autoload -Uz compinit && compinit
zinit cdreplay -q

zinit light Aloxaf/fzf-tab
zinit light hlissner/zsh-autopair
zinit light MichaelAquilina/zsh-you-should-use
zinit light zsh-users/zsh-autosuggestions
zinit light zsh-users/zsh-history-substring-search
zinit light zsh-users/zsh-syntax-highlighting # keep last

# --- Options
HISTSIZE=50000
SAVEHIST=$HISTSIZE
HISTFILE=~/.zsh_history
setopt appendhistory sharehistory extended_history
setopt hist_ignore_space hist_ignore_all_dups hist_save_no_dups
setopt hist_find_no_dups hist_reduce_blanks
setopt interactive_comments auto_cd

# --- Completion styling
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*' menu no
zstyle ':fzf-tab:complete:cd:*' fzf-preview 'lsd --tree --depth=1 --color=always $realpath'
zstyle ':fzf-tab:complete:__zoxide_z:*' fzf-preview 'lsd --tree --depth=1 --color=always $realpath'

# --- Keybindings
zvm_after_init() {
  zvm_bindkey viins 'jk' zvm_exit_insert_mode # jk also leaves insert mode
  eval "$(fzf --zsh)"
  bindkey '^p' history-substring-search-up
  bindkey '^n' history-substring-search-down
  bindkey '^[[A' history-substring-search-up
  bindkey '^[[B' history-substring-search-down
  bindkey '^[w' kill-region
}

# --- Aliases
alias ls='lsd'
alias ll='ls -lAh'
alias vim='nvim'
alias vi='nvim'
alias c='command clear && fastfetch'
alias md='mkdir -p'
alias ip='ip --color'
alias ...='cd ../..'

# --- Shell integrations
eval "$(zoxide init --cmd cd zsh)"
eval "$(direnv hook zsh)"
eval "$(starship init zsh)"

c
