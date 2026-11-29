# AGENTS.md - Agent Guide for Dotfiles

Nix Home Manager dotfiles for macOS (Apple Silicon) & Linux. POSIX sh for scripts.

---

## Quick Reference

### Commands

```bash
sh setup.sh                       # Full setup (Nix bootstrap + HM switch + imperative)
sh setup.sh update                # git pull + nix flake update + switch
nix flake check                   # Evaluate all HM targets
sh test.sh                        # Run tests
```

**Apply HM config only via `sh setup.sh` (or `sh setup.sh update`).**
Never run `nix run .#hm -- switch ...` directly: it fails with
`USER is "dev", expected "dotfiles"` — setup.sh handles the correct
activation context.

### Migration

All declarative configuration lives in `nix/*.nix`, imported by
`nix/default.nix` (`mkHome`: system + profile → homeConfiguration).
Stateful/interactive steps are imperative bootstrap functions in `setup.sh`.

---

## Critical Rules

**POSIX Compliance (setup.sh, helpers.sh, test.sh):**

- `#!/usr/bin/env sh` only
- No bash/zsh features
- `[ ... ]` for conditionals (never `[[ ... ]]`)
- `$()` for command substitution (never backticks)
- No arrays or substring expansion

**Nix:**

- One module per domain in `nix/`; import it from `nix/default.nix`
- GUI-gated modules go into `guiModules` (skipped on `linux-headless`)
- Reference repo config files from the store (`../<dir>/file`), never copy them
- Run `nix fmt` (nixfmt) and `nix flake check` before committing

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

---

## Specs Directory

Load these files as needed:

| File                              | Purpose                                |
| --------------------------------- | -------------------------------------- |
| `.specs/project/PROJECT.md`       | Vision, scope, tech decisions          |
| `.specs/project/STATE.md`         | Progress, known issues, blockers       |
| `.specs/project/ROADMAP.md`       | Planned features, milestones           |
| `.specs/codebase/STACK.md`        | Tools, languages, versions             |
| `.specs/codebase/ARCHITECTURE.md` | HM module patterns, bootstrap flow     |
| `.specs/codebase/CONVENTIONS.md`  | Code style, POSIX rules, patterns      |
| `.specs/codebase/STRUCTURE.md`    | Directory tree, file locations         |
| `.specs/codebase/INTEGRATIONS.md` | External APIs, auth, configuration     |
| `.specs/codebase/TESTING.md`      | Test frameworks, coverage, patterns    |

---

## File Locations

| File                            | Purpose                     |
| ------------------------------- | --------------------------- |
| `~/.config/home-manager/`       | HM-managed files (store)    |
| `~/.config/git/personal`        | Git identity (unmanaged)    |
| `~/.config/nvim/`               | Neovim config (real dir)    |
| `~/.config/starship.toml`       | Prompt config (store)       |
| `~/.local/bin/`                 | Scripts (store-managed)     |
| `~/.dotfiles/setup.log`         | Setup output                |

---

Last Updated: 2026-11-28
