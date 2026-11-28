# External Integrations

**Analyzed:** 2025-01-28

## Package Managers & Registries

### Homebrew

**Service:** https://brew.sh

**Purpose:** Primary cross-platform package manager for both macOS and Linux

**Implementation:** `homebrew/setup.sh` and `homebrew/env`

**Configuration:**

```sh
# Auto-detects installation location
get_brew_prefix()  # Returns /opt/homebrew, /usr/local, or /home/linuxbrew/.linuxbrew

BREW_PREFIX=$(get_brew_prefix)
eval "$("$BREW_PREFIX"/bin/brew shellenv)"
```

**Authentication:** None (public packages)

**Key packages installed via brew:**

- All primary development tools
- nvim, git, gh, tmux, ghostty
- Starship, atuin, carapace, fzf, ripgrep, bat, eza
- nvm, deno, bun
- Node.js, rustup

**Usage:**

```sh
brew install <package>
brew install --cask <app>
```

### APT (Debian/Ubuntu)

**Service:** Debian/Ubuntu package repositories

**Purpose:** Native package manager for Linux

**Implementation:** `base/setup.sh`

**Configuration:**

```sh
sudo apt update -y
sudo apt install -y build-essential make gcc curl git wget ...
```

**Key packages:**

- Build tools: build-essential, make, gcc, cmake, pkg-config, perl
- System utilities: curl, file, git, unzip, wget, xsel, xclip
- Libraries: libfreetype6-dev, libfontconfig1-dev, libxcb-xfixes0-dev, libxkbcommon-dev

## Programming Language Package Managers

### NPM/Node.js

**Primary:** npm (included with Node.js)

**Alternative:** Bun (faster, included in setup)

**Alternative:** Deno (modern JavaScript runtime)

**Implementation:** `home/node.nix`

**Setup:**

```nix
home.packages = [
  pkgs.nodejs
  pkgs.deno
  pkgs.bun
];
```

**Note:** nvm was dropped (user decision, Nov 2026); Node.js comes from nixpkgs directly. Global npm packages installed under `~/.nvm` are no longer on PATH.

**Usage for opencode:**

```sh
npx --yes skills add <skill-url>
npx --yes @tech-leads-club/agent-skills install
```

### Cargo (Rust)

**Service:** https://crates.io

**Purpose:** Rust package manager

**Implementation:** `home/rustup.nix`

**Setup:**

```nix
home.packages = [ pkgs.rustup ];
```

**Configuration:** Toolchain state stays in `~/.rustup`; the stable toolchain is installed by the setup.sh imperative first-run bootstrap

### UV (Python)

**Service:** https://astral.sh/uv

**Purpose:** Fast Python package manager

**Implementation:** `home/uv.nix`

**Setup:**

```nix
home.packages = [ pkgs.uv ];
```

**Configuration:** dynamic shell completions for bash and zsh are appended to the shell init via `mkAfter`

## Git Integration

### GitHub CLI (gh)

**Service:** https://cli.github.com

**Purpose:** GitHub interactions from terminal

**Implementation:** `home/git.nix`

**Setup:**

```nix
home.packages = [ pkgs.gh ];
```

**Configuration:**

- User name and email in `~/.config/git/personal` (unmanaged, written by the setup.sh imperative phase)
- HM-managed ~/.gitconfig including the dotfiles git config

### Git Configuration

**Implementation:** `home/git.nix`

**Files:**

- `git/gitconfig` - Global git aliases and settings (included via `programs.git.includes`)
- `git/gitignore` - Global ignore patterns (`core.excludesfile`)
- `git/git_template/` - Hooks for all repos (`init.templatedir`)
- `~/.config/git/personal` - Unmanaged identity and signing key include

**Key Aliases:**

- `st` - status
- `co` - checkout
- `br` - branch
- `cm` - commit
- `lg` - log graph
- `remove-merged` - Delete merged branches
- `remove-gone` - Delete branches with gone upstream

**GPG Signing:**

```ini
[commit]
  gpgsign = true
[tag]
  gpgsign = true
```

## OpenCode AI Integration

### OpenCode Service

**Service:** https://opencode.ai

**Purpose:** AI agent for development tasks

**Implementation:** `home/opencode.nix`

**Setup:**

```nix
home.packages = [ pkgs.opencode ];
```

**Configuration:** `opencode/config/` source files are mapped individually into the real `~/.config/opencode/` directory via `xdg.configFile`; `node_modules`, `package.json` and `bun.lock` stay runtime-managed (untracked, installed by opencode/bun)

**Settings:**

```sh
export DISABLE_TELEMETRY=1
```

### AI Agent Skills

**Skills installed via opencode:**

1. **agent-browser** - Browser automation
2. **building-native-ui** - Expo Router UI patterns
3. **expo-api-routes** - Expo backend routing
4. **tlc-spec-driven** - Tech Lead's Club workflow (THIS PROJECT)
5. **playwright-skill** - Playwright test automation
6. **figma** - Figma design integration
7. **figma-implement-design** - Code generation from Figma
8. **skill-creator** - Create custom skills
9. **subagent-creator** - Create specialized agents
10. **technical-design-doc-creator** - TDD generation
11. **coding-guidelines** - Code quality guidelines
12. **docs-writer** - Documentation writing
13. **best-practices** - Web best practices
14. **web-quality-audit** - Performance audits
15. **seo** - SEO optimization
16. **accessibility** - A11y audits
17. **core-web-vitals** - Core Web Vitals optimization
18. **perf-web-optimization** - Performance optimization
19. **perf-lighthouse** - Lighthouse automation
20. **security-best-practices** - Security reviews

**Installation:**

```sh
npx --yes skills add <url> --agent opencode --skill <name>
npx --yes @tech-leads-club/agent-skills install --agent opencode --skill <name>
```

**Configuration:**

All skills stored in `~/.config/opencode/skills/`

Skills support custom workflows and tools for development.

## Development Tools Integration

### Starship Prompt

**Service:** https://starship.rs

**Purpose:** Cross-shell customizable prompt

**Implementation:** `home/terminal-tools.nix`

**Configuration:** `programs.starship` reads `terminal-tools/starship.toml` as the single source of truth.

### Atuin Shell History

**Service:** https://atuin.sh

**Purpose:** Sync and search shell history across machines

**Implementation:** `home/terminal-tools.nix`

**Configuration:** `programs.atuin`

**Features:**

- Fuzzy search history
- Sync across devices
- Optional self-hosting

### Carapace Shell Completion

**Service:** https://github.com/rsteube/carapace

**Purpose:** Unified shell completion system

**Implementation:** `home/terminal-tools.nix`

**Configuration:** `programs.carapace` with `CARAPACE_BRIDGES` in `home.sessionVariables`.

### Direnv

**Service:** https://direnv.net

**Purpose:** Load environment variables from .envrc files

**Implementation:** `home/terminal-tools.nix`

**Configuration:** `programs.direnv` with `nix-direnv` integration.

### FZF (Fuzzy Finder)

**Service:** https://github.com/junegunn/fzf

**Purpose:** Interactive fuzzy search utility

**Implementation:** `home/terminal-tools.nix`

**Configuration:** `programs.fzf` with bash and zsh keybindings and completion.

### Zoxide (Smart cd)

**Service:** https://github.com/ajeetdsouv/zoxide

**Purpose:** Fast directory navigation using frecency

**Implementation:** `home/terminal-tools.nix`

**Configuration:** `programs.zoxide`; the `cd` shim is managed by `home.file` in `home/terminal-tools.nix`.

### Additional Terminal Tools

| Tool | Purpose | Installation |
|------|---------|--------------|
| **eza** | Modern ls replacement | `home.packages` in `home/terminal-tools.nix` |
| **bat** | Modern cat with syntax highlighting | `home.packages` in `home/terminal-tools.nix` |
| **fd** | Modern find replacement | `home.packages` in `home/terminal-tools.nix` |
| **ripgrep** | Modern grep (rg) | `home.packages` in `home/terminal-tools.nix` |
| **tealdeer** | tldr man pages | `home.packages` in `home/terminal-tools.nix` |
| **fastfetch** | System info | `home.packages` in `home/terminal-tools.nix` |
| **yq** | YAML/JSON processor | `home.packages` in `home/terminal-tools.nix` |
| **bbrew** | Homebrew TUI | `home.packages` in `home/terminal-tools.nix` |

## Editor & IDE Integration

### Neovim + LazyVim

**Service:** https://github.com/folke/lazy.nvim

**Purpose:** Modern Vim configuration framework

**Implementation:** `home/nvim.nix`

**Setup:**

```nix
home.packages = [ pkgs.neovim ];
xdg.configFile."nvim/init.lua".source = ../nvim/lazyvim/init.lua;
xdg.configFile."nvim/lua".source = ../nvim/lazyvim/lua;
```

**Configuration:** `nvim/lazyvim/lua/` contains full LazyVim setup; `lazy-lock.json` stays runtime-managed in the real `~/.config/nvim/` directory

### Ghostty Terminal

**Service:** https://ghostty.org/

**Purpose:** Cross-platform GPU-accelerated terminal emulator (macOS + Linux)

**Implementation:** `home/ghostty.nix`

**Setup:**

```nix
home.packages = lib.optionals pkgs.stdenv.hostPlatform.isLinux [ pkgs.ghostty ];
xdg.configFile."ghostty/config".source = ../ghostty/config;
```

**Note:** nixpkgs ghostty 1.4.0 is Linux-only; macOS keeps the brew cask (already in the Brewfile). The config file is HM-managed on both platforms.

## System Integration

### Android SDK

**Service:** https://developer.android.com

**Purpose:** Android development tools

**Implementation:** `android/setup.sh`

**Setup:** Installs Android SDK, emulator, build tools

**Configuration:** `android/env` sets ANDROID_HOME

## Authentication & Security

### GPG/PGP

**Service:** GNU Privacy Guard

**Purpose:** Encryption and signing

**Implementation:** `home/gpg.nix`

**Setup:** `home.packages` installs gnupg; `home.file` manages `~/.gnupg/gpg-agent.conf` (cache TTLs). Key generation and the signing key bootstrap run imperatively in setup.sh.

### SSH

**Service:** Secure Shell

**Purpose:** Remote access and key-based authentication

**Implementation:** `setup.sh` imperative phase (`bootstrap_ssh`)

**Configuration:** SSH key setup and known_hosts management

## External Services (Optional)

### Quotio (macOS only)

**Service:** Menu bar quick action app

**Purpose:** Quick code snippets and text transformations

**Implementation:** inactive (was `opencode/setup.sh`, commented out; not migrated)

**Setup:**

```sh
brew tap nguyenphutrong/tap
brew install --cask quotio
xattr -cr /Applications/Quotio.app
```

### ClipProxyAPI (Linux only)

**Service:** Clipboard proxy for remote access

**Purpose:** Clipboard access in Linux

**Implementation:** inactive (was `opencode/setup.sh`, commented out; not migrated)

**Setup:**

```sh
brew install cliproxyapi
brew services start cliproxyapi
```

## Integration Patterns

### Environment Variable Export Pattern

**All integrations follow:**

```sh
# installation (module/setup.sh)
brew install tool

# configuration & sourcing (module/env)
eval "$(tool init "$DOTFILES_SHELL")"
export CUSTOM_VAR="value"

# registration (module/setup.sh)
to_dotfilesrc ". \"\$DOTFILES_PATH/module/env\""
```

### Configuration Symlink Pattern

```sh
# Create symlink to config
create_symlink "$DOTFILES_PATH/module/config" "$HOME/.config/app"

# Verify symlink created
ls -l ~/.config/app  # Should show -> .../dotfiles/module/config
```

## Configuration Location Summary

| Service | Config Location | Sourced From |
|---------|-----------------|--------------|
| Starship | ~/.config/starship.toml | dotfiles/terminal-tools/ |
| Neovim | ~/.config/nvim/lua | dotfiles/nvim/lazyvim/ |
| Ghostty | ~/.config/ghostty/config | dotfiles/ghostty/ |
| Git | ~/.gitconfig | dotfiles/git/gitconfig |
| OpenCode | ~/.config/opencode | dotfiles/opencode/config |
| Tmux | ~/.config/tmux | dotfiles/tmux/config |
| SSH | ~/.ssh | System default |
