# ~/.config/dotfiles/zsh/aliases.zsh
# Zsh-specific aliases
# Source this file from your .zshrc

# ============================================
# Zsh-Specific Aliases
# ============================================

# Directory aliases (zsh specific)
alias -g ...='../..'
alias -g ....='../../..'
alias -g .....='../../../..'

# Global aliases (work anywhere in command line)
alias -g G='| grep'
alias -g L='| less'
alias -g H='| head'
alias -g T='| tail'
alias -g S='| sort'
alias -g U='| uniq'
alias -g X='| xargs'
alias -g C='| wc -l'

# Pipe to less with colors
alias -g P='| less -R'

# ============================================
# History Aliases
# ============================================

alias h='history'
alias hg='history | grep'

# ============================================
# List Aliases (zsh globbing)
# ============================================

# List all files with type indicators
alias la='ls -A'
alias ll='ls -alF'

# List only directories
alias ld='ls -d */'

# List only files
alias lf='ls *(.)'

# List symbolic links
alias llf='ls -l *@'

# ============================================
# Process Management
# ============================================

# Find and kill
alias fk='ps aux | grep -v grep | grep -i'

# ============================================
# Zsh Helpers
# ============================================

# Edit zsh config
alias zz='${EDITOR:-vim} ~/.zshrc'

# Reload zsh config
alias rz='source ~/.zshrc && echo "Zsh config reloaded"'

# Edit aliases
alias za='${EDITOR:-vim} ~/.config/dotfiles/zsh/aliases.zsh'

# ============================================
# Cheat Sheet Aliases
# ============================================

# Quick reference for zsh
alias zsh-cheat='cat <<EOF
Zsh Quick Reference:
===================

^A    Beginning of line
^E    End of line
^U    Delete to beginning
^K    Delete to end
^W    Delete word
!!    Last command
!$    Last argument of last command

Ctrl-r: Search history
Ctrl-z: Background/foreground process

cd -    : Previous directory
cd ~1   : Back in directory stack
cd ~2   : Back 2 in directory stack

globbing:
  *.txt        : Match .txt files
  *.txt~*.bak  : Match .txt but not .bak
  (foo|bar)    : Match foo or bar
EOF
'
