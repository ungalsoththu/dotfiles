# ~/.config/dotfiles/bash/paths.sh
# PATH modifications for development tools
# Source this file from your shell configuration

# ============================================
# Standard PATH Additions
# ============================================

# User bin directory
if [ -d "$HOME/bin" ]; then
    export PATH="$HOME/bin:$PATH"
fi

# Local bin directory (common for user-installed tools)
if [ -d "$HOME/.local/bin" ]; then
    export PATH="$HOME/.local/bin:$PATH"
fi

# Dotfiles bin directory (for custom scripts)
if [ -d "$DOTFILES_ROOT/bin" ]; then
    export PATH="$DOTFILES_ROOT/bin:$PATH"
fi

# Scripts directory
if [ -d "$DOTFILES_ROOT/scripts" ]; then
    export PATH="$DOTFILES_ROOT/scripts:$PATH"
fi

# ============================================
# Development Tool Paths
# ============================================

# Cargo (Rust)
if [ -d "$HOME/.cargo/bin" ]; then
    export PATH="$HOME/.cargo/bin:$PATH"
fi

# Go
if [ -d "$HOME/go/bin" ]; then
    export PATH="$HOME/go/bin:$PATH"
fi

# Yarn global
if command -v yarn &>/dev/null; then
    yarn_bin=$(yarn global bin 2>/dev/null)
    if [ -d "$yarn_bin" ]; then
        export PATH="$yarn_bin:$PATH"
    fi
fi

# PHP Composer
if [ -d "$HOME/.composer/vendor/bin" ]; then
    export PATH="$HOME/.composer/vendor/bin:$PATH"
fi

# ============================================
# Platform-Specific Paths
# ============================================

# Linux
if [ "$(uname -s)" = "Linux" ]; then
    # Snap
    if [ -d "/snap/bin" ]; then
        export PATH="/snap/bin:$PATH"
    fi

    # Flatpak
    if [ -d "$HOME/.local/share/flatpak/exports/bin" ]; then
        export PATH="$HOME/.local/share/flatpak/exports/bin:$PATH"
    fi
fi

# ============================================
# Codespaces-Specific Paths
# ============================================

if [ "$IS_CODESPACES" = true ]; then
    # GitHub CLI is already in PATH in Codespaces
    # Any Codespaces-specific paths can be added here
    :
fi

# ============================================
# Path Display Helper
# ============================================

# Function to display PATH in readable format
show_path() {
    echo "$PATH" | tr -s ':' '\n' | nl
}

# ============================================
# cdpath (for cd with shortcuts)
# ============================================

# Add common project directories to CDPATH
if [ -d "$HOME/projects" ]; then
    export CDPATH="$CDPATH:$HOME/projects"
fi

if [ -d "$HOME/workspace" ]; then
    export CDPATH="$CDPATH:$HOME/workspace"
fi

if [ -d "$HOME/work" ]; then
    export CDPATH="$CDPATH:$HOME/work"
fi

if [ -d "$HOME/code" ]; then
    export CDPATH="$CDPATH:$HOME/code"
fi

# ============================================
# MANPATH (manual pages)
# ============================================

# Add local man pages
if [ -d "$HOME/.local/share/man" ]; then
    export MANPATH="$HOME/.local/share/man:$MANPATH"
fi

if [ -d "$HOME/share/man" ]; then
    export MANPATH="$HOME/share/man:$MANPATH"
fi

# ============================================
# Library Paths
# ============================================

# PKG_CONFIG_PATH
if [ -d "$HOME/.local/lib/pkgconfig" ]; then
    export PKG_CONFIG_PATH="$HOME/.local/lib/pkgconfig:$PKG_CONFIG_PATH"
fi

# LD_LIBRARY_PATH (Linux)
if [ "$(uname -s)" = "Linux" ] && [ -d "$HOME/.local/lib" ]; then
    export LD_LIBRARY_PATH="$HOME/.local/lib:$LD_LIBRARY_PATH"
fi

# ============================================
# Python / Pyenv
# ============================================

# Pyenv
if [ -d "$HOME/.pyenv" ]; then
    export PYENV_ROOT="$HOME/.pyenv"
    export PATH="$PYENV_ROOT/bin:$PATH"

    # Initialize pyenv if available
    if command -v pyenv &>/dev/null; then
        eval "$(pyenv init --path)"
        eval "$(pyenv init -)"
    fi
fi

# ============================================
# Node / Nvm
# ============================================

# Nvm (Node Version Manager)
# Note: Nvm is sourced separately to avoid performance issues
# This is just a placeholder - actual nvm loading should be in .bashrc
export NVM_DIR="${NVM_DIR:-$HOME/.nvm}"
