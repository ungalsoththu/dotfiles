# ~/.config/dotfiles/bash/functions.sh
# Useful shell functions
# Source this file from your shell configuration

# ============================================
# AI CLI Functions
# ============================================

# AI-assisted command explanation
ai_explain() {
    if [ -z "$1" ]; then
        echo "Usage: ai_explain <command>"
        echo "Example: ai_explain ls -la"
        return 1
    fi

    if command -v claude-code &>/dev/null; then
        claude-code --ask "Explain this shell command: $*"
    elif command -v ai-cli &>/dev/null; then
        ai-cli --ask "Explain this shell command: $*"
    else
        echo "No AI CLI tool available. Please install Claude Code."
        return 1
    fi
}

# AI-assisted git commit
gai() {
    # Stage all changes
    git add -A

    # Get commit message from AI if available
    if command -v claude-code &>/dev/null; then
        echo "Generating commit message with AI..."
        local diff_output
        diff_output=$(git diff --cached)

        if [ -z "$diff_output" ]; then
            echo "No changes to commit."
            return 1
        fi

        local msg
        msg=$(claude-code --ask "Generate a concise git commit message for these changes (output ONLY the message, no explanation):" <<< "$diff_output" 2>/dev/null | head -1)

        # Use AI message if it looks valid, otherwise prompt user
        if [ -n "$msg" ] && [ "$msg" != "" ]; then
            git commit -m "$msg"
        else
            echo "Failed to generate AI message. Enter commit message manually:"
            git commit
        fi
    else
        # Fallback to normal commit
        git commit
    fi
}

# Detect available AI CLI tools
ai_detect() {
    local tools=()
    command -v claude-code &>/dev/null && tools+=("claude-code")
    command -v aider &>/dev/null && tools+=("aider")
    command -v gpt-cli &>/dev/null && tools+=("gpt-cli")
    command -v ai-cli &>/dev/null && tools+=("ai-cli")

    if [ ${#tools[@]} -eq 0 ]; then
        echo "No AI CLI tools found"
        return 1
    fi

    printf '%s\n' "${tools[@]}"
}

# Get the best available AI tool
ai_best() {
    if command -v claude-code &>/dev/null; then
        echo "claude-code"
    elif command -v aider &>/dev/null; then
        echo "aider"
    elif command -v gpt-cli &>/dev/null; then
        echo "gpt-cli"
    elif command -v ai-cli &>/dev/null; then
        echo "ai-cli"
    else
        echo "No AI CLI tool found"
        return 1
    fi
}

# ============================================
# Git Functions
# ============================================

# Get current git branch name
git_branch() {
    git branch 2>/dev/null | grep '^*' | colrm 1 2
}

# Get git status symbol
git_status_symbol() {
    local status
    status=$(git status --porcelain 2>/dev/null)

    if [ -z "$status" ]; then
        echo ""
    else
        echo "*"
    fi
}

# Create new git branch and switch to it
git_new_branch() {
    if [ -z "$1" ]; then
        echo "Usage: git_new_branch <branch_name>"
        return 1
    fi
    git checkout -b "$1"
}

# ============================================
# Directory Functions
# ============================================

# Create directory and enter it
mkcd() {
    if [ -z "$1" ]; then
        echo "Usage: mkcd <directory>"
        return 1
    fi
    mkdir -p "$1" && cd "$1"
}

# Go up N directories
up() {
    local levels=${1:-1}
    local path=""
    for ((i = 0; i < levels; i++)); do
        path="../$path"
    done
    cd "$path" || return
}

# ============================================
# File Functions
# ============================================

# Universal archive extractor
extract() {
    if [ -z "$1" ]; then
        echo "Usage: extract <archive_file>"
        return 1
    fi

    if [ ! -f "$1" ]; then
        echo "Error: '$1' is not a valid file"
        return 1
    fi

    case "$1" in
        *.tar.bz2)   tar xjf "$1"     ;;
        *.tar.gz)    tar xzf "$1"     ;;
        *.tar.xz)    tar xJf "$1"     ;;
        *.bz2)       bunzip2 "$1"     ;;
        *.rar)       unrar x "$1"     ;;
        *.gz)        gunzip "$1"      ;;
        *.tar)       tar xf "$1"      ;;
        *.tbz2)      tar xjf "$1"     ;;
        *.tgz)       tar xzf "$1"     ;;
        *.zip)       unzip "$1"       ;;
        *.Z)         uncompress "$1"  ;;
        *.7z)        7z x "$1"        ;;
        *)           echo "Error: Unknown archive format" ;;
    esac
}

# Create backup of a file
backup() {
    if [ -z "$1" ]; then
        echo "Usage: backup <file>"
        return 1
    fi

    if [ ! -e "$1" ]; then
        echo "Error: '$1' does not exist"
        return 1
    fi

    local timestamp
    timestamp=$(date +%Y%m%d_%H%M%S)
    cp -r "$1" "$1.backup_$timestamp"
    echo "Backed up '$1' to '$1.backup_$timestamp'"
}

# ============================================
# Search Functions
# ============================================

# Search and replace in files
search_replace() {
    if [ -z "$2" ]; then
        echo "Usage: search_replace <search> <replace> [file_pattern]"
        return 1
    fi

    local search="$1"
    local replace="$2"
    local pattern="${3:-*.txt}"

    echo "Replacing '$search' with '$replace' in files matching '$pattern'"
    find . -type f -name "$pattern" -exec sed -i "s/$search/$replace/g" {} +
}

# Find files by name
ff() {
    if [ -z "$1" ]; then
        echo "Usage: ff <filename>"
        return 1
    fi
    find . -type f -iname "*$1*"
}

# Find directories by name
fd() {
    if [ -z "$1" ]; then
        echo "Usage: fd <directory_name>"
        return 1
    fi
    find . -type d -iname "*$1*"
}

# ============================================
# Process Functions
# ============================================

# Find process by name
psgrep() {
    if [ -z "$1" ]; then
        echo "Usage: psgrep <process_name>"
        return 1
    fi
    ps aux | grep -i "$1" | grep -v grep
}

# Kill process by name
killps() {
    if [ -z "$1" ]; then
        echo "Usage: killps <process_name>"
        return 1
    fi

    local pids
    pids=$(pgrep -i "$1")

    if [ -z "$pids" ]; then
        echo "No process found matching '$1'"
        return 1
    fi

    echo "Killing processes: $pids"
    echo "$pids" | xargs kill
}

# ============================================
# Network Functions
# ============================================

# Get local IP address
myip() {
    if command -v ip &>/dev/null; then
        ip addr show | grep 'inet ' | grep -v 127.0.0.1 | awk '{print $2}' | cut -d/ -f1
    elif command -v ifconfig &>/dev/null; then
        ifconfig | grep 'inet ' | grep -v 127.0.0.1 | awk '{print $2}'
    else
        echo "Could not determine local IP"
    fi
}

# Check if port is in use
port_check() {
    if [ -z "$1" ]; then
        echo "Usage: port_check <port>"
        return 1
    fi

    if command -v lsof &>/dev/null; then
        lsof -i ":$1"
    elif command -v netstat &>/dev/null; then
        netstat -tuln | grep ":$1"
    else
        echo "Neither lsof nor netstat available"
        return 1
    fi
}

# ============================================
# Codespaces Functions
# ============================================

if [ "$IS_CODESPACES" = true ]; then
    # Forward a port in Codespaces
    cs_forward_port() {
        if [ -z "$1" ]; then
            echo "Usage: cs_forward_port <port>"
            return 1
        fi
        echo "Forwarding port $1..."
        gh codespace ports view "$1" -c "$CODESPACE_NAME" 2>/dev/null || \
        echo "Use the 'Ports' panel in Codespaces to forward port $1"
    }

    # List all forwarded ports
    cs_ports() {
        gh codespace ports -c "$CODESPACE_NAME"
    fi
fi

# ============================================
# Weather Functions
# ============================================

# Get weather (uses wttr.in)
weather() {
    local location="${1:-}"
    curl -s "wttr.in/${location}?format=3"
}

weather_detail() {
    local location="${1:-}"
    curl -s "wttr.in/${location}"
}

# ============================================
# Quick Look / Preview
# ============================================

# Preview file contents with syntax highlighting if available
peek() {
    if [ -z "$1" ]; then
        echo "Usage: peek <file>"
        return 1
    fi

    if [ ! -f "$1" ]; then
        echo "Error: '$1' is not a file"
        return 1
    fi

    if command -v bat &>/dev/null; then
        bat "$1"
    elif command -v highlight &>/dev/null; then
        highlight "$1" --out-format=ansi
    elif command -v less &>/dev/null; then
        less -R "$1"
    else
        cat "$1"
    fi
}

# ============================================
# Dotfiles Management
# ============================================

# Quick edit of dotfiles config
dotfiles_edit() {
    local config="$1"
    if [ -z "$config" ]; then
        echo "Usage: dotfiles_edit <config_file>"
        echo "Example: dotfiles_edit bashrc"
        return 1
    fi

    local file="$DOTFILES_ROOT/shell/.$config"
    if [ -f "$file" ]; then
        ${EDITOR:-vim} "$file"
    else
        echo "Config file not found: $file"
        return 1
    fi
}

# Reload shell configuration
reload_shell() {
    if [ -n "$BASH_VERSION" ]; then
        source ~/.bashrc
    elif [ -n "$ZSH_VERSION" ]; then
        source ~/.zshrc
    else
        echo "Unknown shell"
        return 1
    fi
    echo "Shell configuration reloaded"
}
