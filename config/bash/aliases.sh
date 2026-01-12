# ~/.config/dotfiles/bash/aliases.sh
# Aliases for bash and zsh
# Source this file from your shell configuration

# ============================================
# AI CLI Aliases
# ============================================

# Claude Code aliases
alias cc='claude-code'
alias cca='claude-code --ask'
alias ccr='claude-code --review'
alias cce='claude-code --explain'
alias ccp='claude-code --plan'
alias cch='claude-code --help'

# Generic AI CLI wrapper (if available)
if command -v ai-cli &>/dev/null; then
    alias ai='ai-cli'
fi

# ============================================
# Git Aliases
# ============================================

alias gs='git status'
alias ga='git add'
alias gaa='git add -A'
alias gd='git diff'
alias gds='git diff --staged'
alias gco='git checkout'
alias gcb='git checkout -b'
alias gcm='git commit -m'
alias gc='git commit'
alias gp='git push'
alias gpl='git pull'
alias gl='git log --oneline --graph --decorate --all'
alias glo='git log --oneline'
alias gb='git branch'
alias gba='git branch -a'
alias gr='git remote -v'
alias gst='git status'
alias gundo='git reset --soft HEAD~1'
alias gamend='git commit --amend --no-edit'

# ============================================
# Development Aliases
# ============================================

# Node / NPM
alias nr='npm run'
alias ni='npm install'
alias nid='npm install -D'
alias nis='npm install -S'
alias nrs='npm run start'
alias nrd='npm run dev'
alias nrb='npm run build'
alias nrt='npm run test'
alias nrl='npm run lint'

# Yarn
alias y='yarn'
alias ya='yarn add'
alias yad='yarn add -D'
alias yr='yarn remove'
alias ys='yarn start'
alias yd='yarn dev'
alias yb='yarn build'
alias yt='yarn test'

# Python
alias py='python'
alias py3='python3'
alias pip='python -m pip'
alias pip3='python3 -m pip'
alias venv='python -m venv'
alias activate='source venv/bin/activate'

# Docker
alias d='docker'
alias dc='docker compose'
alias dcp='docker compose pull'
alias dcu='docker compose up'
alias dcd='docker compose down'
alias dcl='docker compose logs -f'
alias dce='docker compose exec'

# Kubernetes
alias kc='kubectl'
alias kctx='kubectl config current-context'
alias knodes='kubectl get nodes'
alias kpods='kubectl get pods'
alias ksvc='kubectl get svc'

# ============================================
# System Aliases
# ============================================

# Better ls
alias ll='ls -alF'
alias la='ls -A'
alias l='ls -CF'
alias l1='ls -1'

# Safety aliases (confirm before destructive actions)
alias rm='rm -i'
alias cp='cp -i'
alias mv='mv -i'

# Colorize output
alias grep='grep --color=auto'
alias egrep='egrep --color=auto'
alias fgrep='fgrep --color=auto'

# ============================================
# Productivity Aliases
# ============================================

# Directories
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias .....='cd ../../../..'

# mkdir and cd
mkcd() {
    mkdir -p "$1" && cd "$1"
}

# Human readable sizes
alias df='df -h'
alias du='du -h'

# Show path
alias path='echo $PATH | tr -s ":" "\n"'

# ============================================
# Codespaces-Specific Aliases
# ============================================

if [ "$IS_CODESPACES" = true ]; then
    # Open in Codespaces
    alias open='echo "Use the Ports panel to forward ports"'

    # View logs
    alias clogs='journalctl -n 50 -u codespaces'

    # Git (use GitHub CLI)
    alias pr='gh pr create'
    alias issues='gh issue list'
    alias repos='gh repo list'
fi

# ============================================
# Tool Aliases
# ============================================

# jq (JSON query)
if command -v jq &>/dev/null; then
    alias jqless='jq -C | less -R'
fi

# find
alias f='find . -name'

# grep recursive
alias gr='grep -r'

# tree
alias t='tree'
alias t1='tree -L 1'
alias t2='tree -L 2'
alias t3='tree -L 3'

# ============================================
# Tmux Aliases
# ============================================

if command -v tmux &>/dev/null; then
    alias tm='tmux'
    alias tma='tmux attach -t'
    alias tmn='tmux new -s'
    alias tml='tmux ls'
    alias tmk='tmux kill-session -t'
fi
