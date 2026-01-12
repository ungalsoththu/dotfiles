#!/usr/bin/env bash
# Codespaces Setup Helper
# Additional setup for GitHub Codespaces environments

# Colors
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
NC='\033[0m'

log_info() { echo -e "${GREEN}[INFO]${NC} $1"; }
log_warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }

# Detect if running in Codespaces
if [ -z "$CODESPACES" ]; then
    log_warn "Not running in Codespaces. This script is for Codespaces environments."
    exit 0
fi

log_info "Setting up Codespaces environment..."

# ============================================
# Install Additional Tools
# ============================================

# Install tmux if not present
if ! command -v tmux &>/dev/null; then
    log_info "Installing tmux..."
    sudo apt-get update -qq
    sudo apt-get install -y tmux
else
    log_info "tmux already installed"
fi

# Install tree if not present
if ! command -v tree &>/dev/null; then
    log_info "Installing tree..."
    sudo apt-get install -y tree
else
    log_info "tree already installed"
fi

# Install htop if not present
if ! command -v htop &>/dev/null; then
    log_info "Installing htop..."
    sudo apt-get install -y htop
else
    log_info "htop already installed"
fi

# ============================================
# Configure Git for Codespaces
# ============================================

log_info "Configuring git for Codespaces..."

# Git credential helper is already configured in Codespaces
# This ensures proper authentication

# ============================================
# Setup GitHub CLI
# ============================================

if command -v gh &>/dev/null; then
    log_info "GitHub CLI is available"

    # Configure gh to useCodespaces authentication
    # This is typically pre-configured
else
    log_warn "GitHub CLI not found"
fi

# ============================================
# Create Default Directories
# ============================================

log_info "Creating default directories..."

mkdir -p ~/projects
mkdir -p ~/work
mkdir -p ~/bin

# ============================================
# Setup Codespaces Ports Helper
# ============================================

# Create a function to list forwarded ports
cat > ~/bin/ports << 'EOF'
#!/usr/bin/env bash
gh codespace ports
EOF
chmod +x ~/bin/ports

# ============================================
# Done
# ============================================

log_info "Codespaces setup complete!"
log_info "Type 'cc' to launch Claude Code, or 'tmux' for terminal multiplexing."
