# ~/.dotfiles

Dotfiles managed with [Nix Home Manager](https://nix-community.github.io/home-manager/) for macOS (Apple Silicon) and Linux.

<!--toc:start-->

- [~/.dotfiles](#dotfiles)
  - [Vision](#vision)
  - [Quick Start](#quick-start)
  - [What Setup Does](#what-setup-does)
  - [Updating](#updating)
  - [Rollback](#rollback)
  - [Tech Stack](#tech-stack)
  - [Managed Configuration](#managed-configuration)
  - [Imperative Bootstrap](#imperative-bootstrap)
  - [Prerequisites](#prerequisites)
  - [Testing](#testing)
  - [Repository Layout](#repository-layout)

<!--toc:end-->

## Vision

This repository provides a **reproducible development environment** that reduces new machine setup from hours to minutes. Packages and configuration are declarative (Nix), atomic and rollback-able (Home Manager generations); only truly stateful or interactive steps remain imperative.

**For:** Developers who want the same environment on macOS and Linux with one command.

---

## Quick Start

```shell
git clone https://github.com/fiuzagr/dotfiles.git ~/.dotfiles
cd ~/.dotfiles
sh setup.sh
exec $SHELL
```

That is the only command. On a fresh machine it installs Nix (Determinate Systems installer), applies the Home Manager configuration and runs the imperative bootstrap.

The username and home directory are read from the environment at switch
time (`USER`/`LOGNAME`/`HOME`) — no per-user configuration is stored in
the repository, so any user on any machine can run the same flake.

---

## What Setup Does

`sh setup.sh` (no arguments) runs, in order:

1. **Nix bootstrap** — uses an existing Nix install or installs it via the
   [Determinate Systems installer](https://zero-to-nix.com) (macOS + any Linux distro, flakes enabled).
2. **Target detection** — `get_os` + `has_gui` + `uname -m` pick the flake target:
   `dotfiles-darwin`, `dotfiles-linux-headless` or `dotfiles-linux-desktop`.
3. **Home Manager switch** — `nix run .#hm -- switch --flake .#<target>` installs
   all packages and deploys all managed configuration atomically.
4. **Imperative bootstrap** — stateful/interactive steps only (see below).

---

## Updating

```shell
dotfiles update
```

or `sh setup.sh update`: git pull (`--ff-only`) → `nix flake update` → `home-manager switch` → optional full re-run.

Configuration edits require `sh setup.sh` (or a direct switch) to take effect —
that is the trade-off for atomic generations.

---

## Rollback

```shell
home-manager generations        # list generations
home-manager switch --rollback  # or activate a previous generation
```

Every switch is atomic: a failed switch leaves the previous generation active.
Files replaced during activation are preserved with a `.backup` extension.

---

## Tech Stack

| Component              | Technology       | Details                                 |
| ---------------------- | ---------------- | --------------------------------------- |
| **Configuration**      | Nix Home Manager | flake, `nixpkgs` nixos-unstable pin     |
| **Packages**           | nixpkgs          | single entry point via `home.packages`  |
| **Language (scripts)** | POSIX Shell (sh) | no bash/zsh-specific features           |
| **Homebrew**           | macOS only       | casks nix cannot provide (see Brewfile) |

---

## Managed Configuration

All declarative configuration lives in `nix/*.nix`, imported by `nix/default.nix`:

| Module                | Provides                                                                                                                  |
| --------------------- | ------------------------------------------------------------------------------------------------------------------------- |
| `shell.nix`           | bash/zsh, session variables, aliases, zsh history, brew shellenv, Android env, `~/.envrc` escape hatch                    |
| `terminal-tools.nix`  | starship, atuin, direnv + nix-direnv, fzf, zoxide, carapace, eza/fd/ripgrep/bat/tealdeer/jq/yq/fastfetch, cat/cd shims    |
| `local.nix`           | `bin/` scripts (personal, MCP wrappers, `hopencode`) mapped into `~/.local/bin`                                          |
| `build-tools.nix`     | cmake, gcc (Linux), pkg-config, python3, unzip, wget (+ xsel/xclip on Linux GUI)                                          |
| `git.nix`             | git with included config, gh, gnupg                                                                                       |
| `gpg.nix`             | gnupg, `~/.gnupg/gpg-agent.conf`                                                                                          |
| `tmux.nix`            | tmux + `~/.tmux.conf`                                                                                                     |
| `nvim.nix`            | neovim, tree-sitter CLI + LazyVim config                                                                                  |
| `node.nix`            | nodejs LTS, deno, bun                                                                                                     |
| `rustup.nix`          | rustup                                                                                                                    |
| `uv.nix`              | uv + dynamic completions                                                                                                  |
| `java.nix`            | JDK 17 (Zulu, Linux only; macOS uses the temurin@17 cask)                                                                  |
| `opencode.nix`        | opencode + config/skills                                                                                                  |
| `chrome-devtools.nix` | chromium (Linux), `google-chrome` shim (macOS)                                                                            |
| `fonts.nix`           | nerd-fonts (Linux)                                                                                                        |
| `ghostty.nix`         | ghostty (Linux) + config (both platforms)                                                                                 |

Source files referenced by the store (`config/`, `bin/`) stay in the repository as the single source of truth.

---

## Imperative Bootstrap

Stateful/interactive steps run from `setup.sh` after the switch:

- **Xcode Command Line Tools** (macOS, waits for install)
- **Homebrew** (macOS, for casks in `Brewfile`: ghostty, devtoys, android-commandlinetools, personal apps)
- **Android SDK** (macOS: brew cmdline-tools + `sdkmanager` installs — platform-tools, android-36, build-tools, NDK, emulator)
- **Git identity** → `~/.config/git/personal` (unmanaged file included by the HM git config)
- **GPG key** (Ed25519, only if missing) + signing key
- **Rust stable** toolchain (first run)
- **Nerd Fonts** (macOS: wget-zip into `~/Library/Fonts`, first run — nix fonts do not surface in CoreText)
- **SSH key** (RSA 4096, only if missing)

`OPENROUTER_API_KEY` (used by `bin/llm`) stays a manually-set environment variable and never enters the flake.

---

## Prerequisites

**macOS:** internet connection, administrator access (sudo).
Xcode CLT, Nix and Homebrew are installed automatically.

**Linux:** internet connection, `sudo` access, `curl` or `wget`.
Nix is installed automatically; GUI modules are skipped automatically on
headless systems via the `linux-headless` target.

---

## Testing

```shell
sh test.sh           # surviving POSIX helpers + llm script
nix flake check      # evaluates all three targets + formatting
```

---

## Repository Layout

```
dotfiles/
├── flake.nix            # Home Manager flake (3 targets, hm app, checks, formatter)
├── flake.lock           # pinned inputs
├── nix/                 # Home Manager modules (default.nix = mkHome)
├── Brewfile             # manual brew cask inventory (macOS)
├── setup.sh             # single entry point (nix bootstrap + switch + imperative)
├── helpers.sh           # POSIX helpers used by setup.sh
├── test.sh              # helper tests
├── shml                 # terminal markup library (sourced by helpers.sh)
├── bin/                 # executables: personal scripts, MCP wrappers, hopencode
├── config/              # config sources (deployed by the nix/ modules)
│   ├── gitconfig        # git config (included by programs.git)
│   ├── gitignore        # global excludesfile
│   ├── git_template/    # init.templatedir (hooks)
│   ├── ghostty          # ghostty config
│   ├── starship.toml    # starship prompt
│   ├── tmux.conf        # tmux config
│   ├── nvim/            # LazyVim lua tree
│   └── opencode/        # opencode config + skills
└── README.md
```

---

## License

[![CC0](https://licensebuttons.net)](https://creativecommons.org)

To the extent possible under law, **fiuzagr** has waived all copyright and related or neighboring rights to **fiuzagr/dotfiles**. See the [LICENSE](LICENSE) file for details.
