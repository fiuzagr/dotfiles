# AGENTS.md - Agent Guide for Dotfiles

Cross-platform shell-based dotfiles for macOS & Linux. POSIX sh only. Idempotent scripts.

---

## Quick Reference

### Commands

```bash
sh setup.sh                     # Full setup (Nix bootstrap + HM switch + legacy)
sh setup.sh <module1> <module2> # Selective legacy module setup
sh test.sh                      # Run tests
nix run .#hm -- switch --flake .#fiuzagr-darwin  # Apply HM config directly
nix flake check                 # Evaluate all HM targets
```

### Two-Phase Setup (Headless Servers)

On headless systems (no X11/Wayland), GUI modules are automatically skipped:

- **Phase 1:** `sh setup.sh` — installs all CLI/TUI modules
- **Phase 2:** After adding a desktop, `sh setup.sh fonts ghostty` — installs GUI modules

### Modules

**System:** base, shell, local, fonts, homebrew
**Development:** git, nvim, node, chrome-devtools, rustup, uv, build-tools
**Terminal:** terminal-tools, tmux, ghostty
**GUI (skipped on headless):** fonts, ghostty, devtoys
**Optional:** opencode, android, gpg, ssh, java
**Migration:** modules move to `home/<module>.nix`; the `LEGACY_MODULES` list in setup.sh shrinks per commit

---

## Critical Rules

**POSIX Compliance:**

- `#!/usr/bin/env sh` only
- No bash/zsh features
- `[ ... ]` for conditionals (never `[[ ... ]]`)
- `$()` for command substitution (never backticks)
- No arrays or substring expansion

**Error Handling:**

- `set -ae` always
- Errors to stderr: `>&2`
- `exit 1` for failures, `exit 0` for success
- Check existence before operations

**Naming:**

- Functions: `lowercase_with_underscores`
- Exports: `UPPERCASE_WITH_UNDERSCORES`
- Files: `lowercase-with-hyphens`

**Style:**

- 2-space indentation
- 80-char line limit
- Quote all variables: `"$var"`
- Final newline required

**Documentation:**

- Document functions above definition
- Comment _why_, not _what_

---

## Specs Directory

Load these files as needed:

| File                              | Purpose                                |
| --------------------------------- | -------------------------------------- |
| `.specs/project/PROJECT.md`       | Vision, scope, tech decisions          |
| `.specs/project/STATE.md`         | Progress, known issues, blockers       |
| `.specs/project/ROADMAP.md`       | Planned features, milestones           |
| `.specs/codebase/STACK.md`        | Tools, languages, versions             |
| `.specs/codebase/ARCHITECTURE.md` | Module patterns, dependencies, helpers |
| `.specs/codebase/CONVENTIONS.md`  | Code style, POSIX rules, patterns      |
| `.specs/codebase/STRUCTURE.md`    | Directory tree, file locations         |
| `.specs/codebase/INTEGRATIONS.md` | External APIs, auth, configuration     |
| `.specs/codebase/TESTING.md`      | Test frameworks, coverage, patterns    |

---

## File Locations

| File                      | Purpose          |
| ------------------------- | ---------------- |
| `~/.dotfilesrc`           | Main env exports |
| `~/.bashrc`               | Bash config      |
| `~/.zshrc`                | Zsh config       |
| `~/.gitconfig`            | Git config       |
| `~/.config/nvim/lua`      | Neovim config    |
| `~/.config/starship.toml` | Prompt config    |
| `~/.local/bin/`           | Custom scripts   |
| `~/.dotfiles/setup.log`   | Setup output     |

---

## Module Dependencies

Critical order: `base → shell → local → fonts → homebrew → [others]`

---

Last Updated: 2026-06-08
