# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# Load auto-completions
autoload -Uz compinit && compinit

export PATH="$HOME/.cargo/bin:$HOME/.rbenv/shims:$HOME/.rbenv/bin:$HOME/.nvm/versions/node/v22.14.0/bin:$HOME/.local/share/zinit/polaris/bin:$HOME/.local/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:/usr/games:/usr/local/games:/snap/bin:/opt/puppet-editor-services:/opt/puppetlabs/bin:$HOME/.local/share/bob/nvim-bin:/opt/jig/"

# Langue d'affichage : français
export LANG=fr_FR.UTF-8

# Forcer un encodage sûr pour Beaker/Puppet et autres outils
export LC_ALL=C.UTF-8


ZINIT_HOME="${XDG_DATA_HOME:-$HOME/.local/share}/zinit/zinit.git"

if [[ ! -d "$ZINIT_HOME" ]]; then
  mkdir -p "$(dirname $ZINIT_HOME)"
  git clone https://github.com/zdharma-continuum/zinit.git "$ZINIT_HOME"
fi

source "${ZINIT_HOME}/zinit.zsh"

zinit ice depth=1; zinit light romkatv/powerlevel10k

# Plugins
zinit light zsh-users/zsh-syntax-highlighting
zinit light zsh-users/zsh-completions
zinit light zsh-users/zsh-autosuggestions
zinit light Aloxaf/fzf-tab

# Add in snippets
zinit snippet OMZP::git
zinit snippet OMZP::sudo
zinit snippet OMZP::command-not-found

zinit cdreplay -q

# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

# Keybindings
bindkey -e
bindkey '^Y' autosuggest-accept
bindkey '^p' history-search-backward
bindkey '^n' history-search-forward

# Ctrl + arrows
bindkey "\e[1;5D" backward-word          # Ctrl + Left
bindkey "\e[1;5C" forward-word           # Ctrl + Right
bindkey "\e[1;5A" up-line-or-history     # Ctrl + Up
bindkey "\e[1;5B" down-line-or-history   # Ctrl + Down

# Alt + arrows
bindkey "\e[1;3D" backward-word          # Alt + Left
bindkey "\e[1;3C" forward-word           # Alt + Right

# Suppr and Ctrl + Suppr
bindkey "^[[3~" delete-char              # Suppr
bindkey "^[[3;5~" kill-word              # Ctrl + Suppr

# Ctrl + Backspace
bindkey "^H" backward-kill-word

# Home / End
bindkey "^[[H" beginning-of-line
bindkey "^[[F" end-of-line

# Ctrl + Home / End
bindkey "^[[1;5H" beginning-of-line
bindkey "^[[1;5F" end-of-line

# History configuration
HISTSIZE=5000
HISTFILE=~/.zsh_history
SAVEHIST=$HISTSIZE
HISTDUP=erase
setopt appendhistory
setopt sharehistory
setopt hist_ignore_space
setopt hist_ignore_all_dups
setopt hist_save_no_dups
setopt hist_ignore_dups
setopt hist_find_no_dups

# Completions styling
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*' menu no
zstyle ':fzf-tab:complete:cd:*' fzf-preview 'ls --color $realpath'

# Aliases
alias vi="nvim"
alias vim="nvim"

alias ls='eza --icons --color=always'
alias ll='eza --icons --color=always -l'
alias la='eza --icons --color=always -a'
alias lla='eza --icons --color=always -la'
alias lt='eza --icons --color=always -a --tree --level=1'

alias grep='grep --color=always'

alias cbonsai='cbonsai -l -i -w 1'

# alias plane='cd ~/Documents/Dev/Plane/plane-selfhost; ./setup.sh'

## Setup bat (better than cat)
export BAT_THEME="base16"
alias bat='bat --paging=never'

alias reload="exec zsh"
# alias rgba="asusctl aura-power keyboard -a"
# alias rgbo="asusctl aura-power keyboard -s"


# Shell integrations
source <(fzf --zsh)
eval "$(zoxide init --cmd cd zsh)"

# if I work with ruby for Puppet modules
eval "$(rbenv init -)"

# install node js
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion

# pokemon-colorscripts --no-title -s -r

export DOCKER_HOST=unix://$XDG_RUNTIME_DIR/docker.sock

# bun completions
[ -s "/home/echallias/.bun/_bun" ] && source "/home/echallias/.bun/_bun"

# bun
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"

source <(COMPLETE=zsh /home/echallias/.cargo/bin/adk completions zsh)

genpwd() { LC_ALL=C tr -dc 'A-Za-z0-9!@#$%^&*()-_=+[]{}|;:,.<>?' </dev/urandom | head -c "${1:-20}" && echo; }
