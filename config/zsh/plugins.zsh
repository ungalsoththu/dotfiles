# ~/.config/dotfiles/zsh/plugins.zsh
# Zsh plugin configurations
# Source this file from your .zshrc

# ============================================
# Zsh Built-in Features
# ============================================

# Enable approximate completion
zstyle ':completion:*' completer _expand _complete _correct _approximate

# Show descriptions for completion options
zstyle ':completion:*' verbose yes

# Group completion by category
zstyle ':completion:*' group-name ''

# Show completion menu for more than 2 options
zstyle ':completion:*' menu select=2

# Use caching for completion
zstyle ':completion:*' use-cache on
zstyle ':completion:*' cache-path "$HOME/.zcompcache"

# Ignore completion functions for commands we don't have
zstyle ':completion:*:functions' ignored-patterns '_*'

# ============================================
# Directory Navigation
# ============================================

# Jump to recently visited directories
setopt AUTO_PUSHD
setopt PUSHD_SILENT
setopt PUSHD_TO_HOME

# Keep duplicate directories in stack
setopt PUSHD_IGNORE_DUPS

# ============================================
# Correction
# ============================================

# Enable command correction
setopt CORRECT

# Enable argument correction
setopt CORRECT_ALL

# ============================================
# History
# ============================================

# Append to history file immediately
setopt INC_APPEND_HISTORY

# Share history between sessions
setopt SHARE_HISTORY

# Don't record duplicate commands
setopt HIST_IGNORE_DUPS

# Don't record commands starting with space
setopt HIST_IGNORE_SPACE

# Remove superfluous blanks
setopt HIST_REDUCE_BLANKS

# ============================================
# Completion Styles
# ============================================

# Colors for completion
zstyle ':completion:*:default' list-colors ${(s.:.)LS_COLORS}

# Separate sections with a line
zstyle ':completion:*' separate-sections 'yes'

# Show descriptions for options
zstyle ':completion:*:options' description 'yes'
zstyle ':completion:*:options' auto-description '%d'

# Format of group headers
zstyle ':completion:*' format '%B%d%b'
zstyle ':completion:*:descriptions' format '%B%d%b'
zstyle ':completion:*:warnings' format '%BNo matches for:%b %d'
zstyle ':completion:*:corrections' format '%B%d (errors: %e)%b'

# ============================================
# SSH Host Completion
# ============================================

# Complete hosts from SSH config and known_hosts
zstyle ':completion:*:(ssh|scp|sftp):*' hosts ${${${${(f)"$(cat {/etc/ssh_,~/.ssh/known_}hosts(|2)(#N)"}//[# ]*}//\]:[0-9]*/ }//,/ }//\[/ }

# ============================================
# Fuzzy Matching
# ============================================

# Enable fuzzy completion
zstyle ':completion:*' matcher-list '' \
  'm:{a-z}={A-Za-z}' \
  'r:|[._-]=* r:|=* l:|=*'

# ============================================
# Kill Completion
# ============================================

# Show process list when completing kill
zstyle ':completion:*:*:kill:*' menu yes select
zstyle ':completion:*:*:kill:*' force-list always
zstyle ':completion:*:*:kill:*:processes' command 'ps -u $USER -o pid,%P,tty,cmd'

# ============================================
# Manual Completion
# ============================================

# When completing manual page, show description
zstyle ':completion:*:manuals' separate-sections true
zstyle ':completion:*:manuals.*' insert-sections true

# ============================================
# Helpful Aliases for Directories
# ============================================

# - makes cd behave like pushd
# setopt AUTO_PUSHD

# ============================================
# Optional: Third-party Plugins
# ============================================

# Note: The following sections are commented out by default.
# Uncomment and install the respective plugins if desired.

# ---------------------------------
# Zsh Syntax Highlighting
# ---------------------------------
# Install: git clone https://github.com/zsh-users/zsh-syntax-highlighting.git ~/.zsh/zsh-syntax-highlighting
# Usage: source ~/.zsh/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
#
if [ -f ~/.zsh/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]; then
    source ~/.zsh/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
fi

# ---------------------------------
# Zsh Autosuggestions
# ---------------------------------
# Install: git clone https://github.com/zsh-users/zsh-autosuggestions ~/.zsh/zsh-autosuggestions
# Usage: source ~/.zsh/zsh-autosuggestions/zsh-autosuggestions.zsh
#
if [ -f ~/.zsh/zsh-autosuggestions/zsh-autosuggestions.zsh ]; then
    source ~/.zsh/zsh-autosuggestions/zsh-autosuggestions.zsh
    # Set the color for suggestions
    ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=#808080'
fi

# ---------------------------------
# FZF (Fuzzy Finder)
# ---------------------------------
# Install: git clone --depth 1 https://github.com/junegunn/fzf.git ~/.fzf && ~/.fzf/install
# Usage: Will be automatically sourced in .zshrc if installed
#
if [ -f ~/.fzf.zsh ]; then
    source ~/.fzf.zsh
fi

# ============================================
# Key Bindings for Search
# ============================================

# Use Ctrl+R for reverse history search
# (This is the default, but can be enhanced with plugins)

# ============================================
# Custom Widgets
# ============================================

# Create directory and cd into it
# Usage: mkdirp <directory>
mkdirp() {
    mkdir -p "$@" && cd "${@: -1}"
}

zle -N mkdirp
bindkey '^B' mkdirp  # Ctrl+B to mkdir and cd

# ============================================
# Performance Optimization
# ============================================

# Use a separate file for completion dump to speed up startup
zstyle ':completion:*' use-cache yes
zstyle ':completion:*' cache-path "$HOME/.zcompcache"

# Disable compinit verification (speed up, less secure)
# zstyle ':completion:*' accept-exact '*(N)'
# zstyle ':completion:*' rehash true
