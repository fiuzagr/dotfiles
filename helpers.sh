#!/usr/bin/env sh

. "$DOTFILES_PATH/shml"

log() {
  echo "$*" >&3
  return
}

log_error() {
  log
  log "$(hr)"
  log "$(fgc red)$(e x) Error: $1 $(fgc end)"
  if [ "$2" != "" ]; then
    log "See $2 for details."
  fi
  log "$(hr)"
}

copy_to_clipboard() {
  if is_macos; then
    pbcopy
  else
    xclip -selection clipboard
  fi
}

# Get current operating system
# Returns: "darwin" on macOS, "linux" on Linux, "unknown" otherwise
# Usage: os=$(get_os)
get_os() {
  go_uname=$(uname -s)
  case "$go_uname" in
  Darwin*)
    echo "darwin"
    ;;
  Linux*)
    echo "linux"
    ;;
  *)
    echo "unknown"
    ;;
  esac
  return
}

# Check if running on macOS
# Returns: 0 (success) on macOS, 1 otherwise
# Usage: if is_macos; then ...; fi
is_macos() {
  im_os=$(get_os)
  if [ "$im_os" = "darwin" ]; then
    return 0
  else
    return 1
  fi
}

# Check if running on Linux
# Returns: 0 (success) on Linux, 1 otherwise
# Usage: if is_linux; then ...; fi
is_linux() {
  il_os=$(get_os)
  if [ "$il_os" = "linux" ]; then
    return 0
  else
    return 1
  fi
}

# Check if a graphical environment is available
# Returns: 0 (success) if GUI is present, 1 otherwise
# Usage: if has_gui; then ...; fi
has_gui() {
  if is_macos; then
    return 0
  fi
  case "$XDG_SESSION_TYPE" in
    x11|wayland) return 0 ;;
  esac
  [ -n "$DISPLAY" ] && return 0
  return 1
}

is_headless() {
  if has_gui; then
    return 1
  else
    return 0
  fi
}

# Get the Homebrew installation prefix for this platform
# Returns: /opt/homebrew or /usr/local on macOS, /home/linuxbrew/.linuxbrew on Linux
get_brew_prefix() {
  if is_macos; then
    if [ -d "/opt/homebrew" ]; then
      echo "/opt/homebrew"
    else
      echo "/usr/local"
    fi
  else
    echo "/home/linuxbrew/.linuxbrew"
  fi
}
