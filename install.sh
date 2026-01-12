#!/usr/bin/env bash
# Dotfiles Installation Script
# Automated installation of dotfiles for GitHub Codespaces and local environments

set -e

# ============================================
# Configuration
# ============================================

DOTFILES_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/.dotfiles-backup/$(date +%Y%m%d_%H%M%S)"
DRY_RUN=false
INTERACTIVE=true
SKIP_VIM_PLUGINS=false
SKIP_TMUX_INSTALL=false
SKIP_CHELPER=false
INSTALL_CHELPER=false

# ============================================
# Colors
# ============================================

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# ============================================
# Helper Functions
# ============================================

log_info() { echo -e "${GREEN}[INFO]${NC} $1"; }
log_warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }
log_error() { echo -e "${RED}[ERROR]${NC} $1"; }
log_debug() { echo -e "${BLUE}[DEBUG]${NC} $1"; }

# ============================================
# Detection Functions
# ============================================

is_codespaces() { [ -n "$CODESPACES" ]; }
is_wsl() { grep -qi microsoft /proc/version 2>/dev/null; }
is_macos() [ "$(uname -s)" = "Darwin" ]; }

# ============================================
# Backup Functions
# ============================================

backup_file() {
    local file="$1"

    # Don't backup symlinks
    if [ -L "$file" ]; then
        return 0
    fi

    # Backup if file exists
    if [ -e "$file" ]; then
        mkdir -p "$BACKUP_DIR"
        local backup_path="$BACKUP_DIR/$(basename "$file")"

        # Handle directory backups
        if [ -d "$file" ]; then
            cp -r "$file" "$backup_path"
            log_info "Backed up directory: $file -> $backup_path"
        else
            cp "$file" "$backup_path"
            log_info "Backed up file: $file -> $backup_path"
        fi
    fi
}

# ============================================
# Symlink Functions
# ============================================

link_file() {
    local src="$1"
    local dest="$2"
    local force="${3:-false}"

    # Check if source exists
    if [ ! -e "$src" ]; then
        log_warn "Source does not exist: $src"
        return 1
    fi

    # Backup existing file
    if [ -e "$dest" ] || [ -L "$dest" ]; then
        backup_file "$dest"
        rm -rf "$dest"
    fi

    # Create symlink
    if [ "$DRY_RUN" = false ]; then
        ln -s "$src" "$dest"
        log_info "Linked: $dest -> $src"
    else
        log_info "[DRY RUN] Would link: $dest -> $src"
    fi
}

# ============================================
# Installation Functions
# ============================================

install_shell_configs() {
    log_info "Installing shell configurations..."

    # Bash
    link_file "$DOTFILES_ROOT/shell/.bashrc" "$HOME/.bashrc"
    link_file "$DOTFILES_ROOT/shell/.bash_profile" "$HOME/.bash_profile"
    link_file "$DOTFILES_ROOT/shell/.profile" "$HOME/.profile"

    # Zsh
    link_file "$DOTFILES_ROOT/shell/.zshrc" "$HOME/.zshrc"
}

install_git_configs() {
    log_info "Installing git configurations..."

    link_file "$DOTFILES_ROOT/git/.gitconfig" "$HOME/.gitconfig"
    link_file "$DOTFILES_ROOT/git/.gitconfig_codespaces" "$HOME/.gitconfig_codespaces"
    link_file "$DOTFILES_ROOT/config/git/ignore" "$HOME/.gitignore_global"
}

install_editor_configs() {
    log_info "Installing editor configurations..."

    link_file "$DOTFILES_ROOT/editors/.vimrc" "$HOME/.vimrc"

    # Create vim directories
    if [ "$DRY_RUN" = false ]; then
        mkdir -p "$HOME/.vim/backup" "$HOME/.vim/swap" "$HOME/.vim/undo"
    fi
}

install_terminal_configs() {
    log_info "Installing terminal configurations..."

    link_file "$DOTFILES_ROOT/terminal/.tmux.conf" "$HOME/.tmux.conf"
}

install_vim_plugins() {
    if [ "$SKIP_VIM_PLUGINS" = true ]; then
        log_info "Skipping vim plugin installation"
        return
    fi

    log_info "Installing vim-plug..."

    if [ "$DRY_RUN" = false ]; then
        # Install vim-plug
        curl -fLo ~/.vim/autoload/plug.vim --create-dirs \
            https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim 2>/dev/null || {
            log_warn "Failed to install vim-plug (network issue?)"
            return
        }

        log_info "Run 'vim +PlugInstall +qall' to install plugins"
    else
        log_info "[DRY RUN] Would install vim-plug"
    fi
}

install_tmux() {
    if [ "$SKIP_TMUX_INSTALL" = true ]; then
        log_info "Skipping tmux installation"
        return
    fi

    if command -v tmux &>/dev/null; then
        log_info "tmux is already installed"
        return
    fi

    if is_codespaces || [ "$(uname -s)" = "Linux" ]; then
        log_info "Installing tmux..."
        if [ "$DRY_RUN" = false ]; then
            sudo apt-get update -qq && sudo apt-get install -y tmux
        else
            log_info "[DRY RUN] Would install tmux"
        fi
    elif is_macos; then
        log_info "Install tmux with: brew install tmux"
    fi
}

install_dotfiles_bin() {
    log_info "Adding dotfiles bin to PATH..."

    # Add to PATH in profile if not already there
    if ! grep -q "dotfiles/bin" "$HOME/.profile" 2>/dev/null; then
        if [ "$DRY_RUN" = false ]; then
            echo "" >> "$HOME/.profile"
            echo "# Dotfiles bin" >> "$HOME/.profile"
            echo "export PATH=\"\$DOTFILES_ROOT/bin:\$PATH\"" >> "$HOME/.profile"
            log_info "Added dotfiles/bin to PATH in ~/.profile"
        else
            log_info "[DRY RUN] Would add dotfiles/bin to PATH"
        fi
    fi
}

install_chelper() {
    if [ "$SKIP_CHELPER" = true ]; then
        log_info "Skipping chelper installation"
        return
    fi

    if [ "$INSTALL_CHELPER" = false ]; then
        return
    fi

    log_info "Installing @z_ai/coding-helper (chelper)..."

    if ! command -v npm &>/dev/null; then
        log_warn "npm not found. Skipping chelper installation."
        return
    fi

    if [ "$DRY_RUN" = false ]; then
        if npm install -g @z_ai/coding-helper 2>/dev/null; then
            log_info "Successfully installed @z_ai/coding-helper"

            # Check if Z_AI_API_KEY is set
            if [ -n "$Z_AI_API_KEY" ]; then
                log_info "Z_AI_API_KEY is set, running authentication..."
                chelper auth glm_coding_plan_global "$Z_AI_API_KEY" 2>/dev/null || true
                chelper auth reload claude 2>/dev/null || true
            else
                log_warn "Z_AI_API_KEY not set. Set it and run:"
                echo "  chelper auth glm_coding_plan_global \$Z_AI_API_KEY"
                echo "  chelper auth reload claude"
            fi
        else
            log_warn "Failed to install @z_ai/coding-helper"
        fi
    else
        log_info "[DRY RUN] Would install @z_ai/coding-helper"
    fi
}

# ============================================
# Usage
# ============================================

usage() {
    cat <<EOF
Dotfiles Installation Script

Usage: $0 [OPTIONS]

Options:
    -h, --help          Show this help message
    -y, --yes           Skip confirmation prompts
    -d, --dry-run       Show what would be done without making changes
    --skip-vim-plugins  Skip vim plugin installation
    --skip-tmux         Skip tmux installation
    --with-chelper      Install @z_ai/coding-helper for GLM integration

Examples:
    $0                  # Interactive installation
    $0 -y              # Non-interactive installation
    $0 --dry-run       # Preview changes without installing

EOF
}

# ============================================
# Main
# ============================================

main() {
    log_info "Dotfiles Installation Script"
    log_info "Dotfiles root: $DOTFILES_ROOT"

    # Parse arguments
    while [[ $# -gt 0 ]]; do
        case $1 in
            -h|--help)
                usage
                exit 0
                ;;
            -y|--yes|--non-interactive)
                INTERACTIVE=false
                shift
                ;;
            -d|--dry-run)
                DRY_RUN=true
                shift
                ;;
            --skip-vim-plugins)
                SKIP_VIM_PLUGINS=true
                shift
                ;;
            --skip-tmux)
                SKIP_TMUX_INSTALL=true
                shift
                ;;
            --with-chelper)
                INSTALL_CHELPER=true
                shift
                ;;
            *)
                log_error "Unknown option: $1"
                usage
                exit 1
                ;;
        esac
    done

    # Detect environment
    if is_codespaces; then
        log_info "GitHub Codespaces environment detected"
    elif is_wsl; then
        log_info "WSL environment detected"
    elif is_macos; then
        log_info "macOS environment detected"
    fi

    # Confirm if interactive
    if [ "$INTERACTIVE" = true ]; then
        echo ""
        echo -n "This will replace existing configurations. Continue? [y/N] "
        read -r response
        if [[ ! "$response" =~ ^[Yy]$ ]]; then
            log_info "Installation cancelled"
            exit 0
        fi
    fi

    log_info "Starting installation..."
    echo ""

    # Run installation steps
    install_shell_configs
    install_git_configs
    install_editor_configs
    install_terminal_configs
    install_vim_plugins
    install_tmux
    install_dotfiles_bin
    install_chelper

    echo ""
    log_info "Installation complete!"
    log_info "Backups saved to: $BACKUP_DIR"

    echo ""
    log_info "Next steps:"
    echo "  1. Reload your shell: source ~/.bashrc (or source ~/.zshrc)"
    echo "  2. Install vim plugins: vim +PlugInstall +qall"
    echo "  3. Launch Claude Code: cc"

    # Chelper setup instructions
    if [ "$INSTALL_CHELPER" = true ]; then
        echo ""
        log_info "Chelper setup:"
        if [ -n "$Z_AI_API_KEY" ]; then
            echo "  Z_AI_API_KEY is set, GLM integration ready!"
        else
            echo "  1. Set Z_AI_API_KEY: export Z_AI_API_KEY='your-key'"
            echo "  2. Run: chelper auth glm_coding_plan_global \$Z_AI_API_KEY"
            echo "  3. Run: chelper auth reload claude"
        fi
    fi

    # Run codespaces-specific setup
    if is_codespaces && [ "$DRY_RUN" = false ]; then
        if [ -x "$DOTFILES_ROOT/bin/codespaces-setup.sh" ]; then
            log_info "Running Codespaces-specific setup..."
            "$DOTFILES_ROOT/bin/codespaces-setup.sh"
        fi
    fi
}

main "$@"
