# ~/.config/dotfiles/bash/chelper.sh
# Shell integration for @z_ai/coding-helper (chelper)
# Source this file from ~/.bashrc to enable GLM integration

# ============================================
# Environment Variables
# ============================================

# Zhipu AI API key (set your own key)
# export Z_AI_API_KEY='your-api-key-here'

# Chelper config directory
export CHELPER_CONFIG_DIR="${CHELPER_CONFIG_DIR:-$HOME/.chelper}"

# ============================================
# Chelper Aliases
# ============================================

if command -v chelper &>/dev/null; then
    # Main chelper command
    alias chelper='chelper'

    # Quick auth commands
    alias glm-auth='chelper auth glm_coding_plan_global $Z_AI_API_KEY'
    alias glm-reload='chelper auth reload claude'

    # Status check
    alias glm-status='chelper status'

    # Quick setup
    alias glm-setup='chelper-setup'
fi

# ============================================
# Helper Functions
# ============================================

# Initialize GLM authentication
glm_init() {
    if [ -z "$Z_AI_API_KEY" ]; then
        echo "Error: Z_AI_API_KEY environment variable not set"
        echo "Set it with: export Z_AI_API_KEY='your-api-key-here'"
        return 1
    fi

    echo "Authenticating with Zhipu AI..."
    chelper auth glm_coding_plan_global "$Z_AI_API_KEY"

    if [ $? -eq 0 ]; then
        echo "Reloading Claude configuration..."
        chelper auth reload claude
        echo "GLM integration configured!"
    fi
}

# Show GLM configuration status
glm_status() {
    if command -v chelper &>/dev/null; then
        chelper status 2>/dev/null || echo "Chelper status not available"
    else
        echo "Chelper is not installed"
        echo "Install with: npm install -g @z_ai/coding-helper"
    fi
}

# Switch to GLM backend
glm_use() {
    if [ -z "$Z_AI_API_KEY" ]; then
        echo "Error: Z_AI_API_KEY environment variable not set"
        return 1
    fi
    chelper auth glm_coding_plan_global "$Z_AI_API_KEY"
    chelper auth reload claude
    echo "Switched to GLM backend"
}

# Switch back to Claude backend
claude_use() {
    chelper auth reload claude
    echo "Switched to Claude backend"
}

# ============================================
# Auto-load on shell start (optional)
# ============================================

# Uncomment to automatically initialize GLM on shell start
# if [ -n "$Z_AI_API_KEY" ] && command -v chelper &>/dev/null; then
#     glm_init &>/dev/null
# fi
