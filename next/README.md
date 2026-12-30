# MacBook setup

Set up a new Apple Silicon Mac with nix-darwin and Home Manager.
Run these commands as your normal macOS account, not from a root shell.
Installation and system activation will request administrator access.

## 1. Install Nix and Homebrew

Use the command from the [official Nix macOS instructions](https://nixos.org/download/):

```sh
curl --proto '=https' --tlsv1.2 -L https://nixos.org/nix/install | sh
```

Then use the [official Homebrew installer](https://brew.sh/):

```sh
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

Complete each installer's prompts and printed next steps, then reopen Terminal.

## 2. Clone and build

Git is required, but `ghq` is not. Run `git --version` and finish the Command
Line Tools installation if macOS prompts for it.

Set your Git identity in the private file included by this configuration:

```sh
mkdir -p "$HOME/.config/git"
git config --file "$HOME/.config/git/identity" user.name 'YOUR NAME'
git config --file "$HOME/.config/git/identity" user.email 'YOUR EMAIL'
```

Home Manager manages `~/.gitconfig` with `user.useConfigOnly = true`. If a
temporary `XDG_CONFIG_HOME` hides your identity, Git refuses to guess your
name or email. Use the commands above to edit your private identity.

Both `macbook build` and `macbook switch` check for `~/.config/git/identity`
before starting a Nix build. From the repository root you can also run
`make preflight-next`.

Then clone and build:

```sh
(
  set -eu
  destination="$HOME/ghq/github.com/ttak0422/dotfiles"
  if [ -e "$destination" ] || [ -L "$destination" ]; then
    printf 'Checkout already exists; inspect it before continuing: %s\n' "$destination" >&2
    exit 1
  fi
  mkdir -p "$HOME/ghq/github.com/ttak0422"
  git clone --branch main \
    https://github.com/ttak0422/dotfiles.git "$destination"
  cd "$destination/next"
  ./scripts/macbook build
)
```

This checks out `main` without replacing an existing directory. The script uses
the current account and expects its home at `/Users/<username>`.
With no arguments, `./scripts/macbook` only builds the configuration. It accepts
one action and no extra flags. Use `build` to check a configuration before
activating it. From the repository root, `python3 tests/macbook.py` checks the
wrapper with temporary files and stand-ins for Nix, sudo and Launch Services.

## 3. Apply

After the build succeeds, review the configuration and
`$HOME/ghq/github.com/ttak0422/dotfiles/next/result/activate`, then apply:

```sh
cd "$HOME/ghq/github.com/ttak0422/dotfiles/next" && ./scripts/macbook switch
```

Run the wrapper without `sudo`; it requests privileges when needed. Use the
`next` configuration, not the repository's legacy root flake. If existing files
or applications conflict, inspect them rather than forcing an overwrite.
The full system build and activation on a fresh Mac have not yet been verified.

After activation, the wrapper refreshes the installed Nagi app in Launch
Services so it picks up the new Neovim path. If this step fails, the system
configuration is already active. The wrapper returns the registration
command's exit status and prints the command to retry as your normal user.
Retry just that command. Running `switch` again would repeat activation.
The wrapper skips registration when the app is absent.

## 4. Finish setup

Open Ghostty after applying the configuration; its settings and fonts are included.
Complete application sign-ins and macOS permission prompts as needed.

### C# and F#

Try the SDK before switching with `nix shell .#dotnet` from `next/`.
After switching, open a fresh login shell. The profile includes .NET 11
and 10, with `DOTNET_ROOT` pointing to the same installation as `dotnet`.
Use `dotnet --list-sdks` to check both SDKs and `dotnet fsi` for F#
Interactive. A project's `global.json` can select an installed SDK.

To run a new console project in each language, use an empty directory.

```sh
dotnet new console -lang 'C#' -o CsApp
dotnet run --project CsApp
dotnet new console -lang 'F#' -o FsApp
dotnet run --project FsApp
```

### Track skills for local agents

Home Manager links the same Track and Track Lab skills into `~/.agents/skills`
for Codex and `~/.claude/skills` for Claude Code. Other skills in those directories
stay in place. Remove earlier copies of the same skills before switching, including
any installed through an agent's plugin manager. Install the agent clients separately.

The shell gets the Track CLI, fetch commands and PDF extractor from the same
Nix environment. Neovim uses the same Track revision. To update, run
`nix flake update track track-lab` in `next`, review the lock file and apply the
configuration. Start a fresh login shell and check `track skills` for the core list.

### Neru keyboard navigation

After applying, quit Homerow if it is still running so it does not claim the
same shortcut; apps already installed through Homebrew are left in place. If
Homerow relaunches on login, turn off its login item. Run
`neru doctor` and review the macOS permissions it reports for Neru. Use
Command+Shift+Space for Hints. This configuration does not switch input sources.

### macSKK and the local dictionary server

The MacBook profile starts [yaskkserv2](https://github.com/wachikun/yaskkserv2)
on `127.0.0.1:1178` with the local `SKK-JISYO.L` dictionary and Google lookup
disabled. Home Manager manages one SKK job, `org.nix-community.home.skk-server`,
regardless of which backend is selected.

After applying `next`, open macSKK's input menu → Settings → Dictionary.
Enable **SKKServ**, open its **i** details, and configure:

- Address: **127.0.0.1**
- TCP port: **1178**
- Heading/request encoding: **UTF-8** (requires macSKK 2.18 or newer)
- Response encoding: **UTF-8**

Run **Connection Test**, save the settings, and try converting `てんき` to
`天気`. A connection test alone does not verify the encoding. See the
[official dictionary settings](https://github.com/mtgto/macSKK/blob/main/docs/config/dictionary.md).
Keep your existing learned dictionary.

Azoo remains available: set `dotfiles.skk.useYaskkserv2 = false;` in
`next/hosts/macbook.nix` and apply `next` again. This selects
[azoo-key-skkserv](https://github.com/gitusp/azoo-key-skkserv) without changing
the address, port or encodings in macSKK. Its pinned Apple Silicon CLI
bundles the Zenzai model (about 335 MB at first build). When using Azoo,
you can enable `SKK-JISYO.L` as a file dictionary in macSKK alongside it.

If another process already listens at `127.0.0.1:1178`, the new job logs a
conflict (search for `dotfiles-skk` in Console) without stopping that process.
Stop the conflicting listener yourself; launchd will retry. You can inspect
the job with `launchctl print "gui/$(id -u)/org.nix-community.home.skk-server"`.

Follow the [installation guide](https://github.com/mtgto/macSKK/blob/main/docs/guide/install.md)
to enable macSKK's Hiragana and ABC modes. To use macSKK
as the only input source, follow the [official FAQ](https://github.com/mtgto/macSKK/blob/main/docs/faq.md).
Verify typing and mode switching before removing Apple's input sources. These
input-source changes are manual, not part of `switch`.
