# Project Structure

**Root:** `/Users/fiuzagr/workspace/fiuzagr/dotfiles` (typically `~/.dotfiles`)

**Updated:** 2026-11-28

## Directory Tree

```
dotfiles/
├── .git/                            # Git repository
├── .specs/                          # Project documentation
├── flake.nix                        # Home Manager flake (nixos-unstable)
├── flake.lock                       # Pinned flake inputs
├── Brewfile                         # Manual brew cask inventory (macOS)
├── setup.sh                         # Single entry point
├── helpers.sh                       # POSIX helpers (log, detection, brew prefix)
├── test.sh                          # Helper tests
├── shml/                            # Terminal markup library (submodule)
├── .gitignore
├── README.md
│
├── home/                            # Home Manager modules
│   ├── default.nix                  # mkHome: system/profile -> homeConfiguration
│   ├── shell.nix                    # bash/zsh, env, aliases, initContent
│   ├── terminal-tools.nix           # starship/atuin/direnv/fzf/zoxide/carapace + pkgs
│   ├── local.nix                    # local/bin scripts -> ~/.local/bin
│   ├── build-tools.nix              # cmake, pkg-config, python3, stow, ...
│   ├── git.nix                      # programs.git + includes
│   ├── gpg.nix                      # gnupg + gpg-agent.conf
│   ├── tmux.nix                     # tmux + ~/.tmux.conf
│   ├── nvim.nix                     # neovim + LazyVim config
│   ├── node.nix                     # nodejs, deno, bun
│   ├── rustup.nix                   # rustup
│   ├── uv.nix                       # uv + completions
│   ├── java.nix                     # JDK 17 + JAVA_HOME
│   ├── opencode.nix                 # opencode + config/skills
│   ├── chrome-devtools.nix          # chromium (Linux) + MCP wrappers
│   ├── fonts.nix                    # nerd-fonts (Linux)
│   └── ghostty.nix                  # ghostty (Linux) + config
│
├── local/bin/                       # Personal scripts (source for home/local.nix)
├── terminal-tools/starship.toml     # Starship config (source)
├── git/                             # gitconfig, gitignore, git_template/ (sources)
├── tmux/config/tmux.conf            # Tmux config (source)
├── nvim/lazyvim/                    # LazyVim lua tree (source)
├── ghostty/config                   # Ghostty config (source)
├── opencode/config/                 # OpenCode config + skills (source)
└── chrome-devtools/bin/             # MCP wrapper scripts (source)
```

## Where Things Live

### Home Manager

- **Flake targets:** `dotfiles-darwin` (aarch64-darwin), `dotfiles-linux-headless`
  and `dotfiles-linux-desktop` (x86_64-linux)
- **Module import:** `home/default.nix` gates GUI modules via `guiModules`
- **Store references:** config sources stay in the repo and are referenced with
  relative store paths from `home/*.nix`

### Git Configuration

- **HM config:** `~/.config/git/config` (includes store gitconfig + personal)
- **Identity:** `~/.config/git/personal` (unmanaged, written by bootstrap)
- **Ignore rules:** `git/gitignore` via store path (`core.excludesfile`)
- **Templates:** `git/git_template/` via store path (`init.templatedir`)

### Runtime State (unmanaged, real directories)

- `~/.config/nvim/lazy-lock.json` (LazyVim)
- `~/.config/opencode/{node_modules,package.json,bun.lock}` (opencode/bun)
- `~/.nvm`, `~/.rustup`, `~/.jenv`, `~/.android` (toolchain state)

## Key Configuration Files

| File | Purpose | Managed By |
|------|---------|------------|
| ~/.config/git/config | Git includes/excludes | home/git.nix |
| ~/.config/git/personal | Git identity (unmanaged) | setup.sh bootstrap |
| ~/.config/starship.toml | Starship prompt | home/terminal-tools.nix |
| ~/.config/nvim/{init.lua,lua} | Neovim config | home/nvim.nix |
| ~/.config/ghostty/config | Ghostty config | home/ghostty.nix |
| ~/.config/opencode/* | OpenCode config | home/opencode.nix |
| ~/.tmux.conf | Tmux config | home/tmux.nix |
| ~/.gnupg/gpg-agent.conf | GPG agent | home/gpg.nix |
| ~/.local/bin/ | Scripts and shims | home/local.nix + shims |
| ~/.zshrc, ~/.bashrc | Shell rc | home/shell.nix |

## Running

```bash
git clone https://github.com/fiuzagr/dotfiles.git ~/.dotfiles
cd ~/.dotfiles
sh setup.sh
```
