{
  ...
}:

let
  extraInit = ''
    # Homebrew (macOS casks remain brew-managed; appended as fallback
    # after nix so nixpkgs binaries always take precedence)
    if [ -d "/opt/homebrew" ]; then
      HOMEBREW_PREFIX="/opt/homebrew"
      HOMEBREW_CELLAR="/opt/homebrew/Cellar"
      HOMEBREW_REPOSITORY="/opt/homebrew"
      PATH="$PATH:/opt/homebrew/bin:/opt/homebrew/sbin"
    elif [ -d "/usr/local/Homebrew" ]; then
      HOMEBREW_PREFIX="/usr/local"
      HOMEBREW_CELLAR="/usr/local/Cellar"
      HOMEBREW_REPOSITORY="/usr/local"
      PATH="$PATH:/usr/local/bin:/usr/local/sbin"
    fi
    export HOMEBREW_PREFIX HOMEBREW_CELLAR HOMEBREW_REPOSITORY PATH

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

    # JAVA_HOME from the macOS JVM registry (temurin cask; the nix JDK
    # is Linux-only and never registers with java_home)
    if [ -x /usr/libexec/java_home ]; then
      JAVA_HOME="$(/usr/libexec/java_home 2>/dev/null)" && export JAVA_HOME
    fi

    # Escape hatch for user-managed environment additions
    [ -s "$HOME/.envrc" ] && . "$HOME/.envrc"

    # Source the Nix profile when installed
    if [ -e '/nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh' ]; then
      . '/nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh'
    fi

    # Ensure the nix profile takes precedence over Homebrew
    if [ -d "$HOME/.nix-profile/bin" ]; then
      PATH="$HOME/.nix-profile/bin:$PATH"
      export PATH
    fi

    if [ -t 0 ] || [ -t 1 ]; then
      GPG_TTY="$(tty 2>/dev/null)"
      [ -n "$GPG_TTY" ] && export GPG_TTY
    fi

    if [ -n "$ZSH_VERSION" ]; then
      zle -N fzf-history-widget 2>/dev/null &&
        bindkey '^[r' fzf-history-widget
    fi
    if [ -n "$BASH_VERSION" ]; then
      bind -m emacs-standard '"\er": "\C-e \C-u\C-y\ey\C-u`__fzf_history__`\e\C-e\C-\e("' 2>/dev/null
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
