# Project State

**Last Updated:** 2026-11-27

## Current Session Status

- **Status:** Feature implemented: LLM Command Generator
- **Task:** Completed implementation of `llm` CLI tool
- **Progress:** All tasks done, tests passing, documentation updated

## Key Decisions

1. **POSIX Shell:** Maintaining pure POSIX sh compatibility (no bashisms)
   - Reason: Portability across different systems and shells
   - Impact: Cannot use bash/zsh-specific features

2. **Homebrew First:** Prefer Homebrew over native package managers
   - Reason: Consistency between macOS and Linux
   - Impact: Requires Homebrew installation as first step

3. **Module-Based Architecture:** Each tool/feature in its own directory
    - Reason: Easy to enable/disable, test, and maintain
    - Impact: Some duplication (each module has setup.sh + env)

4. **Ghostty Terminal:** Migration from Alacritty to Ghostty
    - Reason: Ghostty is cross-platform (macOS + Linux) with better Rust-based architecture
    - Impact: Removed Alacritty module, updated documentation and module ordering

5. **LLM Command Generator:** Using OpenRouter API (not Ollama)
    - Reason: OpenRouter provides access to multiple LLM providers with single API
    - Impact: Requires `OPENROUTER_API_KEY` environment variable, no local LLM dependency
    - Default model: `anthropic/claude-3.5-sonnet` (best balance for command generation)

## Known Issues & TODOs

- [ ] test.sh needs expansion to cover more helpers.sh functions
- [ ] Missing documentation for individual modules
- [ ] No dry-run mode for setup.sh
- [ ] Limited error recovery in setup process
- [ ] OpenCode skills installation needs improvement (hardcoded npx commands)
- [x] **DONE:** Implement `llm` command generator (spec at `.specs/features/llm/`)

## Decisions to Make

- **Module Ordering:** Current order in setup.sh line 60 is critical - should document dependencies
- **Environment Variables:** Should centralize common exports across modules
- **Testing Framework:** Consider using shunit2 or bats for shell testing

## Session Notes

### Analysis Summary

Explored complete codebase structure:

**Total Modules:** 20+
- Core: base, shell, local, fonts, homebrew
- Development: git, node, rustup, uv, nvim
- Tools: terminal-tools, tmux, ghostty
- Optional: devtoys, opencode, android, gpg, ssh

**Key Files:**
- setup.sh (114 lines) - Main orchestrator
- helpers.sh (285 lines) - Core utilities
- test.sh (99 lines) - Basic test suite

**Architecture Pattern:** Modular setup system
- Each module has: setup.sh + optional env file
- Main setup.sh sources individual module scripts
- Order-dependent (homebrew must run before node, etc.)

**Tech Stack Identified:**
- POSIX shell (sh)
- Homebrew + apt package managers
- npm, Cargo, uv, etc. for language package managers
- Git integration with opencode

## Recent Changes (Nov 2026)

- **Phase 0 (Home Manager migration):** Removed the `docker`, `flatpak` and `alacritty` modules and updated all references (setup.sh, README, Brewfile, specs). Docker and Flatpak are out of project scope; Alacritty was unused.
- **Phase 1 foundation:** Added `flake.nix` + `nix/` skeleton (mkHome, three targets, `.#hm` app) and rewrote the setup.sh bootstrap: Determinate Nix install, `home-manager switch`, then the `LEGACY_MODULES` list.
- **Phase 1 terminal-tools:** Migrated to `nix/terminal-tools.nix` (starship/atuin/direnv/fzf/zoxide/carapace modules, nixpkgs packages, cat/cd shims); removed the legacy setup and env, kept `starship.toml` as the single source of truth.
- **Phase 1 shell:** Migrated to `nix/shell.nix` (programs.bash/zsh, sessionVariables, shellAliases); `initExtra` bridges to `.dotfilesrc` for remaining legacy env files, keeps the `~/.envrc` escape hatch and sources the Nix profile; removed the `to_shell_rc` injection from setup.sh.
- **Phase 1 local:** Migrated to `nix/local.nix` (`builtins.readDir ../bin` maps tracked scripts into `~/.local/bin`, `sessionPath` added); fixed missing exec bits on `ssh-tunnel`/`stop-process`; dotfiles like `.gitignore` and untracked local scripts are no longer linked.
- **Phase 1 build-tools:** Migrated to `nix/build-tools.nix` (cmake, pkg-config, python3, stow, unzip, wget; xsel/xclip on Linux GUI via `gui` extraSpecialArg). The legacy X11/graphics libs (freetype, fontconfig, libxcb, libxkbcommon) were intentionally not carried over per plan.
- **Phase 1 git:** Migrated to `nix/git.nix` (programs.git with includes for the store-managed gitconfig and the unmanaged `~/.config/git/personal`, excludesfile/templatedir via store paths, gh + gnupg packages). Git identity and GPG keygen/signing-key bootstrap moved to imperative functions in setup.sh; the identity and signing key now live in `~/.config/git/personal` instead of the HM-managed ~/.gitconfig.
- **Phase 1 gpg:** Migrated to `nix/gpg.nix` (gnupg package, declarative `~/.gnupg/gpg-agent.conf` with the legacy cache TTLs); keygen/signing-key bootstrap remains imperative in setup.sh.
- **Phase 1 tmux:** Migrated to `nix/tmux.nix` (tmux package, `~/.tmux.conf` from the store-managed `config/tmux.conf`).
- **Phase 1 nvim:** Migrated to `nix/nvim.nix` (neovim package, `xdg.configFile` for init.lua and lua from the store; `lazy-lock.json` stays runtime-managed in the real config directory).
- **Decision change (user, Nov 2026):** nvm and jenv are absent from nixpkgs; instead of vendoring, version managers were dropped (re-opens plan decision 6). Node.js comes from nixpkgs directly; JAVA_HOME is fixed to the nix JDK home. Global npm packages under `~/.nvm` and `~/.jenv` state become unused.
- **Phase 1 node:** Migrated to `nix/node.nix` (nodejs 24 LTS, deno, bun from nixpkgs; no shell init, no first-run bootstrap).
- **Phase 1 rustup:** Migrated to `nix/rustup.nix` (rustup package); stable toolchain bootstrap moved to the setup.sh imperative phase (first-run only).
- **Phase 1 uv:** Migrated to `nix/uv.nix` (uv package; dynamic bash/zsh completions verified working and appended to the shell init via `mkAfter`).
- **Phase 1 java:** Migrated to `nix/java.nix` (jdk17 = Zulu on darwin, flat layout verified: `JAVA_HOME` fixed to the nix store home, JDK `bin` added via `sessionPath`; jenv dropped per the Nov 2026 decision, `~/.jenv` state becomes unused).
- **Phase 1 opencode:** Migrated to `nix/opencode.nix` (opencode package from nixpkgs; tracked config files and the skills tree mapped individually via `xdg.configFile` into a real `~/.config/opencode/` — a whole-dir store symlink would be read-only and break runtime `node_modules` installs; `node_modules`/`package.json`/`bun.lock` stay runtime-managed, untracked). The inactive Quotio/ClipProxyAPI blocks were not migrated.
- **First real switch (Nov 28):** Switch succeeded after removing legacy non-store symlinks (HM refuses to back up symlinks pointing outside the store: `nvim/lua`, `starship.toml`, `.tmux.conf`, `bin` shims) and migrating the opencode runtime state (`node_modules`/`package.json`/`bun.lock`) from the repo into the real `~/.config/opencode`. HM writes its git config to `~/.config/git/config` (XDG); the legacy `~/.gitconfig` coexists and still provides identity/signing key, so the interactive identity bootstrap skips. `build-tools.nix` now uses `stdenv.hostPlatform.isLinux`.
- **chrome-devtools pulled forward from Wave 2 (Nov 28):** the brew `chromium` cask was disabled (Gatekeeper, 2026-09-01), killing the legacy module and the plan's fallback. nixpkgs chromium turned out Linux-only in current unstable (the plan's darwin verification is outdated). Migration: chromium from nixpkgs on Linux; on darwin a managed `~/.local/bin/google-chrome` shim wraps the already-installed Google Chrome app (the legacy wrappers detect it via PATH). `chrome-devtools-mcp` is actively used by opencode.json, so the wrappers must stay working.
- **Phase 2 fonts:** Migrated to `nix/fonts.nix` (nerd-fonts 3.5.0 fira-code/jetbrains-mono from nixpkgs, GUI-gated). nixpkgs fonts do not surface in CoreText on macOS with standalone HM, so darwin keeps the plan's imperative fallback: `bootstrap_fonts` in setup.sh re-creates the legacy wget-zip install into `~/Library/Fonts` (idempotent, skipped when the fonts are present).
- **Phase 2 ghostty:** Migrated to `nix/ghostty.nix` (ghostty from nixpkgs on Linux, GUI-gated; `~/.config/ghostty/config` HM-managed on both platforms). nixpkgs ghostty 1.4.0 is Linux-only (`meta.platforms`), so macOS keeps the brew cask — second forced deviation from the plan's Wave 2, same pattern as chromium.
- **Phase 3 ssh:** The module was purely imperative; its ssh-keygen RSA 4096 flow moved verbatim to `bootstrap_ssh` in the setup.sh imperative phase. The `ssh/` directory is gone.
- **Phase 3 android (decision):** The SDK flow is `sdkmanager`-driven (runtime downloads of platform-tools, android-36, build-tools 36.0.0, NDK 27, emulator + system image) — exactly the case the plan routes to the imperative approach. `bootstrap_android` (macOS only, matching current behavior) runs the cask + sdkmanager flow; `ANDROID_HOME`/`ANDROID_USER_HOME`/PATH entries moved to `nix/shell.nix` initContent. No nix migration attempted.
- **Phase 3 teardown (Nov 28):** setup.sh reached its final shape (Nix bootstrap → target detection → `home-manager switch` → imperative phase: CLT, brew, android, git identity, GPG, rustup, fonts, ssh). Deleted: `base/` (CLT moved to bootstrap; Linux build deps died with brew-on-Linux), `homebrew/` (brew install moved to bootstrap; Brewfile moved to repo root as the manual cask inventory), `android/`, `test-module/`, the `LEGACY_MODULES`/selective-run mechanism and `~/.dotfilesrc` (env lives in `nix/shell.nix` now). helpers.sh trimmed to the surviving helpers plus `get_brew_prefix`; test.sh trimmed accordingly. Docs (README, AGENTS.md, specs) refreshed to the final architecture.
- **Post-teardown cleanup pending (user):** brew formulae shadowed by nixpkgs equivalents (git, gh, gnupg, starship, atuin, etc.) can be uninstalled from brew; `~/.dotfilesrc` is inert and can be deleted; `~/.nvm`/`~/.jenv` state is unused after the version-manager decision.
- **PATH precedence fix (Nov 28, user report):** the brew shellenv `eval` in initContent prepended `/opt/homebrew/bin` AFTER the HM session PATH, so brew binaries shadowed the nix ones ("everything went back to brew"). Replaced with a brew APPEND (`PATH="$PATH:..."` + explicit `HOMEBREW_*` exports) and a final `~/.nix-profile/bin` re-prepend: nix always wins, brew is fallback.
- **Brewfile trimmed to casks only (Nov 28, user report):** all formulae and taps removed; the 12 CLI leftovers (ast-grep, awscli, bearer, ffmpeg, go, go-task, ghostscript, lazygit, luarocks, tfenv, watchman, tree-sitter) migrated to `nix/extras.nix` from nixpkgs (`tree-sitter` attr provides the CLI; `tree-sitter-cli` does not exist on darwin). `bootstrap_brew` now runs `brew bundle` with the casks-only Brewfile.
- **Full brew inventory sweep (Nov 28):** compared `brew leaves` (57) and installed casks (30) against nix and the Brewfile. 17 more formulae migrated to `nix/extras.nix` (ansible, binaryen, cocoapods, crane, fastlane, grpcurl, imagemagick via `imagemagickBig`, lima + `lima-additional-guestagents`, mole, opentofu, rbenv, rtk, tailscale, tofu-ls, wasm-pack, websocat, wireguard-tools); 34 formulae became uninstall candidates (shadowed by nix); `a2ps`/`curl`/`double-conversion`/`rust` left out (vestigial or redundant); all 13 installed-but-unlisted casks added to the Brewfile, including `temurin@17` (the only JVM registered with macOS `java_home` — the nix Zulu does not register). Brew is now macOS-only casks + temurin; zero formulae.
- **Flake target rename (Nov 28):** home configurations renamed from the `fiuzagr-` prefix to the generic `dotfiles-` prefix (`dotfiles-darwin`, `dotfiles-linux-headless`, `dotfiles-linux-desktop`); `setup.sh` target detection and all docs updated accordingly. Username/homeDirectory remain `fiuzagr`.
- **Dynamic username (Nov 28):** `home.username`/`home.homeDirectory` are no longer hardcoded. They resolve from the environment at switch time (`USER`/`LOGNAME`/`HOME`) via `mkDefault` + `--impure` eval — the same mechanism HM itself used for `stateVersion < 20.09` (`modules/home-environment.nix`). Pure eval (`nix flake check`) falls back to `dotfiles` and a platform-derived home so checks stay pure. `setup.sh` passes `--impure` to the home-manager switch; direct switches must pass it too.
- **Ctrl-R split (Nov 28, user decision):** atuin is the sole owner of Ctrl-R. `programs.fzf.historyWidget.command = ""` makes HM export `FZF_CTRL_R_COMMAND=""`, and fzf 0.75's key-bindings skip its Ctrl-R binding when that variable is empty (verified in the store script; the eval warning about the conflict disappears). fzf history is rebound to Alt-R in `nix/shell.nix` initContent: zsh via `zle -N fzf-history-widget` + `bindkey '^[r'`, bash via the same emacs-standard macro fzf itself uses for Ctrl-R.
- **macOS Alt fix (Nov 28):** `macos-option-as-alt = true` in `config/ghostty` so Alt-R (fzf history) and Alt-C (fzf cd) reach the shell as meta keys; Option no longer inserts characters like ®/©. Chosen over the surgical `keybind = opt+r=text:\x1br` alternative and over moving fzf history to a Ctrl key.

- **Tool inventory trimmed (Nov 28, user decision):** removed from `nix/extras.nix` (ast-grep, bearer, binaryen, crane, go, go-task, lazygit, tree-sitter, watchman, grpcurl, imagemagickBig, lima + lima-additional-guestagents, mole, rbenv, tailscale, wasm-pack, websocat, wireguard-tools) along with the now-unused `allowUnfreePredicate` for bearer; removed `stow` from `nix/build-tools.nix` and `bbrew` from `nix/terminal-tools.nix`. Brewfile: dropped antigravity-cli, nordvpn, notion, session-manager-plugin, slack, utm (temurin@17 kept: it is the macOS JVM registered with `java_home`, while the nix Zulu is now Linux-only). `JAVA_HOME` on macOS is resolved from `/usr/libexec/java_home` in `nix/shell.nix`; on Linux it comes from `nix/java.nix`. `setup.sh` no longer relies on `brew bundle --cleanup` (the switch was disabled upstream with no replacement): `bootstrap_brew` now installs via `brew bundle`, then explicitly uninstalls installed casks and requested formulae not declared in the Brewfile and finishes with `brew autoremove`, making the Brewfile authoritative.

## Recent Changes (Feb 2025)

- **LLM Command Generator Implemented:** Created `bin/llm` script with OpenRouter API integration, confirmation prompts, clipboard support, and command history
- **LLM Command Generator Planning:** Created spec-driven documentation at `.specs/features/llm/` with spec.md, design.md, and tasks.md
- **Terminal Migration:** Migrated from Alacritty to Ghostty as default terminal emulator
- **Nvim Plugins Activated:** Enabled `diagram.nvim` and `image.nvim` plugins in LazyVim configuration
- **Simplified Alacritty Setup:** Removed Linux-specific update-alternatives code from alacritty/setup.sh
- **Updated Module Order:** Ghostty now replaces Alacritty in setup.sh execution order

## Blockers

None currently identified - project is in active development phase.

## Next Steps (After This Session)

1. **Immediate:** Test `llm` command with real OpenRouter API key
2. **Short-term:** Document each module in README
3. **Medium-term:** Expand test coverage with proper shell test framework
4. **Long-term:** Build community feedback loop for module improvements
