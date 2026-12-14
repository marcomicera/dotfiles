# https://stackoverflow.com/a/23324703
SCRIPTS = $(shell dirname $(realpath $(firstword $(MAKEFILE_LIST))))/scripts
DOTFILES_DIR := $(abspath $(SCRIPTS)/..)

# Open command
ifeq ($(OS), Windows_NT)
	OPEN := start
else
	UNAME := $(shell uname -s)
	ifeq ($(UNAME), Linux)
		OPEN := xdg-open
	else ifeq ($(UNAME), Darwin)
		OPEN := open
	endif
endif


.PHONY: all
# .SILENT: all
all:
	$(MAKE) submodules
	$(MAKE) sync NO_GIT_INFO=1
	$(MAKE) import NO_GIT_INFO=1
	$(MAKE) status
	$(MAKE) diff

define install_link
	install_link() { \
		source="$$1"; \
		target="$$2"; \
		if [ -L "$$target" ] && [ "$$(readlink "$$target")" = "$$source" ]; then \
			return; \
		fi; \
		if [ -e "$$target" ] || [ -L "$$target" ]; then \
			backup="$$target.pre-dotfiles"; \
			if [ "$${3:-}" != backup ] || [ -d "$$target" ] || [ -e "$$backup" ] || [ -L "$$backup" ]; then \
				echo "Refusing to replace $$target" >&2; \
				exit 1; \
			fi; \
			mv "$$target" "$$backup"; \
			echo "Backed up $$target to $$backup"; \
		fi; \
		mkdir -p "$$(dirname "$$target")"; \
		ln -s "$$source" "$$target"; \
	};
endef

.PHONY: install
install:
	$(MAKE) install-packages
	$(MAKE) install-git
	$(MAKE) install-neovim
	$(MAKE) install-themes

.PHONY: install-packages
install-packages:
	@set -e; \
	set --; \
	if ! nvim --clean --headless '+lua if vim.fn.has("nvim-0.12") == 0 then vim.cmd("cquit") end' +qa >/dev/null 2>&1; then \
		set -- "$$@" neovim; \
	fi; \
	command -v rg >/dev/null || set -- "$$@" ripgrep; \
	command -v fd >/dev/null || set -- "$$@" fd; \
	command -v lazygit >/dev/null || set -- "$$@" lazygit; \
	command -v tree-sitter >/dev/null || set -- "$$@" tree-sitter-cli; \
	if [ "$$#" -gt 0 ]; then \
		command -v brew >/dev/null || { echo "Install Homebrew or add these packages to PATH: $$*" >&2; exit 1; }; \
		brew install "$$@"; \
	fi

.PHONY: install-git
install-git:
	@set -e; $(install_link) \
	for name in signing-personal.conf bitwarden-ssh-sign; do \
		install_link "$(DOTFILES_DIR)/git/$$name" "$$HOME/.config/git/$$name"; \
	done

.PHONY: install-neovim
install-neovim:
	@set -e; $(install_link) \
	install_link "$(DOTFILES_DIR)/nvim" "$${XDG_CONFIG_HOME:-$$HOME/.config}/nvim"

.PHONY: install-themes
install-themes:
	@set -e; $(install_link) \
	repo="$(DOTFILES_DIR)"; \
	config_dir="$${XDG_CONFIG_HOME:-$$HOME/.config}"; \
	ghostty_dir="$$config_dir/ghostty"; \
	if [ "$(UNAME)" = Darwin ]; then \
		ghostty_dir="$$HOME/Library/Application Support/com.mitchellh.ghostty"; \
	fi; \
	install_link "$$repo/ghostty/config.ghostty" "$$ghostty_dir/config.ghostty" backup; \
	install_link "$$repo/zsh/.p10k.zsh" "$$HOME/.p10k.zsh" backup; \
	for name in bat/config bat/themes/modus_operandi.tmTheme bat/themes/modus_vivendi.tmTheme \
		colorls/dark_colors.yaml fzf/config glow/glow.yml glow/modus.json \
		lazygit/config.yml vivid/modus.ls_colors yazi/theme.toml; do \
		install_link "$$repo/.config/$$name" "$$config_dir/$$name" backup; \
	done; \
	if command -v bat >/dev/null; then \
		bat cache --build >/dev/null; \
	fi

.PHONY: sync
.SILENT: sync
sync:
	$(SCRIPTS)/sync.zsh
ifeq ($(NO_GIT_INFO),)
	$(MAKE) status
	$(MAKE) diff
endif

.PHONY: import
.SILENT: import
import:
	$(SCRIPTS)/import.zsh
ifeq ($(NO_GIT_INFO),)
	$(MAKE) status
	$(MAKE) diff
endif

.PHONY: status
.SILENT: status
status:
	$(SCRIPTS)/status.sh

.PHONY: diff
.SILENT: diff
diff:
	$(SCRIPTS)/diff.sh

.PHONY: tree
.SILENT: tree
tree:
	tree \
		-a \
		-I '.git|.gitignore|.idea|Makefile|README.md|img|import.zsh|util'

.PHONY: start-colima
start-colima:
ifeq ($(UNAME), Darwin)
	@if ! docker info > /dev/null 2>&1; then \
		echo "Container runtime is not running. Starting Colima..."; \
		colima start; \
		echo "Colima is now running."; \
	fi
endif

.PHONY: gitleaks
.SILENT: gitleaks
gitleaks: start-colima
	docker run \
		--rm \
		--name gitleaks \
		--env RUN_LOCAL=true \
		--volume $(shell pwd -P):/tmp \
		zricethezav/gitleaks:latest \
		--source="/tmp" \
		--verbose \
		--redact \
		detect

.PHONY: submodules
submodules:
	git submodule update --init --recursive
