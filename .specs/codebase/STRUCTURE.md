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
├── shml                               # Terminal markup library (sourced script)
├── .gitignore
├── README.md
│
├── nix/                               # Home Manager modules
│   ├── default.nix                    # mkHome: system/profile -> homeConfiguration
│   ├── shell.nix                      # bash/zsh, env, aliases, initContent
│   ├── terminal-tools.nix             # starship/atuin/direnv/fzf/zoxide/carapace + pkgs
│   ├── local.nix                      # bin/ scripts -> ~/.local/bin
│   ├── build-tools.nix                # cmake, gcc (Linux), pkg-config, python3, ...
│   ├── git.nix                        # programs.git + includes
│   ├── gpg.nix                        # gnupg + gpg-agent.conf
│   ├── tmux.nix                       # tmux + ~/.tmux.conf
│   ├── nvim.nix                       # neovim, tree-sitter CLI + LazyVim
│   ├── node.nix                       # nodejs, deno, bun
│   ├── rustup.nix                     # rustup
│   ├── uv.nix                         # uv + completions
│   ├── java.nix                       # JDK 17 (Linux) + JAVA_HOME
│   ├── opencode.nix                   # opencode + config/skills
│   ├── chrome-devtools.nix            # chromium (Linux) + google-chrome shim
│   ├── fonts.nix                      # nerd-fonts (Linux)
│   └── ghostty.nix                    # ghostty (Linux) + config
│
├── bin/                               # executables: personal scripts, MCP
│                                      #   wrappers, hopencode (source for
│                                      #   nix/local.nix -> ~/.local/bin)
├── config/                            # config sources (per app where a tree)
│   ├── gitconfig                      # git config (included by programs.git)
│   ├── gitignore                      # global excludesfile
│   ├── git_template/                  # init.templatedir (hooks)
│   ├── ghostty                        # Ghostty config (source)
│   ├── starship.toml                  # Starship config (source)
│   ├── tmux.conf                      # Tmux config (source)
│   ├── nvim/                          # LazyVim lua tree (source)
│   └── opencode/                      # OpenCode config + skills (source)
```

## Where Things Live

### Home Manager

- **Flake targets:** `dotfiles-darwin` (aarch64-darwin), `dotfiles-linux-headless`
  and `dotfiles-linux-desktop` (x86_64-linux)
- **Module import:** `nix/default.nix` gates GUI modules via `guiModules`
- **Store references:** config sources stay in the repo and are referenced with
  relative store paths from `nix/*.nix`

### Git Configuration

- **HM config:** `~/.config/git/config` (includes store gitconfig + personal)
- **Identity:** `~/.config/git/personal` (unmanaged, written by bootstrap)
- **Ignore rules:** `config/gitignore` via store path (`core.excludesfile`)
- **Templates:** `config/git_template/` via store path (`init.templatedir`)

### Runtime State (unmanaged, real directories)

- `~/.config/nvim/lazy-lock.json` (LazyVim)
- `~/.config/opencode/{node_modules,package.json,bun.lock}` (opencode/bun)
- `~/.nvm`, `~/.rustup`, `~/.jenv`, `~/.android` (toolchain state)

## Key Configuration Files

| File | Purpose | Managed By |
|------|---------|------------|
| ~/.config/git/config | Git includes/excludes | nix/git.nix |
| ~/.config/git/personal | Git identity (unmanaged) | setup.sh bootstrap |
| ~/.config/starship.toml | Starship prompt | nix/terminal-tools.nix |
| ~/.config/nvim/{init.lua,lua} | Neovim config | nix/nvim.nix |
| ~/.config/ghostty/config | Ghostty config | nix/ghostty.nix |
| ~/.config/opencode/* | OpenCode config | nix/opencode.nix |
| ~/.tmux.conf | Tmux config | nix/tmux.nix |
| ~/.gnupg/gpg-agent.conf | GPG agent | nix/gpg.nix |
| ~/.local/bin/ | Scripts and shims | nix/local.nix + shims |
| ~/.zshrc, ~/.bashrc | Shell rc | nix/shell.nix |

## Running

```bash
git clone https://github.com/fiuzagr/dotfiles.git ~/.dotfiles
cd ~/.dotfiles
sh setup.sh
```
