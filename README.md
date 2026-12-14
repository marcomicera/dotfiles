# My `.files`
`zsh` on macOS.

<p align="center">
    <img src="img/preview.png"/>
</p>

## Manual imports

- Rectangle (into [`.config/rectangle/RectangleConfig.json`](.config/rectangle/RectangleConfig.json))

## Dependencies

- [Oh My Zsh](https://github.com/ohmyzsh/ohmyzsh)
- [Powerlevel10k](https://github.com/romkatv/powerlevel10k)
- [The Ultimate vimrc](https://github.com/amix/vimrc)
- [LazyVim](https://github.com/LazyVim/LazyVim)

## Git signing

`make sync` installs the signing configuration. Repositories under `~/git/personal/`
sign through the Bitwarden desktop SSH agent. Enable the agent on both laptops,
import the personal SSH key as a Bitwarden SSH key item, and keep its public key
as `user.signingKey` in `~/.gitconfig-personal` (alongside your personal email).
The wrapper supports both macOS builds of Bitwarden.

Personal repositories also use Bitwarden for fetches and pushes over SSH. Keep
their SSH remote URLs and register the public key you want to authenticate with
as an **Authentication Key** on GitHub. A **Signing Key** registration alone
doesn't grant repository access. To bootstrap this public checkout before SSH
authentication works, run `git pull --ff-only https://github.com/marcomicera/dotfiles.git zsh`
once; this leaves `origin` unchanged. Run `make sync` if the config links aren't
already installed on that laptop.

Repositories under `~/git/work/` sign through 1Password. Keep the work email and
public signing key in `~/.gitconfig-work` on the work laptop only. Both identities
use `~/.ssh/allowed_signers` for local signature verification.

## References
- [dotfiles.github.io](https://dotfiles.github.io/)
