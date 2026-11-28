#!/usr/bin/env sh
# shellcheck disable=SC2005 # useless echo?

set -ae

DOTFILES_PATH="$(cd -P -- "$(dirname -- "${0}")" && printf '%s\n' "$(pwd -P)")"
export DOTFILES_PATH

DOTFILESRC_PATH="$HOME/.dotfilesrc"
export DOTFILESRC_PATH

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

LEGACY_MODULES="base homebrew"
GUI_MODULES="devtoys"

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
    printf '%s\n' "fiuzagr-darwin"
  elif has_gui; then
    printf '%s\n' "fiuzagr-linux-desktop"
  else
    printf '%s\n' "fiuzagr-linux-headless"
  fi
}

# Apply the Home Manager configuration for this machine
home_switch() {
  hm_target="$(detect_home_target)"
  log "Home Manager target: $hm_target"
  log "Running home-manager switch (first run may take a while)..."
  if ! nix run "$DOTFILES_PATH"#hm -- \
    switch --flake "$DOTFILES_PATH#$hm_target"; then
    log_error "home-manager switch failed."
    exit 1
  fi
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

# Export OS, shell, and GUI detection
DOTFILES_OS=$(get_os)
export DOTFILES_OS

DOTFILES_SHELL=$(get_shell)
export DOTFILES_SHELL

DOTFILES_HAS_GUI=0
if has_gui; then
  DOTFILES_HAS_GUI=1
fi
export DOTFILES_HAS_GUI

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

if [ $# -eq 0 ]; then
  # (re)create .dotfilesrc while legacy modules register env files
  echo "#!/usr/bin/env sh" >"$HOME/.dotfilesrc"
  to_dotfilesrc "export DOTFILES_PATH=\"$DOTFILES_PATH\""
  to_dotfilesrc "export DOTFILESRC_PATH=\"$DOTFILESRC_PATH\""
  to_dotfilesrc "export DOTFILES_SHELL=\"$DOTFILES_SHELL\""
  to_dotfilesrc "export DOTFILES_HAS_GUI=\"$DOTFILES_HAS_GUI\""
  to_dotfilesrc "alias dotfiles='sh \$DOTFILES_PATH/setup.sh'"

  log
  log "$(hr)"
  log 'Performing FULL setup (home-manager switch + legacy modules)...'
  if [ "$DOTFILES_HAS_GUI" -eq 0 ]; then
    log 'No GUI detected - GUI modules will be skipped'
    log "GUI modules: $GUI_MODULES"
  fi
  log "legacy modules: $LEGACY_MODULES"
  log
else
  if [ ! -f "$DOTFILESRC_PATH" ]; then
    log_error "Please run full setup first (without parameters)"
    exit 1
  fi

  LEGACY_MODULES="$*"

  log
  log "$(hr)"
  log "Performing selective legacy setup: $LEGACY_MODULES"
  log
fi

if [ $# -eq 0 ]; then
  ensure_nix
  home_switch
fi

save_IFS=$IFS
IFS=' '
for MODULE in $LEGACY_MODULES; do
  log
  log "$(hr)"
  log "Performing '$MODULE' module setup..."

  if [ ! -f "$DOTFILES_PATH/$MODULE/setup.sh" ]; then
    log_error "Module '$MODULE' does not exist."
    exit 1
  fi

  if [ "$DOTFILES_HAS_GUI" -eq 0 ]; then
    skip_module=0
    for gm in $GUI_MODULES; do
      if [ "$MODULE" = "$gm" ]; then
        skip_module=1
        break
      fi
    done
    if [ $skip_module -eq 1 ]; then
      log "Skipping GUI module '$MODULE' (no graphical environment)"
      continue
    fi
  fi

  # Execute module in subshell to isolate error handling from set -e
  set +e
  # shellcheck disable=SC1090
  (
    set -e
    . "$DOTFILES_PATH/$MODULE/setup.sh"
  )
  MODULE_EXIT_CODE=$?
  set -e

  if [ $MODULE_EXIT_CODE -ne 0 ]; then
    log_error "Module '$MODULE' setup failed." "$LOG_FILE"
    exit 1
  fi

  # Source module's env file into parent shell so subsequent
  # modules inherit exported variables (e.g. brew PATH from homebrew)
  if [ -f "$DOTFILES_PATH/$MODULE/env" ]; then
    # shellcheck disable=SC1090
    . "$DOTFILES_PATH/$MODULE/env"
  fi
done
IFS=$save_IFS

if [ $# -eq 0 ]; then
  bootstrap_git_identity
  bootstrap_gpg
  bootstrap_rustup
  bootstrap_fonts
  bootstrap_ssh
fi

log
log "$(hr)"
log "$(fgc green)$(e check) Setup done!$(fgc end)"
log "Reopen your terminal"
log "$(hr)"

exit 0
