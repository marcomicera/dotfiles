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

## Running agents from the phone

Paseo is an npm global ([`npm/globals.txt`](npm/globals.txt)), not a cask. Its
desktop app is not needed for this setup.

- **paseo** runs a local daemon the phone reaches through `relay.paseo.sh`, with the client
  at `app.paseo.sh`. The CLI has no autostart, so
  [`launchd/sh.paseo.daemon.plist`](launchd/sh.paseo.daemon.plist) runs `paseo start` at login.

The binary lives in the prefix of whichever node mise has active, which is why
[`mise/config.toml`](mise/config.toml) pins one. Bumping that pin moves the prefix, so
reinstall the global afterwards.

## References
- [dotfiles.github.io](https://dotfiles.github.io/)
