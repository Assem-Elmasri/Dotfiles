#!/usr/bin/env zsh
# ~/.zshrc — Daily Driver Shell
# zinit + fzf + eza + zoxide + starship
#
# REQUIREMENTS:
#   - zsh, git, curl (for the initial zinit/binary bootstrap)
#   - A Nerd Font in your terminal emulator (e.g. "JetBrainsMono Nerd Font",
#     "MesloLGS NF", "FiraCode Nerd Font") — without it, icons render as
#     boxes/question marks.
#
# First launch will take a few seconds (zinit clones itself + pulls the
# fzf/eza/zoxide/starship binaries). Every launch after that is instant.

### ------------------------------------------------------------------------
### Core shell options
### ------------------------------------------------------------------------
setopt AUTO_CD              # type a dir name to cd into it
setopt AUTO_PUSHD           # cd pushes to the dir stack
setopt PUSHD_IGNORE_DUPS
setopt EXTENDED_GLOB        # needed for the compinit cache check below
setopt INTERACTIVE_COMMENTS # allow # comments on the command line
setopt NO_BEEP
setopt GLOB_DOTS

# History
HISTFILE="${HOME}/.zsh_history"
HISTSIZE=50000
SAVEHIST=50000
setopt SHARE_HISTORY
setopt APPEND_HISTORY
setopt INC_APPEND_HISTORY
setopt HIST_IGNORE_DUPS
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_IGNORE_SPACE
setopt HIST_FIND_NO_DUPS
setopt HIST_REDUCE_BLANKS
setopt HIST_VERIFY

WORDCHARS=${WORDCHARS//[\/.]}   # make ctrl+w stop at / and .

### ------------------------------------------------------------------------
### Tokyo Night palette — shared by fzf, autosuggestions, syntax highlighting,
### and eza so the whole terminal (not just the prompt) matches
### ------------------------------------------------------------------------
typeset -gA TOKYO_NIGHT=(
  bg            "#1a1b26"
  bg_dark       "#16161e"
  bg_highlight  "#292e42"
  fg            "#c0caf5"
  comment       "#565f89"
  blue0         "#3d59a1"
  blue          "#7aa2f7"
  cyan          "#7dcfff"
  purple        "#9d7cd8"
  magenta       "#bb9af7"
  green         "#9ece6a"
  yellow        "#e0af68"
  orange        "#ff9e64"
  red           "#f7768e"
)

# zsh-autosuggestions ghost-text color (read once when the plugin starts)
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE="fg=${TOKYO_NIGHT[comment]}"

### ------------------------------------------------------------------------
### Zinit bootstrap
### ------------------------------------------------------------------------
ZINIT_HOME="${XDG_DATA_HOME:-${HOME}/.local/share}/zinit/zinit.git"
if [[ ! -d "$ZINIT_HOME" ]]; then
  mkdir -p "$(dirname "$ZINIT_HOME")"
  git clone --depth=1 https://github.com/zdharma-continuum/zinit.git "$ZINIT_HOME"
fi
source "${ZINIT_HOME}/zinit.zsh"

### ------------------------------------------------------------------------
### Completions (must load zsh-completions BEFORE compinit, and compinit
### BEFORE fzf-tab)
### ------------------------------------------------------------------------
zinit light zsh-users/zsh-completions

autoload -Uz compinit
# Only run the (slower) security check once a day; use the cache otherwise
zcompdump="${ZDOTDIR:-$HOME}/.zcompdump"
if [[ -n "$zcompdump"(#qN.mh+24) ]]; then
  compinit -d "$zcompdump"
else
  compinit -C -d "$zcompdump"
fi

# fzf-tab: replaces the default completion menu with an fzf popup.
# Must load after compinit, and before autosuggestions/syntax-highlighting.
zinit light Aloxaf/fzf-tab

### ------------------------------------------------------------------------
### Turbo-loaded plugins (deferred until after first prompt = zero startup lag)
### ------------------------------------------------------------------------
zinit wait lucid depth'1' for \
  zsh-users/zsh-autosuggestions \
  hlissner/zsh-autopair \
  zsh-users/zsh-history-substring-search \
  MichaelAquilina/zsh-you-should-use

# Handy Oh-My-Zsh snippets (git aliases, sudo-esc-esc, extract, etc.)
zinit wait lucid for \
  OMZP::git \
  OMZP::sudo \
  OMZP::extract \
  OMZP::command-not-found

# Syntax highlighting must be loaded LAST among widget-wrapping plugins.
# Colors are applied via atload since the plugin sets its own defaults on load.
zinit ice wait lucid depth'1' atload'
  FAST_HIGHLIGHT_STYLES[command]="fg=#9ece6a"
  FAST_HIGHLIGHT_STYLES[alias]="fg=#7aa2f7"
  FAST_HIGHLIGHT_STYLES[builtin]="fg=#7aa2f7"
  FAST_HIGHLIGHT_STYLES[function]="fg=#7aa2f7"
  FAST_HIGHLIGHT_STYLES[reserved-word]="fg=#bb9af7"
  FAST_HIGHLIGHT_STYLES[precommand]="fg=#9ece6a,italic"
  FAST_HIGHLIGHT_STYLES[commandseparator]="fg=#f7768e"
  FAST_HIGHLIGHT_STYLES[path]="fg=#7dcfff,underline"
  FAST_HIGHLIGHT_STYLES[globbing]="fg=#e0af68"
  FAST_HIGHLIGHT_STYLES[history-expansion]="fg=#ff9e64"
  FAST_HIGHLIGHT_STYLES[single-hyphen-option]="fg=#e0af68"
  FAST_HIGHLIGHT_STYLES[double-hyphen-option]="fg=#e0af68"
  FAST_HIGHLIGHT_STYLES[back-quoted-argument]="fg=#bb9af7"
  FAST_HIGHLIGHT_STYLES[single-quoted-argument]="fg=#9ece6a"
  FAST_HIGHLIGHT_STYLES[double-quoted-argument]="fg=#9ece6a"
  FAST_HIGHLIGHT_STYLES[dollar-quoted-argument]="fg=#9ece6a"
  FAST_HIGHLIGHT_STYLES[back-double-quoted-argument]="fg=#bb9af7"
  FAST_HIGHLIGHT_STYLES[assign]="fg=#c0caf5"
  FAST_HIGHLIGHT_STYLES[variable]="fg=#bb9af7"
  FAST_HIGHLIGHT_STYLES[unknown-token]="fg=#f7768e,bold"
'
zinit light zdharma-continuum/fast-syntax-highlighting

### ------------------------------------------------------------------------
### Binary tools, fetched & managed by zinit as prebuilt releases (fast: no
### compilation, no package manager needed, no shell-startup overhead)
### ------------------------------------------------------------------------

# fzf (binary only — key-bindings/completion sourced via `fzf --zsh` below)
zinit ice from"gh-r" as"program"
zinit light junegunn/fzf

# eza — modern ls replacement
zinit ice from"gh-r" as"program"
zinit light eza-community/eza

# zoxide — smarter cd
zinit ice from"gh-r" as"program"
zinit light ajeetdsouza/zoxide

# starship — the prompt (config lives in ~/.config/starship.toml)
zinit ice from"gh-r" as"program"
zinit light starship/starship

### ------------------------------------------------------------------------
### fzf integration
### ------------------------------------------------------------------------
if (( ${+commands[fzf]} )); then
  source <(fzf --zsh)

  export FZF_DEFAULT_OPTS="
    --height=60% --layout=reverse --border=rounded --margin=1 --padding=1
    --preview-window=right:60%:wrap
    --color=fg:#c0caf5,bg:#1a1b26,hl:#f7768e
    --color=fg+:#c0caf5,bg+:#292e42,hl+:#ff9e64
    --color=info:#7dcfff,prompt:#7aa2f7,pointer:#bb9af7
    --color=marker:#9ece6a,spinner:#bb9af7,header:#9d7cd8
    --color=border:#3d59a1,label:#c0caf5,gutter:#1a1b26
  "

  if (( ${+commands[fd]} )); then
    export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow --exclude .git'
    export FZF_ALT_C_COMMAND='fd --type d --hidden --follow --exclude .git'
  fi

  if (( ${+commands[eza]} )); then
    export FZF_CTRL_T_OPTS="--preview 'eza --tree --icons=auto --color=always {} 2>/dev/null | head -200'"
    export FZF_ALT_C_OPTS="--preview 'eza --tree --icons=auto --color=always {} 2>/dev/null | head -200'"
  fi
fi

# fzf-tab styling
zstyle ':completion:*' menu no                                  # required by fzf-tab
zstyle ':completion:*:descriptions' format '[%d]'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*:git-checkout:*' sort false
zstyle ':fzf-tab:*' fzf-flags '--color=header:italic:underline' '--height=50%'
zstyle ':fzf-tab:*' switch-group ',' '.'
if (( ${+commands[eza]} )); then
  zstyle ':fzf-tab:complete:cd:*' fzf-preview 'eza -1 --icons=auto --color=always $realpath'
  zstyle ':fzf-tab:complete:__zoxide_z:*' fzf-preview 'eza -1 --icons=auto --color=always $realpath'
fi

### ------------------------------------------------------------------------
### eza (ls replacement)
### ------------------------------------------------------------------------
if (( ${+commands[eza]} )); then
  # Tokyo Night truecolor overrides: directories, symlinks, executables
  export EZA_COLORS="di=38;2;122;162;247:ln=38;2;125;207;255:ex=38;2;158;206;106:*.md=38;2;224;175;104"
  alias ls='eza --icons=auto --group-directories-first'
  alias l='eza --icons=auto --group-directories-first'
  alias ll='eza -l --icons=auto --group-directories-first --git --header'
  alias la='eza -la --icons=auto --group-directories-first --git --header'
  alias lt='eza --tree --icons=auto --group-directories-first --level=2'
  alias lta='eza --tree --icons=auto --group-directories-first --level=2 -a'
fi

### ------------------------------------------------------------------------
### zoxide (smarter cd)
### ------------------------------------------------------------------------
if (( ${+commands[zoxide]} )); then
  eval "$(zoxide init zsh)"
  alias cd='z'      # use `\cd` if you ever need the real builtin
  alias cdi='zi'     # interactive zoxide picker (uses fzf)
fi

### ------------------------------------------------------------------------
### Starship prompt
### ------------------------------------------------------------------------
export STARSHIP_CONFIG="${HOME}/.config/starship.toml"
if (( ${+commands[starship]} )); then
  eval "$(starship init zsh)"
else
  # Fallback prompt if the starship binary failed to download for any reason
  PROMPT='%F{cyan}%~%f %(?.%F{green}❯%f.%F{red}❯%f) '
fi

### ------------------------------------------------------------------------
### Quality-of-life aliases & keybindings
### ------------------------------------------------------------------------
alias grep='grep --color=auto'
alias cp='cp -i'
alias mv='mv -i'
alias rm='rm -i'
alias mkdir='mkdir -p'
alias reload='exec zsh'
alias zshconfig='${EDITOR:-nano} ~/.zshrc'

YSU_MESSAGE_POSITION="after"   # zsh-you-should-use: nudge to use your aliases

bindkey -e   # emacs-style keybindings (use `bindkey -v` instead for vim mode)

# history-substring-search
bindkey '^[[A' history-substring-search-up
bindkey '^[[B' history-substring-search-down
bindkey '^P'   history-substring-search-up
bindkey '^N'   history-substring-search-down

# word / line navigation
bindkey '^[[1;5C' forward-word     # ctrl+right
bindkey '^[[1;5D' backward-word    # ctrl+left
bindkey '^[[3~'   delete-char      # Delete key
bindkey '^[[H'    beginning-of-line
bindkey '^[[F'    end-of-line

### ------------------------------------------------------------------------
### Done. Run `zinit self-update && zinit update --all` occasionally
### to keep everything current.
### ------------------------------------------------------------------------
