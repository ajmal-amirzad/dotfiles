# history configuration
HISTFILE="$HOME/.zsh_history"
HISTSIZE=50000
SAVEHIST=50000

# enable history
setopt APPEND_HISTORY
setopt INC_APPEND_HISTORY
setopt SHARE_HISTORY

# improve history behavior
setopt HIST_IGNORE_DUPS
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_REDUCE_BLANKS
setopt HIST_IGNORE_SPACE

# vim style
set -o vi

# case insensitive globbing
setopt NO_CASE_GLOB

# directory navigation
setopt AUTO_CD
setopt AUTO_PUSHD
setopt PUSHD_IGNORE_DUPS
setopt PUSHD_SILENT

# zinit
source /opt/homebrew/opt/zinit/zinit.zsh

# command autosuggestions
ZSH_AUTOSUGGEST_STRATEGY=(history completion)
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE="fg=#808080"

zinit light zsh-users/zsh-autosuggestions

# system clipboard integration
zinit light kutsan/zsh-system-clipboard

# alias suggestions
zinit light MichaelAquilina/zsh-you-should-use

# Oh My Zsh plugins (loaded individually, without OMZ framework)
zinit snippet OMZP::git
zinit snippet OMZP::aliases
zinit snippet OMZP::kubectl
zinit snippet OMZP::mvn
zinit snippet OMZP::gradle
zinit snippet OMZP::golang
zinit snippet OMZP::dotnet
zinit snippet OMZP::helm
zinit snippet OMZP::npm
zinit snippet OMZP::sdk
zinit snippet OMZP::docker
zinit snippet OMZP::docker-compose
zinit snippet OMZP::fzf
zinit snippet OMZP::gcloud
zinit snippet OMZP::minikube
zinit snippet OMZP::pip
zinit snippet OMZP::pipenv
zinit snippet OMZP::uv
zinit snippet OMZP::uv-env

# completion
autoload -Uz compinit
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' # case insensitive completion
zstyle ':completion:*' menu select # interactive completion
compinit

export EDITOR="nvim"
export VISUAL="nvim"
export GOPATH="$HOME/go"
export DOTNET_ROOT="$(brew --prefix dotnet)/libexec"
export DOTNET_ROOT_ARM64="$DOTNET_ROOT"

# makes the path array unique
typeset -U path
path=(
    "/Applications/Visual Studio Code.app/Contents/Resources/app/bin"
    "$HOME/.local/bin"
    "$HOME/.dotnet/tools"
    "$GOPATH/bin"
    "$(brew --prefix python)/bin"
    $path
)

alias vim="nvim"

export SDKMAN_DIR=$(brew --prefix sdkman-cli)/libexec

[[ -s "${SDKMAN_DIR}/bin/sdkman-init.sh" ]] && source "${SDKMAN_DIR}/bin/sdkman-init.sh"

# starship
eval "$(starship init zsh)"

# use zoxide, bat and eza in interactive shell, tmux, and neovim
_setup_interactive_tools() {
  if [[ -o interactive && -t 0 ]] && [[ -n "$NVIM" || -n "$TMUX" || "$TERM_PROGRAM" =~ ^(Apple_Terminal|iTerm\.app|WarpTerminal|ghostty|WezTerm|Alacritty|tmux)$ ]]; then
    # zoxide
    eval "$(zoxide init zsh --cmd cd)"

    # eza
    if (( $+commands[eza] )); then
      alias ls="eza --header --icons --group-directories-first --hyperlink"
      alias ll="eza -lh --icons --git --group-directories-first --hyperlink"
      alias la="eza -lah --icons --git --group-directories-first --hyperlink"
      alias lt="eza --tree --level=2 --icons --group-directories-first --hyperlink"
    fi

    # bat
    if (( $+commands[bat] )); then
      export BAT_THEME="Dracula"
      alias cat="bat --paging=never"
      alias catp="bat" # full pager mode with line numbers & header

      # colorize man pages with bat
      export MANPAGER="sh -c 'col -bx | bat -l man -p'"
      export MANROFFOPT="-c"
    fi

    # fzf - use eza + bat as preview
    if (( $+commands[fzf] )); then
      source <(fzf --zsh)

      local fzf_preview='[ -d {} ] && eza --tree --level=2 --color=always --icons {} || bat --color=always --style=numbers --line-range=:500 {}'
      export FZF_DEFAULT_OPTS="--preview '$fzf_preview' --preview-window=right:50%:wrap"
      export FZF_CTRL_T_OPTS="--preview '$fzf_preview'"
      export FZF_ALT_C_OPTS="--preview 'eza --tree --level=2 --color=always --icons {}'"
      export _ZO_FZF_OPTS="$FZF_DEFAULT_OPTS --preview 'eza --tree --level=2 --color=always --icons {2..}'"
    fi

  else
      eval "$(zoxide init zsh --cmd cdi)"
  fi

}

zinit ice wait"0" lucid atload"_setup_interactive_tools"
zinit light zdharma-continuum/null

# syntax highlighting - keep last
zinit light zsh-users/zsh-syntax-highlighting
