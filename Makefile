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
	$(MAKE) sync NO_GIT_INFO=1
	$(MAKE) import NO_GIT_INFO=1
	$(MAKE) status
	$(MAKE) diff

define install_link
	install_link() { \
		source="$$1"; \
		target="$$2"; \
		if [ -L "$$target" ] && [ "$$(readlink "$$target")" = "$$source" ] || [ "$$source" -ef "$$target" ]; then \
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
	$(MAKE) install-shell
	$(MAKE) install-git
	$(MAKE) install-neovim
	$(MAKE) install-themes
	$(MAKE) install-cli
	$(MAKE) install-apps

.PHONY: install-shell
install-shell:
	@set -e; $(install_link) \
	repo="$(DOTFILES_DIR)"; \
	for name in .aliases .completions .functions .fzf.zsh .hushlogin .zshrc; do \
		install_link "$$repo/zsh/$$name" "$$HOME/$$name" backup; \
	done; \
	for completion in "$$repo"/.oh-my-zsh/completions/*.zsh; do \
		install_link "$$completion" "$${XDG_CONFIG_HOME:-$$HOME/.config}/zsh/completions/$${completion##*/}" backup; \
	done

.PHONY: install-git
install-git:
	@set -e; $(install_link) \
	install_link "$(DOTFILES_DIR)/git/.gitconfig" "$$HOME/.gitconfig" backup; \
	for name in ignore signing-personal.conf signing-work.conf bitwarden-ssh-sign; do \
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
	for name in bat/config bat/themes/tokyonight_day.tmTheme bat/themes/tokyonight_night.tmTheme \
		colorls/dark_colors.yaml fzf/config glow/glow.yml glow/ansi.json \
		k9s/skins/tokyonight.yaml lazygit/config.yml vivid/ansi.ls_colors yazi/theme.toml; do \
		install_link "$$repo/.config/$$name" "$$config_dir/$$name" backup; \
	done; \
	for name in tokyonight-day.yazi tokyonight-night.yazi; do \
		install_link "$$repo/.config/yazi/flavors/$$name" "$$config_dir/yazi/flavors/$$name"; \
	done; \
	if command -v bat >/dev/null; then \
		bat cache --build >/dev/null; \
	fi; \
	ghostty_terminfo='/Applications/Ghostty.app/Contents/Resources/terminfo'; \
	if [ -d "$$ghostty_terminfo" ] && command -v infocmp >/dev/null && command -v tic >/dev/null; then \
		if entry=$$(TERMINFO="$$ghostty_terminfo" infocmp -x xterm-ghostty); then \
			mkdir -p "$$HOME/.terminfo"; \
			printf '%s\n' "$$entry" | tic -x -o "$$HOME/.terminfo" -; \
		fi; \
	fi

.PHONY: install-cli
install-cli:
	@set -e; $(install_link) \
	repo="$(DOTFILES_DIR)"; \
	config_dir="$${XDG_CONFIG_HOME:-$$HOME/.config}"; \
	install_link "$$repo/.nanorc" "$$HOME/.nanorc" backup; \
	for name in config.toml config.work.toml; do \
		install_link "$$repo/mise/$$name" "$$config_dir/mise/$$name" backup; \
	done; \
	for name in k9s/config.yaml k9s/plugins.yaml k9s/views.yaml k9s/node-util \
		yazi/init.lua yazi/keymap.toml yazi/yazi.toml; do \
		install_link "$$repo/.config/$$name" "$$config_dir/$$name" backup; \
	done; \
	install_link "$$repo/spotify-tui/config.yml" "$$config_dir/spotify-tui/config.yml" backup; \
	for name in cli.json plugins/terminal-title/tui.js plugins/agterm-v2/tui.js; do \
		install_link "$$repo/opencode/$$name" "$$config_dir/opencode/$$name" backup; \
	done

.PHONY: install-apps
install-apps:
ifeq ($(UNAME), Darwin)
	@set -e; $(install_link) \
	repo="$(DOTFILES_DIR)"; \
	for name in ghostty.conf hooks.conf keymap.conf restore-denylist.conf scripts/close-pane.sh; do \
		install_link "$$repo/agterm/$$name" "$$HOME/.config/agterm/$$name" backup; \
	done; \
	for name in settings.json keybindings.json; do \
		install_link "$$repo/codium/$$name" "$$HOME/Library/Application Support/VSCodium/User/$$name" backup; \
	done; \
	install_link "$$repo/bin/sm" "$$HOME/bin/sm" backup; \
	install_link "$$repo/git/smartgit/smartgit.vmoptions" "$$HOME/Library/Preferences/SmartGit/smartgit.vmoptions" backup; \
	sh "$(SCRIPTS)/install-app-settings.sh" "$$repo"
endif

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
