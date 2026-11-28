# Testing Infrastructure

**Updated:** 2026-11-28

## Test Frameworks

| Type | Framework | Status | Location |
|------|-----------|--------|----------|
| **Shell helpers** | None (manual) | Basic | test.sh |
| **Flake evaluation** | nix flake check | Yes | flake.nix |
| **Formatting** | nixfmt | Yes | `nix fmt` |
| **E2E** | None | Manual (`sh setup.sh`) | - |
| **Coverage** | None | No coverage tooling | - |

## Test Organization

**Location:** `test.sh` in project root

**Structure:** Manual validation checks with ✓/✗ output; exits on first failure.

## Current Test Coverage

### POSIX helpers (helpers.sh)

1. `get_os()` - OS detection
2. `is_macos()` / `is_linux()` - platform checks (mutual exclusion)
3. `has_gui()` / `is_headless()` - GUI detection (mutual exclusion)
4. `get_brew_prefix()` - Homebrew prefix resolution

### `local/bin/llm` script

1. Usage message when called without arguments
2. `OPENROUTER_API_KEY` validation error
3. History directory structure under `$HOME/.local/share/llm`
4. `llm_clean_command` markdown/whitespace cleaning
5. `--debug` flag output

### `dotfiles update` validation logic

1. Non-git directory rejection
2. Dirty repository detection
3. Clean repository passes the check

## Flake Checks

`nix flake check` evaluates all three home configurations
(`dotfiles-darwin`, `dotfiles-linux-headless`, `dotfiles-linux-desktop`) and
builds their activation packages on the current system. `nix fmt` enforces
nixfmt formatting; run `nix fmt . -- --check` to verify without writing.

## Running

```shell
sh test.sh        # helper + llm tests
nix flake check   # all targets
nix fmt . -- --check
```
