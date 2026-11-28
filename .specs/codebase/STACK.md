# Tech Stack

**Updated:** 2026-11-28

## Core

- **Configuration Management:** Nix Home Manager (flake, nixos-unstable pin)
- **Package Manager:** nixpkgs via `home.packages` (single entry point)
- **Package Manager (macOS only):** Homebrew for casks nix cannot provide (Brewfile)
- **Scripting:** POSIX Shell (sh) for setup.sh, helpers.sh, test.sh

## Shell Configuration

- **Shells:** bash + zsh (HM-managed rc files)
- **Terminal Multiplexer:** tmux
- **Terminal Emulator:** Ghostty (brew cask on macOS, nixpkgs on Linux)
- **Prompt:** Starship
- **Shell History:** Atuin
- **Shell Completion:** Carapace
- **Directory Jumping:** zoxide
- **Environment Loader:** direnv (+ nix-direnv)

## Development Tools

- **Editor:** Neovim (with LazyVim)
- **Version Control:** Git + GitHub CLI (gh)
- **Fuzzy Finder:** fzf
- **Build Tools:** cmake, gcc (Linux), pkg-config, python3

## Language Runtimes

- **Node.js:** nodejs 24 LTS (nixpkgs; nvm dropped Nov 2026)
- **JavaScript:** Deno, Bun
- **Python:** uv
- **Rust:** rustup (toolchain state in `~/.rustup`)
- **Java:** JDK 17 — Zulu via nix on Linux (`JAVA_HOME` set by `nix/java.nix`); temurin@17 cask on macOS with `JAVA_HOME` resolved from `/usr/libexec/java_home` (jenv dropped Nov 2026)

## Terminal Tools (CLI Replacements)

| Traditional | Modern Replacement | Tool |
|-------------|-------------------|------|
| `cat` | `bat` (shim in ~/.local/bin) | terminal-tools |
| `find` | `fd` | terminal-tools |
| `grep` | `ripgrep (rg)` | terminal-tools |
| `cd` | `zoxide` (shim in ~/.local/bin) | terminal-tools |
| `tldr` | `tealdeer` | terminal-tools |
| `uname/sysinfo` | `fastfetch` | terminal-tools |

## AI & Development

- **OpenCode AI Integration:** opencode (nixpkgs) + MCP wrappers (chrome-devtools)
- **Package/Skills Manager:** bun, npx

## Testing & Quality

| Type | Status | Details |
|------|--------|---------|
| Unit Testing | Basic | test.sh for helpers + llm script |
| Flake Evaluation | Yes | `nix flake check` (3 targets + nixfmt) |
| Integration Testing | Manual | real-machine `sh setup.sh` |
| E2E Testing | Not implemented | - |

## System Dependencies

- **macOS:** Xcode Command Line Tools (imperative bootstrap), Homebrew (casks)
- **Linux:** Nix only; the Determinate installer is self-contained
- **Android SDK:** imperative (`sdkmanager` downloads; brew cmdline-tools base)
