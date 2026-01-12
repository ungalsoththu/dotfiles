# Makefile for dotfiles management
# Alternative installation method using make

.PHONY: help install install-shell install-git install-vim install-tmux \
        backup clean update test

# Variables
DOTFILES_ROOT := $(shell pwd)
BACKUP_DIR := ~/.dotfiles-backup
UNAME_S := $(shell uname -s)

# Default target
help:
	@echo "Dotfiles Management"
	@echo ""
	@echo "Targets:"
	@echo "  make install       - Install all dotfiles"
	@echo "  make install-shell - Install shell configurations only"
	@echo "  make install-git   - Install git configurations only"
	@echo "  make install-vim   - Install vim configuration only"
	@echo "  make install-tmux  - Install tmux configuration only"
	@echo "  make backup        - Backup existing dotfiles"
	@echo "  make clean         - Remove symlinks"
	@echo "  make update        - Update dotfiles repository"
	@echo "  make test          - Test installation"
	@echo ""
	@echo "Quick install:"
	@echo "  make install"

# ============================================
# Installation
# ============================================

install: install-shell install-git install-vim install-tmux
	@echo ""
	@echo "Installation complete!"
	@echo "Run 'source ~/.bashrc' or 'source ~/.zshrc' to reload your shell."

install-shell:
	@echo "Installing shell configurations..."
	@$(call link,shell/.bashrc,~/.bashrc)
	@$(call link,shell/.bash_profile,~/.bash_profile)
	@$(call link,shell/.profile,~/.profile)
	@$(call link,shell/.zshrc,~/.zshrc)

install-git:
	@echo "Installing git configurations..."
	@$(call link,git/.gitconfig,~/.gitconfig)
	@$(call link,git/.gitconfig_codespaces,~/.gitconfig_codespaces)
	@$(call link,config/git/ignore,~/.gitignore_global)

install-vim:
	@echo "Installing vim configuration..."
	@$(call link,editors/.vimrc,~/.vimrc)
	@mkdir -p ~/.vim/backup ~/.vim/swap ~/.vim/undo
	@echo "Run 'vim +PlugInstall +qall' to install plugins"

install-tmux:
	@echo "Installing tmux configuration..."
	@$(call link,terminal/.tmux.conf,~/.tmux.conf)

# ============================================
# Backup
# ============================================

backup:
	@echo "Creating backups..."
	@mkdir -p $(BACKUP_DIR)
	@if [ -f ~/.bashrc ]; then cp ~/.bashrc $(BACKUP_DIR)/.bashrc; fi
	@if [ -f ~/.zshrc ]; then cp ~/.zshrc $(BACKUP_DIR)/.zshrc; fi
	@if [ -f ~/.vimrc ]; then cp ~/.vimrc $(BACKUP_DIR)/.vimrc; fi
	@if [ -f ~/.gitconfig ]; then cp ~/.gitconfig $(BACKUP_DIR)/.gitconfig; fi
	@if [ -f ~/.tmux.conf ]; then cp ~/.tmux.conf $(BACKUP_DIR)/.tmux.conf; fi
	@if [ -f ~/.gitignore_global ]; then cp ~/.gitignore_global $(BACKUP_DIR)/.gitignore_global; fi
	@echo "Backed up configs to $(BACKUP_DIR)"

# ============================================
# Clean
# ============================================

clean:
	@echo "Removing symlinks..."
	@$(call unlink,~/.bashrc)
	@$(call unlink,~/.bash_profile)
	@$(call unlink,~/.profile)
	@$(call unlink,~/.zshrc)
	@$(call unlink,~/.vimrc)
	@$(call unlink,~/.gitconfig)
	@$(call unlink,~/.gitconfig_codespaces)
	@$(call unlink,~/.gitignore_global)
	@$(call unlink,~/.tmux.conf)
	@echo "Cleaned symlinks"

# ============================================
# Update
# ============================================

update:
	@echo "Updating dotfiles repository..."
	@git pull --rebase origin main
	@echo "Dotfiles updated. Run 'make install' to re-install if needed."

# ============================================
# Test
# ============================================

test:
	@echo "Testing dotfiles installation..."
	@echo ""
	@test -f ~/.bashrc && echo "✓ .bashrc is installed" || echo "✗ .bashrc missing"
	@test -f ~/.zshrc && echo "✓ .zshrc is installed" || echo "✗ .zshrc missing"
	@test -f ~/.vimrc && echo "✓ .vimrc is installed" || echo "✗ .vimrc missing"
	@test -f ~/.gitconfig && echo "✓ .gitconfig is installed" || echo "✗ .gitconfig missing"
	@test -f ~/.tmux.conf && echo "✓ .tmux.conf is installed" || echo "✗ .tmux.conf missing"
	@test -f ~/.gitignore_global && echo "✓ .gitignore_global is installed" || echo "✗ .gitignore_global missing"
	@echo ""
	@command -v claude-code >/dev/null 2>&1 && echo "✓ Claude Code is installed" || echo "○ Claude Code not found (optional)"
	@command -v tmux >/dev/null 2>&1 && echo "✓ tmux is installed" || echo "○ tmux not found (optional)"

# ============================================
# Helper Functions
# ============================================

# Link file: $(call link,source,destination)
define link
	@if [ -e "$(2)" ] && [ ! -L "$(2)" ]; then \
		echo "  Backing up $(2)"; \
		mkdir -p $(BACKUP_DIR); \
		cp -r "$(2)" $(BACKUP_DIR)/; \
		rm -rf "$(2)"; \
	fi
	@ln -sf $(DOTFILES_ROOT)/$(1) $(2)
	@echo "  Linked $(2)"
endef

# Unlink file: $(call unlink,file)
define unlink
	@if [ -L "$(1)" ]; then \
		rm "$(1)"; \
		echo "  Removed $(1)"; \
	fi
endef
