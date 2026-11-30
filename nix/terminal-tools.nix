{
  pkgs,
  ...
}:

{
  home.packages = [
    pkgs.bat
    pkgs.dig
    pkgs.eza
    pkgs.fastfetch
    pkgs.fd
    pkgs.openssl
    pkgs.ripgrep
    pkgs.rsync
    pkgs.tealdeer
    pkgs.jq
    pkgs.yq
  ];

  home.sessionVariables.CARAPACE_BRIDGES = "zsh,fish,bash,inshellisense";

  home.file.".local/bin/cat".source = "${pkgs.bat}/bin/bat";
  home.file.".local/bin/cd".source = "${pkgs.zoxide}/bin/zoxide";

  programs.starship = {
    enable = true;
    settings = builtins.fromTOML (builtins.readFile ../config/starship.toml);
  };

  programs.atuin.enable = true;

  programs.direnv = {
    enable = true;
    enableBashIntegration = true;
    enableZshIntegration = true;
    nix-direnv.enable = true;
  };

  programs.fzf = {
    enable = true;
    enableBashIntegration = true;
    enableZshIntegration = true;
    historyWidget.command = "";
  };

  programs.zoxide = {
    enable = true;
    enableBashIntegration = true;
    enableZshIntegration = true;
  };

  programs.carapace = {
    enable = true;
    enableBashIntegration = true;
    enableZshIntegration = true;
  };
}
