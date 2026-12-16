# My `.files`
`zsh` on macOS.

<p align="center">
    <img src="img/preview.png"/>
</p>

## Dependencies

- [Oh My Zsh](https://github.com/ohmyzsh/ohmyzsh)
- [Powerlevel10k](https://github.com/romkatv/powerlevel10k)
- [LazyVim](https://github.com/LazyVim/LazyVim)

## Laptop setup

`make install` configures a laptop from the checkout. Each step can also run on
its own:

- `install-shell`: Zsh settings, aliases, functions, and completions. Oh My Zsh
  and its optional plugins are used if already installed.
- `install-git`: Shared Git settings and ignore file, plus the SSH signing and
  Bitwarden configuration.
- `install-neovim`: Links the committed LazyVim configuration.
- `install-themes`: Ghostty and CLI themes, bat cache, and Ghostty terminfo if
  Ghostty is installed in `/Applications`.
- `install-cli`: Mise, OpenCode, k9s, Yazi, nano, and Spotify TUI configuration.
- `install-apps` (macOS): agterm, VSCodium, SmartGit, and Rectangle settings.

The installer doesn't install software from package or extension inventories.
Install the applications and tools you want separately. Existing configs that
are replaced are backed up with a `.pre-dotfiles` suffix; the installer stops if
that backup already exists. Existing Neovim directories are left in place.

agterm and SmartGit get local copies of their writable settings on first setup.
Rectangle reads its import file on the next launch; confirm the import if asked.
In agterm, use **Help → Install Agent Status Hooks** to generate the hooks for
that Mac. OpenCode credentials and service state are configured locally.

## Git signing

`make install-git` installs the signing configuration. Repositories under `~/git/personal/`
sign through the Bitwarden desktop SSH agent. Enable the agent on both laptops,
import the personal SSH key as a Bitwarden SSH key item, and keep its public key
as `user.signingKey` in `~/.gitconfig-personal` (alongside your personal email).
The wrapper supports both macOS builds of Bitwarden.

Personal repositories also use Bitwarden for fetches and pushes over SSH. Keep
their SSH remote URLs and register the public key you want to authenticate with
as an **Authentication Key** on GitHub. A **Signing Key** registration alone
doesn't grant repository access. To bootstrap this public checkout before SSH
authentication works, run `git pull --ff-only https://github.com/marcomicera/dotfiles.git zsh`
once; this leaves `origin` unchanged. Run `make install-git` if the config links aren't
already installed on that laptop.

Repositories under `~/git/work/` sign through 1Password. Keep the work email and
public signing key in `~/.gitconfig-work` on the work laptop only. Both identities
use `~/.ssh/allowed_signers` for local signature verification.

## Neovim

With Neovim 0.12+, `ripgrep`, `fd`, `lazygit`, and `tree-sitter-cli` available,
run `make install`, then open `nvim`. If you already have a different Neovim
config, move it aside before running the installer.

On first launch, LazyVim installs the plugins pinned in `nvim/lazy-lock.json`,
and sets up its Tree-sitter parsers and Mason tools. Allow the first launch to
finish downloading and building them; Tree-sitter needs a C compiler (the
Xcode Command Line Tools on macOS). Use `:Lazy restore` if you already have
plugins installed and want to match the lockfile. Select a Nerd Font in your
terminal for plugin icons.

## Terminal theme

The terminal palette follows macOS appearance: **TokyoNight Day** in Light and
**TokyoNight Night** in Dark. `make install-themes` links Ghostty and the CLI
theme files and rebuilds bat's cache. `make install` also installs the app and
editor configuration. Powerlevel10k, colorls, fzf, Glow, K9s, delta, OpenCode,
Spotify TUI and vivid's `LS_COLORS` use the terminal palette. Neovim, lazygit,
bat and Yazi's syntax previews select their own matching variants.

On an existing agterm installation, apply the pair with
`agtermctl theme set --light 'TokyoNight Day' --dark 'TokyoNight Night'`.
agterm stores these slots in its own settings; a fresh install seeds them from
`agterm/settings.json`.

After reverting the theme commit, remove the two dangling `tokyonight_*.tmTheme`
links from `${XDG_CONFIG_HOME:-$HOME/.config}/bat/themes/`, then rerun
`make install-themes` to rebuild bat's cache. Restore the previous agterm pair
with `agtermctl theme set --light 'Modus Operandi' --dark 'Modus Vivendi'`.

The bat and Yazi syntax files come from `extras/sublime` in
[tokyonight.nvim](https://github.com/folke/tokyonight.nvim/tree/cdc07ac78467a233fd62c493de29a17e0cf2b2b6/extras/sublime).

Ghostty can also read other local config files. If the installed theme doesn't
appear, check those files for competing `theme`, `background`, `foreground`, or
`palette` settings.

## References
- [dotfiles.github.io](https://dotfiles.github.io/)
