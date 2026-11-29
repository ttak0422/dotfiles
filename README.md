# dotfiles

## Platform support

macOS is supported on Apple Silicon (`aarch64-darwin`) only.
Intel macOS (`x86_64-darwin`) is no longer supported; the flake excludes it and no longer provides Intel Darwin package sets or extra-platform configuration.
The Linux host configuration targets `x86_64-linux`.

## Legacy macOS setup

The root Makefile requires `ALLOW_LEGACY_DARWIN=1` for legacy macOS targets
before it runs any prerequisites or fetches Nix inputs. For the next-generation
setup, use `./next/scripts/macbook build` or `./next/scripts/macbook switch` instead.

For a Mac intentionally kept on the legacy setup, Homebrew and its taps are
pinned by `nix-homebrew`; update the pins with
`make ALLOW_LEGACY_DARWIN=1 update-homebrew`, then run
`make ALLOW_LEGACY_DARWIN=1 apply-nix-darwin` to build and activate them.
Updating `flake.lock` alone does not change the active Homebrew installation.

Activation upgrades the packages declared in `nix/modules/darwin/brew.nix`.
VS Code is included even though its cask supports automatic updates. Packages
outside that list are preserved (`cleanup = "none"`).

VS Code extensions are managed separately. Run `code --update-extensions` to
update installed extensions, then reload VS Code to use them.

Legacy Neovim and Neovide use SlackBuf with OAuth only. Make
`SLACKBUF_OAUTH_CLIENT_ID` available to the editor process with your approved
Slack app's public Client ID, then run `:SlackBuf`. The next-generation setup
is unchanged.

## Next-generation setup

The isolated MacBook configuration lives in [next/](next/README.md).
