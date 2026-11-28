#!/usr/bin/env sh
# shellcheck disable=SC2005 # useless echo?

set -ae

DOTFILES_PATH="$(cd -P -- "$(dirname -- "${0}")" && printf '%s\n' "$(pwd -P)")"
export DOTFILES_PATH

LOG_FILE="$DOTFILES_PATH/setup.log"
LOG_MAX_SIZE=$((3 * 1024 * 1024)) # 3MB in bytes

# Rotate log if it grows too large
if [ -f "$LOG_FILE" ]; then
  file_size=$(wc -c <"$LOG_FILE")
  if [ "$file_size" -gt "$LOG_MAX_SIZE" ]; then
    mv "$LOG_FILE" "$LOG_FILE.old"
    touch "$LOG_FILE"
  fi
fi

# redirect stdout/stderr to log file
# see https://serverfault.com/a/103569
exec 3>&1 4>&2
trap 'exec 2>&4 1>&3' 0 1 2 3 15
exec 1>>"$LOG_FILE" 2>&1

. "$DOTFILES_PATH/helpers.sh"

NIX_CONFIG="experimental-features = nix-command flakes"
export NIX_CONFIG

# Source the Nix profile when an installation exists on disk
source_nix_profile() {
  if [ -f /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh ]; then
    # shellcheck disable=SC1091
    . /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh
  fi
}

# Install Nix via the Determinate Systems installer when missing
ensure_nix() {
  if command -v nix >/dev/null 2>&1; then
    return 0
  fi
  if [ -x /nix/var/nix/profiles/default/bin/nix ]; then
    log "Using existing Nix installation..."
    source_nix_profile
    if command -v nix >/dev/null 2>&1; then
      return 0
    fi
  fi
  log "Nix not found - installing via Determinate Systems installer..."
  if ! curl --proto '=https' --tlsv1.2 -sSf -L \
    https://install.determinate.systems/nix | sh -s -- install; then
    log_error "Nix installation failed."
    exit 1
  fi
  source_nix_profile
  if ! command -v nix >/dev/null 2>&1; then
    log_error "Nix is still unavailable. Reopen your terminal and retry."
    exit 1
  fi
}

# Resolve the flake target for this machine
detect_home_target() {
  hm_arch="$(uname -m)"
  case "$hm_arch" in
  arm64 | aarch64) hm_arch="aarch64" ;;
  x86_64 | amd64) hm_arch="x86_64" ;;
  *)
    log_error "Unsupported architecture: $hm_arch"
    exit 1
    ;;
  esac
  if is_macos; then
    if [ "$hm_arch" != "aarch64" ]; then
      log_error "Unsupported macOS architecture: $hm_arch"
      exit 1
    fi
    printf '%s\n' "dotfiles-darwin"
  elif has_gui; then
    printf '%s\n' "dotfiles-linux-desktop"
  else
    printf '%s\n' "dotfiles-linux-headless"
  fi
}

# Apply the Home Manager configuration for this machine
home_switch() {
  hm_target="$(detect_home_target)"
  log "Home Manager target: $hm_target"
  log "Running home-manager switch (first run may take a while)..."
  if ! nix run "$DOTFILES_PATH"#hm -- \
    switch --flake "$DOTFILES_PATH#$hm_target" --impure; then
    log_error "home-manager switch failed."
    exit 1
  fi
}

# Install Xcode Command Line Tools when missing (macOS)
bootstrap_clt() {
  is_macos || return 0
  if ! xcode-select -p >/dev/null 2>&1; then
    log "Installing Xcode Command Line Tools..."
    xcode-select --install
    log "Waiting for Xcode Command Line Tools installation..."
    until xcode-select -p >/dev/null 2>&1; do sleep 5; done
    log "Xcode Command Line Tools installation complete"
  else
    log "Xcode Command Line Tools already installed"
  fi
}

# Sync Homebrew with the Brewfile (macOS): install missing entries,
# prune packages no longer declared in the Brewfile
bootstrap_brew() {
  is_macos || return 0
  BREW_PREFIX=$(get_brew_prefix)
  if ! command -v brew >/dev/null 2>&1; then
    log "Installing Homebrew..."
    NONINTERACTIVE=1 bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  else
    log "Homebrew already installed"
  fi
  eval "$("$BREW_PREFIX"/bin/brew shellenv)"

  log "Syncing brew packages from Brewfile..."
  if ! brew bundle --file="$DOTFILES_PATH/Brewfile"; then
    log_error "Failed to sync brew packages from the Brewfile."
    return 1
  fi

  declared="$(
    grep '^cask "' "$DOTFILES_PATH/Brewfile" | cut -d'"' -f2
    grep '^brew "' "$DOTFILES_PATH/Brewfile" | cut -d'"' -f2
  )"

  for cask in $(brew ls --cask); do
    if ! printf '%s\n' "$declared" | grep -qx "$cask"; then
      log "Uninstalling undeclared cask $cask..."
      if ! brew uninstall --cask "$cask" >/dev/null 2>&1; then
        log "Could not uninstall cask $cask; continuing"
      fi
    fi
  done

  for formula in $(brew leaves --installed-on-request); do
    if ! printf '%s\n' "$declared" | grep -qx "$formula"; then
      log "Uninstalling undeclared formula $formula..."
      if ! brew uninstall "$formula" >/dev/null 2>&1; then
        log "Keeping $formula (still required as a dependency)"
      fi
    fi
  done

  log "Removing orphaned brew dependencies..."
  if ! brew autoremove; then
    log_error "brew autoremove failed."
  fi
}

# Install the Android SDK components via sdkmanager (macOS, imperative)
bootstrap_android() {
  is_macos || return 0
  BREW_PREFIX=$(get_brew_prefix)
  ANDROID_HOME="$BREW_PREFIX/share/android-commandlinetools"
  if [ ! -d "$ANDROID_HOME" ]; then
    log 'Installing Android cmdline-tools (brew cask)...'
    brew install --cask android-commandlinetools
  fi
  PATH="$ANDROID_HOME/cmdline-tools/tools/bin:$ANDROID_HOME/platform-tools:$PATH"
  export PATH
  if [ -d "$ANDROID_HOME/platform-tools" ]; then
    log 'Android SDK components already installed.'
    return 0
  fi
  log 'Installing Android SDK components (platform-tools, android-36, build-tools, NDK, emulator)...'
  yes | sdkmanager --licenses >/dev/null 2>&1
  sdkmanager --install "platform-tools" "platforms;android-36" "build-tools;36.0.0"
  sdkmanager --install "ndk;27.0.12077973"
  case "$(uname -m)" in
  arm64 | aarch64) abi="arm64-v8a" ;;
  x86_64 | amd64) abi="x86_64" ;;
  *)
    log_error "Unsupported architecture: $(uname -m)"
    exit 1
    ;;
  esac
  log "Android emulator ABI: $abi"
  sdkmanager --install "emulator" "system-images;android-36;google_apis;$abi"
}

# Interactive Git identity bootstrap writing the unmanaged personal include
bootstrap_git_identity() {
  if [ -s "$HOME/.config/git/personal" ]; then
    return 0
  fi
  if git config --get user.name >/dev/null 2>&1 && \
    git config --get user.email >/dev/null 2>&1; then
    return 0
  fi

  log
  log "Enter your name for GIT:"
  while [ -z "$NAME" ]; do
    IFS= read -r NAME </dev/tty || exit 1
  done

  log "Enter your email OR GitHub username for GIT:"
  while [ -z "$EMAIL" ]; do
    IFS= read -r EMAIL </dev/tty || exit 1
  done
  log

  case "$EMAIL" in
    *@*) ;;
    *) EMAIL="${EMAIL}@users.noreply.github.com" ;;
  esac

  mkdir -p "$HOME/.config/git"
  git config --file "$HOME/.config/git/personal" user.name "$NAME"
  git config --file "$HOME/.config/git/personal" user.email "$EMAIL"
  log "Git identity written to ~/.config/git/personal"
}

# Interactive GPG key bootstrap for Git signing (idempotent)
bootstrap_gpg() {
  GIT_NAME=$(git config --get user.name 2>/dev/null || true)
  GIT_EMAIL=$(git config --get user.email 2>/dev/null || true)
  if [ -z "$GIT_NAME" ] || [ -z "$GIT_EMAIL" ]; then
    log_error "Git identity missing for GPG bootstrap."
    exit 1
  fi

  if ! gpg --list-secret-keys "$GIT_EMAIL" 2>/dev/null | grep -q "sec"; then
    log
    log "Enter a passphrase for your GPG key:"
    _gp_stty=$(stty -g </dev/tty 2>/dev/null)
    stty -echo </dev/tty 2>/dev/null
    IFS= read -r GPG_PASSPHRASE </dev/tty || {
      stty "$_gp_stty" </dev/tty 2>/dev/null
      exit 1
    }
    stty "$_gp_stty" </dev/tty 2>/dev/null
    log
    log "Confirm passphrase:"
    stty -echo </dev/tty 2>/dev/null
    IFS= read -r GPG_PASSPHRASE_CONFIRM </dev/tty || {
      stty "$_gp_stty" </dev/tty 2>/dev/null
      exit 1
    }
    stty "$_gp_stty" </dev/tty 2>/dev/null
    log

    if [ "$GPG_PASSPHRASE" != "$GPG_PASSPHRASE_CONFIRM" ]; then
      log_error "Passphrases do not match."
      exit 1
    fi

    if [ -n "$GPG_PASSPHRASE" ]; then
      _gpg_passphrase_line="Passphrase: $GPG_PASSPHRASE"
    else
      _gpg_passphrase_line="%no-protection"
    fi

    log 'Generating Ed25519 GPG key for Git signing...'
    gpg --batch --generate-key <<EOF
%echo Generating GPG key for Git signing
Key-Type: eddsa
Key-Curve: Ed25519
Key-Usage: cert
Subkey-Type: eddsa
Subkey-Curve: Ed25519
Subkey-Usage: sign
Name-Real: $GIT_NAME
Name-Email: $GIT_EMAIL
Expire-Date: 3y
$_gpg_passphrase_line
%commit
%echo done
EOF

    unset GPG_PASSPHRASE GPG_PASSPHRASE_CONFIRM
    log 'GPG key generated.'
  fi

  mkdir -p "$HOME/.gnupg"
  chmod 700 "$HOME/.gnupg"

  gpgconf --kill gpg-agent 2>/dev/null || true
  gpgconf --launch gpg-agent 2>/dev/null || true

  if ! git config --get user.signingkey >/dev/null 2>&1; then
    SIGNING_KEY=$(gpg --list-secret-keys --with-colons 2>/dev/null \
      | grep '^fpr:' | tail -1 | cut -d: -f10)
    if [ -n "$SIGNING_KEY" ]; then
      git config --file "$HOME/.config/git/personal" \
        user.signingkey "$SIGNING_KEY"
      log "Signing key configured: $SIGNING_KEY"
      log
      log "Add your GPG public key to GitHub for verified commits:"
      log "  gpg --armor --export $SIGNING_KEY"
      log
    fi
  fi
}

# First-run Rust stable toolchain bootstrap (idempotent)
bootstrap_rustup() {
  command -v rustup >/dev/null 2>&1 || return 0
  if [ -d "$HOME/.rustup" ] && \
    [ -n "$(ls "$HOME/.rustup/toolchains" 2>/dev/null)" ]; then
    return 0
  fi
  log 'Installing Rust stable toolchain...'
  rustup update stable
  rustup default stable
}

# First-run Nerd Fonts install for macOS (idempotent)
bootstrap_fonts() {
  is_macos || return 0
  FONTS_DIR="$HOME/Library/Fonts"
  if [ -d "$FONTS_DIR/FiraCode" ] && [ -d "$FONTS_DIR/JetBrainsMono" ]; then
    return 0
  fi
  mkdir -p "$FONTS_DIR"
  log 'Downloading Nerd Fonts (FiraCode, JetBrainsMono)...'
  if [ ! -d "$FONTS_DIR/FiraCode" ]; then
    curl -fL https://github.com/ryanoasis/nerd-fonts/releases/download/v3.4.0/FiraCode.zip \
      -o /tmp/FiraCode.zip
    unzip -o /tmp/FiraCode.zip -d "$FONTS_DIR/FiraCode/"
  fi
  if [ ! -d "$FONTS_DIR/JetBrainsMono" ]; then
    curl -fL https://github.com/ryanoasis/nerd-fonts/releases/download/v3.4.0/JetBrainsMono.zip \
      -o /tmp/JetBrainsMono.zip
    unzip -o /tmp/JetBrainsMono.zip -d "$FONTS_DIR/JetBrainsMono/"
  fi
}

# First-run SSH key bootstrap (idempotent)
bootstrap_ssh() {
  if [ -f "$HOME/.ssh/id_rsa" ]; then
    if is_macos; then
      copy_cmd="pbcopy < ~/.ssh/id_rsa.pub"
    elif is_headless; then
      copy_cmd="cat ~/.ssh/id_rsa.pub"
    else
      copy_cmd="xclip -selection clipboard < ~/.ssh/id_rsa.pub"
    fi
    log "RSA SSH key already exists. Skipping generation."
    log "run '$copy_cmd' to copy public key"
    return 0
  fi
  log 'Generating RSA 4096 SSH key...'
  ssh-keygen -t rsa -b 4096 -N "" -f "$HOME/.ssh/id_rsa"
  if ! is_headless; then
    <"$HOME/.ssh/id_rsa.pub" tee /dev/tty | copy_to_clipboard
  fi
  if is_macos; then
    copy_cmd="pbcopy < ~/.ssh/id_rsa.pub"
  elif is_headless; then
    copy_cmd="cat ~/.ssh/id_rsa.pub"
  else
    copy_cmd="xclip -selection clipboard < ~/.ssh/id_rsa.pub"
  fi
  log
  log "New RSA SSH PUBLIC KEY copied to clipboard !!!"
  log "run '$copy_cmd' to copy it again"
  log
}

dotfiles_update() {
  log
  log "$(hr)"
  log "$(a bold 'Updating dotfiles...')"
  log "$(hr)"

  if ! git -C "$DOTFILES_PATH" rev-parse --git-dir \
    >/dev/null 2>&1; then
    log_error "Not a git repository: $DOTFILES_PATH"
    exit 1
  fi

  if [ -n "$(git -C "$DOTFILES_PATH" status --porcelain)" ]; then
    log_error "Local changes in $DOTFILES_PATH. Commit or stash first."
    exit 1
  fi

  log "Fetching latest changes..."
  if ! git -C "$DOTFILES_PATH" fetch origin >&3 2>&3; then
    log_error "Failed to fetch from remote."
    exit 1
  fi

  log "Pulling (fast-forward only)..."
  if ! git -C "$DOTFILES_PATH" pull --ff-only >&3 2>&3; then
    log_error "Pull failed — branch diverged. Resolve manually."
    exit 1
  fi

  git -C "$DOTFILES_PATH" submodule update --init --recursive \
    2>/dev/null || true

  ensure_nix

  log "Updating flake inputs..."
  if ! nix flake update "$DOTFILES_PATH" >&3 2>&3; then
    log_error "Failed to update flake inputs."
    exit 1
  fi

  log "Applying Home Manager configuration..."
  home_switch

  log
  log "$(fgc green)$(e check) Dotfiles updated!$(fgc end)"
  log
  printf "Re-run full setup now? [y/N]: " >&3
  read -r du_choice || true
  case "$du_choice" in
  y | Y)
    log "Re-running full setup..."
    exec 2>&4 1>&3
    exec sh "$DOTFILES_PATH/setup.sh"
    ;;
  *)
    log "Run 'dotfiles' manually when ready."
    exit 0
    ;;
  esac
}

if [ $# -gt 0 ] && [ "$1" = "update" ]; then
  dotfiles_update
  exit $?
fi

echo "$(hr)"
echo "Setup started at: $(date)"
echo "User: $(whoami)"
echo "System: $(uname -a)"
echo "$(hr)"

log
log "$(hr)"
log "$(a bold 'Running Setup...')"
log "Log file: $LOG_FILE"
log "$(hr)"

ensure_nix
home_switch

# Make bootstrap-time tooling visible (Home Manager profile packages)
if [ -d "$HOME/.nix-profile/bin" ]; then
  export PATH="$HOME/.nix-profile/bin:$PATH"
fi

bootstrap_clt
bootstrap_brew
bootstrap_android
bootstrap_git_identity
bootstrap_gpg
bootstrap_rustup
bootstrap_fonts
bootstrap_ssh

log
log "$(hr)"
log "$(fgc green)$(e check) Setup done!$(fgc end)"
log "Reopen your terminal"
log "$(hr)"

exit 0
