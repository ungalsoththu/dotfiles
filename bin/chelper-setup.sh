#!/usr/bin/env bash
# Chelper Setup Script
# Installs and configures @z_ai/coding-helper for GLM integration

# Colors
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
RED='\033[0;31m'
NC='\033[0m'

log_info() { echo -e "${GREEN}[INFO]${NC} $1"; }
log_warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }
log_error() { echo -e "${RED}[ERROR]${NC} $1"; }

# Check if npm is available
check_npm() {
    if ! command -v npm &>/dev/null; then
        log_error "npm is not installed"
        log_info "Install Node.js from https://nodejs.org/ or via your package manager"
        return 1
    fi
    log_info "npm is available: $(npm --version)"
    return 0
}

# Check if @z_ai/coding-helper is installed
check_chelper() {
    if command -v chelper &>/dev/null; then
        log_info "@z_ai/coding-helper is already installed"
        chelper --version 2>/dev/null || true
        return 0
    else
        log_warn "@z_ai/coding-helper is not installed"
        return 1
    fi
}

# Install @z_ai/coding-helper
install_chelper() {
    log_info "Installing @z_ai/coding-helper globally..."

    if npm install -g @z_ai/coding-helper; then
        log_info "Successfully installed @z_ai/coding-helper"
        return 0
    else
        log_error "Failed to install @z_ai/coding-helper"
        return 1
    fi
}

# Guide user through authentication
auth_setup() {
    echo ""
    log_info "Authentication Setup"
    echo "======================="
    echo ""
    echo "To use GLM models, you need to authenticate with your Zhipu AI API key."
    echo ""
    echo "Get your API key from: https://open.bigmodel.cn/"
    echo ""

    # Check if Z_AI_API_KEY is already set
    if [ -n "$Z_AI_API_KEY" ]; then
        log_info "Z_AI_API_KEY environment variable is set"
        echo ""
        echo "Run the following commands to complete setup:"
        echo ""
        echo "  chelper auth glm_coding_plan_global \$Z_AI_API_KEY"
        echo "  chelper auth reload claude"
        echo ""
    else
        log_warn "Z_AI_API_KEY environment variable is not set"
        echo ""
        echo "Set your API key first:"
        echo ""
        echo "  export Z_AI_API_KEY='your-api-key-here'"
        echo ""
        echo "Then run:"
        echo ""
        echo "  chelper auth glm_coding_plan_global \$Z_AI_API_KEY"
        echo "  chelper auth reload claude"
        echo ""
        echo "Or add to your ~/.bashrc or ~/.zshrc:"
        echo ""
        echo "  export Z_AI_API_KEY='your-api-key-here'"
        echo ""
    fi
}

# Test chelper installation
test_chelper() {
    if ! command -v chelper &>/dev/null; then
        log_error "chelper command not found"
        return 1
    fi

    echo ""
    log_info "Testing chelper installation..."
    echo ""

    if chelper --help &>/dev/null; then
        log_info "chelper is working!"
        echo ""
        echo "Available commands:"
        chelper --help 2>/dev/null | head -20 || true
        return 0
    else
        log_error "chelper --help failed"
        return 1
    fi
}

# Main function
main() {
    local install_flag="${1:-}"

    echo "========================================="
    echo "  Chelper Setup for GLM Integration"
    echo "========================================="
    echo ""

    # Check npm
    if ! check_npm; then
        exit 1
    fi

    # Check if already installed
    if check_chelper; then
        if [ "$install_flag" != "--force" ]; then
            echo ""
            log_info "Use --force to reinstall"
            auth_setup
            test_chelper
            exit 0
        fi
        log_info "Reinstalling with --force..."
        npm uninstall -g @z_ai/coding-helper 2>/dev/null || true
    fi

    # Install
    if ! install_chelper; then
        exit 1
    fi

    # Auth setup
    auth_setup

    # Test
    test_chelper

    echo ""
    log_info "Setup complete!"
    echo ""
    log_info "Next steps:"
    echo "  1. Set Z_AI_API_KEY environment variable"
    echo "  2. Run: chelper auth glm_coding_plan_global \$Z_AI_API_KEY"
    echo "  3. Run: chelper auth reload claude"
    echo ""
}

main "$@"
