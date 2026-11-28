# Architecture

**Pattern:** Declarative Home Manager configuration + imperative stateful bootstrap

**Updated:** 2026-11-28

## High-Level Structure

```
dotfiles/
├── flake.nix             # Home Manager flake (3 targets, hm app, checks, formatter)
├── home/                 # HM modules (default.nix = mkHome)
│   └── <module>.nix      # one module per domain
├── setup.sh              # single entry point (bootstrap + switch + imperative)
├── helpers.sh            # POSIX helpers (log, OS/GUI detection, brew prefix)
├── test.sh               # helper tests
├── Brewfile              # manual brew cask inventory (macOS)
└── [source dirs]/        # config sources referenced from the nix store
```

### Core Concepts

1. **Declarative-first:** packages and configuration are HM modules; repo config
   files are referenced from the store (editing requires a switch).
2. **Three flake targets:** `mkHome { system, profile }` builds
   `dotfiles-darwin`, `dotfiles-linux-headless`, `dotfiles-linux-desktop`.
   GUI modules are gated by profile (`guiModules`), replacing the old
   two-phase headless setup.
3. **Imperative residue:** only stateful/interactive steps remain in setup.sh
   (Xcode CLT, Homebrew, Android SDK, git identity, GPG key, rustup/fonts/ssh
   first-run).
4. **Username from the environment:** `home.username` and `home.homeDirectory`
   are resolved from `USER`/`LOGNAME`/`HOME` at switch time (`--impure` eval);
   nothing user-specific is stored in the repository.

## Data Flow

```
User runs: sh setup.sh
    ↓
ensure_nix (existing install or Determinate installer)
    ↓
nix run .#hm -- switch --flake .#<target>
    ↓ (packages + config deployed atomically)
Imperative phase: CLT → brew → android → git identity → gpg → rustup → fonts → ssh
    ↓
New shell session: HM rc files → sessionVariables → initExtra
    (brew shellenv, Android env, ~/.envrc escape hatch, nix profile)
```

## Key Patterns

### HM Module Pattern

```nix
{
  home.packages = [ pkgs.tool ];
  xdg.configFile."tool/config".source = ../tool/config;
}
```

- Repo config files are referenced via store paths (single source of truth).
- Runtime-written state (e.g. `lazy-lock.json`, `node_modules`) lives in real
  directories managed around the store symlinks.

### Imperative Bootstrap Pattern

```sh
bootstrap_x() {
  is_macos || return 0        # platform gate when needed
  [ -e "$HOME/.state-marker" ] && return 0   # idempotence gate
  ...stateful/interactive work...
}
```

### Shell Environment Pattern

`home/shell.nix` owns sessionVariables, aliases and `initExtra`/`initContent`.
The `~/.envrc` escape hatch keeps user-managed additions outside the flake.
Secrets (`OPENROUTER_API_KEY`) never enter the flake.

## Error Handling Strategy

- setup.sh: `set -ae`, fail-fast, output to `setup.log`, user-facing messages via `log` (fd 3).
- Bootstraps are idempotent and safe to re-run.
- Failed HM switches leave the previous generation active (atomic).
