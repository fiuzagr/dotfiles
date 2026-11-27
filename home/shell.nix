{
  ...
}:

let
  legacyBridge = ''
    # Bridge to the dotfiles env registry while legacy modules migrate
    [ -s "$HOME/.dotfilesrc" ] && . "$HOME/.dotfilesrc"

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
    initExtra = legacyBridge;
  };

  programs.zsh = {
    enable = true;
    initContent = legacyBridge;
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
