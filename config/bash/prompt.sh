# ~/.config/dotfiles/bash/prompt.sh
# Custom shell prompt with git branch and Codespaces indicator
# Source this file from your shell configuration

# Mark that prompt has been customized
export PROMPT_CUSTOMIZED=true

# ============================================
# Color Definitions
# ============================================

# Regular colors
COLOR_RESET='\[\033[0m\]'
COLOR_BLACK='\[\033[0;30m\]'
COLOR_RED='\[\033[0;31m\]'
COLOR_GREEN='\[\033[0;32m\]'
COLOR_YELLOW='\[\033[0;33m\]'
COLOR_BLUE='\[\033[0;34m\]'
COLOR_PURPLE='\[\033[0;35m\]'
COLOR_CYAN='\[\033[0;36m\]'
COLOR_WHITE='\[\033[0;37m\]'

# Bold colors
COLOR_BOLD_RED='\[\033[1;31m\]'
COLOR_BOLD_GREEN='\[\033[1;32m\]'
COLOR_BOLD_YELLOW='\[\033[1;33m\]'
COLOR_BOLD_BLUE='\[\033[1;34m\]'
COLOR_BOLD_PURPLE='\[\033[1;35m\]'
COLOR_BOLD_CYAN='\[\033[1;36m\]'

# ============================================
# Git Prompt Functions
# ============================================

# Get current git branch
parse_git_branch() {
    git branch 2>/dev/null | sed -e '/^[^*]/d' -e 's/* \(.*\)/\1/'
}

# Get git status (dirty/clean)
parse_git_status() {
    local status
    status=$(git status --porcelain 2>/dev/null)

    if [ -z "$status" ]; then
        echo ""  # Clean
    else
        echo "*"  # Dirty
    fi
}

# ============================================
# Environment Indicators
# ============================================

# Codespaces indicator
codespaces_indicator() {
    if [ "$IS_CODESPACES" = true ]; then
        echo "${COLOR_BOLD_GREEN}[CS]${COLOR_RESET} "
    fi
}

# Virtual environment indicator (Python)
venv_indicator() {
    if [ -n "$VIRTUAL_ENV" ]; then
        local venv_name
        venv_name=$(basename "$VIRTUAL_ENV")
        echo "${COLOR_CYAN}(${venv_name})${COLOR_RESET} "
    fi
}

# Node version indicator
node_indicator() {
    if command -v node &>/dev/null; then
        local node_version
        node_version=$(node -v 2>/dev/null)
        if [ -n "$node_version" ]; then
            echo "${COLOR_GREEN}${node_version}${COLOR_RESET} "
        fi
    fi
}

# ============================================
# Build Prompts
# ============================================

# Main prompt builder
build_prompt() {
    local git_branch
    local git_status

    git_branch=$(parse_git_branch)
    git_status=$(parse_git_status)

    local prompt=""

    # Codespaces indicator
    prompt+="$(codespaces_indicator)"

    # User and host (skip if in Codespaces to keep it clean)
    if [ "$IS_CODESPACES" != true ]; then
        if [ "$EUID" -eq 0 ]; then
            prompt+="${COLOR_BOLD_RED}\u${COLOR_RESET}"
        else
            prompt+="${COLOR_GREEN}\u${COLOR_RESET}"
        fi
        prompt+="@"
        prompt+="${COLOR_BLUE}\h${COLOR_RESET}:"
    fi

    # Current directory
    prompt+="${COLOR_BLUE}\w${COLOR_RESET}"

    # Git branch and status
    if [ -n "$git_branch" ]; then
        if [ -n "$git_status" ]; then
            prompt+="${COLOR_YELLOW}(${git_branch}*)${COLOR_RESET}"
        else
            prompt+="${COLOR_GREEN}(${git_branch})${COLOR_RESET}"
        fi
    fi

    # Prompt end
    if [ "$EUID" -eq 0 ]; then
        prompt+="${COLOR_BOLD_RED}#${COLOR_RESET} "
    else
        prompt+="${COLOR_GREEN}\$${COLOR_RESET} "
    fi

    echo -e "$prompt"
}

# ============================================
# Set Prompts
# ============================================

# Bash prompt
if [ -n "$BASH_VERSION" ] && [ "$PS1" != "" ]; then
    # Use dynamic prompt for bash
    PS1='$(build_prompt)'

    # Continuation prompt
    PS2="${COLOR_YELLOW}>${COLOR_RESET} "

    # Debug prompt
    PS4="${COLOR_BOLD_YELLOW}+${COLOR_RESET} "
fi

# Zsh prompt (set via PROMPT variable)
if [ -n "$ZSH_VERSION" ]; then
    # Set vcs_info format
    zstyle ':vcs_info:*' formats ' %F{green}(%b)%f'
    zstyle ':vcs_info:*' actionformats ' %F{yellow}(%b|%a)%f'

    # Main prompt
    if [ "$IS_CODESPACES" = true ]; then
        PROMPT='%F{green}[CS]%f %F{blue}%~%f${vcs_info_msg_0_} %# '
    else
        PROMPT='%F{green}%n@%m%f:%F{blue}%~%f${vcs_info_msg_0_} %# '
    fi

    # Right prompt (optional - shows time)
    # RPROMPT='%F{yellow}%D{%H:%M}%f'
fi

# ============================================
# Window Title
# ============================================

case "$TERM" in
    xterm*|rxvt*|screen*|tmux*)
        # Update window title with current directory
        if [ -n "$BASH_VERSION" ]; then
            PROMPT_COMMAND="${PROMPT_COMMAND:+$PROMPT_COMMAND; }"'echo -ne "\033]0;${PWD/#$HOME/~}\007"'
        elif [ -n "$ZSH_VERSION" ]; then
            precmd() { echo -ne "\033]0;${PWD/#$HOME/~}\007" }
        fi
        ;;
esac
