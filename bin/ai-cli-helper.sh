#!/usr/bin/env bash
# AI CLI Helper
# Utility functions for working with AI CLI tools
# Source this file from your shell or run directly

# ============================================
# Configuration
# ============================================

AI_CLI_HOME="${AI_CLI_HOME:-$HOME/.local/share/ai-cli}"
CLAUDE_CODE_CONFIG_DIR="${CLAUDE_CODE_CONFIG_DIR:-$HOME/.config/claude-code}"

# Ensure directories exist
mkdir -p "$AI_CLI_HOME" "$CLAUDE_CODE_CONFIG_DIR" 2>/dev/null || true

# ============================================
# Tool Detection
# ============================================

# Detect available AI CLI tools
ai_detect() {
    local tools=()
    local tool_list=""

    # Check for Claude Code
    if command -v claude-code &>/dev/null; then
        tools+=("claude-code")
        tool_list="✓ claude-code"
    fi

    # Check for Aider
    if command -v aider &>/dev/null || command -v aider-chat &>/dev/null; then
        tools+=("aider")
        tool_list="${tool_list}\n✓ aider"
    fi

    # Check for GPT CLI
    if command -v gpt-cli &>/dev/null || command -v gpt &>/dev/null; then
        tools+=("gpt-cli")
        tool_list="${tool_list}\n✓ gpt-cli"
    fi

    # Check for generic ai-cli
    if command -v ai-cli &>/dev/null; then
        tools+=("ai-cli")
        tool_list="${tool_list}\n✓ ai-cli"
    fi

    if [ ${#tools[@]} -eq 0 ]; then
        echo "No AI CLI tools found"
        echo ""
        echo "Install Claude Code:"
        echo "  npm install -g @anthropic-ai/claude-code"
        return 1
    fi

    echo "Available AI CLI tools:"
    echo -e "$tool_list"
    return 0
}

# Get the best available AI tool
ai_best() {
    if command -v claude-code &>/dev/null; then
        echo "claude-code"
        return 0
    elif command -v aider &>/dev/null || command -v aider-chat &>/dev/null; then
        echo "aider"
        return 0
    elif command -v gpt-cli &>/dev/null || command -v gpt &>/dev/null; then
        echo "gpt-cli"
        return 0
    elif command -v ai-cli &>/dev/null; then
        echo "ai-cli"
        return 0
    else
        echo "none"
        return 1
    fi
}

# ============================================
# Command Explanation
# ============================================

# Have AI explain a shell command
ai_explain() {
    if [ -z "$*" ]; then
        echo "Usage: ai_explain <command>"
        echo "Example: ai_explain ls -la && find . -name '*.js'"
        return 1
    fi

    local ai_tool
    ai_tool=$(ai_best)

    case "$ai_tool" in
        claude-code)
            claude-code --ask "Explain this shell command in simple terms: $*"
            ;;
        aider)
            aider --msg "/explain $*"
            ;;
        gpt-cli|gpt)
            gpt explain "$*"
            ;;
        ai-cli)
            ai-cli --ask "Explain: $*"
            ;;
        *)
            echo "No AI tool available to explain command"
            return 1
            ;;
    esac
}

# ============================================
# Code Generation
# ============================================

# Generate code with AI
ai_generate() {
    if [ -z "$*" ]; then
        echo "Usage: ai_generate <description>"
        echo "Example: ai_generate 'Create a function to parse JSON'"
        return 1
    fi

    local ai_tool
    ai_tool=$(ai_best)

    case "$ai_tool" in
        claude-code)
            claude-code --ask "Generate code for: $*"
            ;;
        aider)
            aider --msg "Generate: $*"
            ;;
        gpt-cli|gpt)
            gpt generate "$*"
            ;;
        ai-cli)
            ai-cli --generate "$*"
            ;;
        *)
            echo "No AI tool available"
            return 1
            ;;
    esac
}

# ============================================
# Code Review
# ============================================

# Review code with AI
ai_review() {
    local file="${1:-.}"

    local ai_tool
    ai_tool=$(ai_best)

    case "$ai_tool" in
        claude-code)
            if [ -f "$file" ]; then
                claude-code --review "$file"
            else
                claude-code --review
            fi
            ;;
        aider)
            aider --msg "/review"
            ;;
        gpt-cli|gpt)
            gpt review "$file"
            ;;
        *)
            echo "Review not supported by available AI tool"
            return 1
            ;;
    esac
}

# ============================================
# Code Explanation
# ============================================

# Explain code with AI
ai_explain_code() {
    local file="${1:-}"

    if [ -z "$file" ]; then
        echo "Usage: ai_explain_code <file>"
        return 1
    fi

    if [ ! -f "$file" ]; then
        echo "File not found: $file"
        return 1
    fi

    local ai_tool
    ai_tool=$(ai_best)

    case "$ai_tool" in
        claude-code)
            claude-code --explain "$file"
            ;;
        aider)
            aider --msg "/explain"
            ;;
        gpt-cli|gpt)
            gpt explain "$file"
            ;;
        *)
            echo "Explanation not supported by available AI tool"
            return 1
            ;;
    esac
}

# ============================================
# Git Operations
# ============================================

# AI-assisted git commit
ai_commit() {
    # Stage all changes
    git add -A

    local ai_tool
    ai_tool=$(ai_best)

    case "$ai_tool" in
        claude-code)
            local diff
            diff=$(git diff --cached)

            if [ -z "$diff" ]; then
                echo "No changes to commit"
                return 1
            fi

            echo "Generating commit message with AI..."
            local msg
            msg=$(claude-code --ask "Generate a concise git commit message following conventional commits format (output ONLY the message, no explanation):" <<< "$diff" 2>/dev/null | head -1)

            if [ -n "$msg" ] && [ "$msg" != "" ]; then
                git commit -m "$msg"
            else
                echo "Failed to generate AI message. Enter commit message manually:"
                git commit
            fi
            ;;
        aider)
            git commit -m "$(aider --msg '/commit')"
            ;;
        *)
            echo "No AI tool available. Running normal commit."
            git commit
            ;;
    esac
}

# ============================================
# Debugging Help
# ============================================

# Debug error with AI
ai_debug() {
    if [ -z "$*" ]; then
        echo "Usage: ai_debug <error_message_or_command>"
        echo "Example: ai_debug 'npm install fails with EACCES'"
        return 1
    fi

    local ai_tool
    ai_tool=$(ai_best)

    case "$ai_tool" in
        claude-code)
            claude-code --ask "Help debug this error: $*"
            ;;
        *)
            echo "Debug help not supported by available AI tool"
            return 1
            ;;
    esac
}

# ============================================
# Interactive Chat
# ============================================

# Start interactive chat with AI
ai_chat() {
    local ai_tool
    ai_tool=$(ai_best)

    case "$ai_tool" in
        claude-code)
            claude-code
            ;;
        aider)
            aider --chat
            ;;
        gpt-cli|gpt)
            gpt chat
            ;;
        ai-cli)
            ai-cli --chat
            ;;
        *)
        echo "No AI tool available for chat"
        return 1
        ;;
    esac
}

# ============================================
# Main / Direct Execution
# ============================================

# Show help
ai_help() {
    cat <<'EOF'
AI CLI Helper - Utility for AI CLI tools

Available commands:
  ai_detect      - Detect available AI CLI tools
  ai_best        - Show the best available AI tool
  ai_explain     - Explain a shell command
  ai_generate    - Generate code from description
  ai_review      - Review code (current dir or file)
  ai_explain_code - Explain a code file
  ai_commit      - AI-assisted git commit
  ai_debug       - Debug an error with AI
  ai_chat        - Start interactive AI chat

Examples:
  ai_detect
  ai_explain "ls -la | grep '.txt'"
  ai_generate "Create a Python function to parse JSON"
  ai_review app.py
  ai_commit
EOF
}

# Main function for direct execution
main() {
    local command="${1:-help}"

    case "$command" in
        detect)
            ai_detect
            ;;
        best)
            ai_best
            ;;
        explain|e)
            shift
            ai_explain "$@"
            ;;
        generate|gen|g)
            shift
            ai_generate "$@"
            ;;
        review|r)
            shift
            ai_review "$@"
            ;;
        explain-code|ec)
            shift
            ai_explain_code "$@"
            ;;
        commit|ci)
            ai_commit
            ;;
        debug|d)
            shift
            ai_debug "$@"
            ;;
        chat|c)
            ai_chat
            ;;
        help|--help|-h|"")
            ai_help
            ;;
        *)
            echo "Unknown command: $command"
            echo "Run 'ai_cli_helper help' for usage"
            return 1
            ;;
    esac
}

# Run main if script is executed directly
if [ "${BASH_SOURCE[0]}" = "$0" ]; then
    main "$@"
fi
