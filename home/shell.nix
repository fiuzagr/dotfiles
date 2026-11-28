{
  ...
}:

let
  extraInit = ''
    # Homebrew (macOS casks remain brew-managed)
    if [ -d "/opt/homebrew" ]; then
      eval "$(/opt/homebrew/bin/brew shellenv)"
    elif [ -d "/usr/local/Homebrew" ]; then
      eval "$(/usr/local/bin/brew shellenv)"
    fi

    # Android SDK (imperative, brew cmdline-tools)
    if [ -d "/opt/homebrew/share/android-commandlinetools" ]; then
      ANDROID_HOME="/opt/homebrew/share/android-commandlinetools"
    elif [ -d "/usr/local/share/android-commandlinetools" ]; then
      ANDROID_HOME="/usr/local/share/android-commandlinetools"
    fi
    if [ -n "$ANDROID_HOME" ]; then
      ANDROID_USER_HOME="$HOME/.android"
      PATH="$ANDROID_HOME/cmdline-tools/tools/bin:$PATH"
      PATH="$ANDROID_HOME/emulator:$PATH"
      PATH="$ANDROID_HOME/platform-tools:$PATH"
      export ANDROID_USER_HOME ANDROID_HOME PATH
    fi

    # Escape hatch for user-managed environment additions
    [ -s "$HOME/.envrc" ] && . "$HOME/.envrc"

    # Source the Nix profile when installed
    if [ -e '/nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh' ]; then
      . '/nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh'
    fi
  '';
in
{
  home.sessionVariables = {
    COLORTERM = "truecolor";
    EDITOR = "nvim";
    XDG_CONFIG_HOME = "\$HOME/.config";
    XDG_CACHE_HOME = "\$HOME/.cache";
    XDG_DATA_HOME = "\$HOME/.local/share";
    XDG_STATE_HOME = "\$HOME/.local/state";
  };

  home.shellAliases = {
    vim = "nvim";
    tmux = "tmux -2";
  };

  programs.bash = {
    enable = true;
    initExtra = extraInit;
  };

  programs.zsh = {
    enable = true;
    initContent = extraInit;
    history = {
      path = "\$HOME/.zsh_history";
      size = 10000;
      save = 10000;
      append = true;
      ignoreDups = true;
      share = true;
    };
  };
}
