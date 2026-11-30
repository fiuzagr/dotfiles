{
  nixpkgs,
  home-manager,
  system,
  profile,
}:

let
  lib = nixpkgs.lib;

  commonModule =
    { pkgs, lib, ... }:
    let
      username =
        let
          user = builtins.getEnv "USER";
          login = builtins.getEnv "LOGNAME";
        in
        if user != "" then
          user
        else if login != "" then
          login
        else
          "dotfiles";
      homeDirectory =
        let
          home = builtins.getEnv "HOME";
        in
        if home != "" then
          home
        else if pkgs.stdenv.hostPlatform.isDarwin then
          "/Users/${username}"
        else
          "/home/${username}";
    in
    {
      home.username = lib.mkDefault username;
      home.homeDirectory = lib.mkDefault homeDirectory;
      home.stateVersion = "25.05";
      home.backupFileExtension = "backup";
    };

  gui = profile != "linux-headless";

  cliModules = [
    ./build-tools.nix
    ./chrome-devtools.nix
    ./extras.nix
    ./git.nix
    ./gpg.nix
    ./java.nix
    ./local.nix
    ./node.nix
    ./nvim.nix
    ./opencode.nix
    ./shell.nix
    ./ssh.nix
    ./terminal-tools.nix
    ./tmux.nix
    ./uv.nix
  ];

  guiModules = lib.optionals (profile != "linux-headless") [
    ./fonts.nix
    ./ghostty.nix
  ];
in
home-manager.lib.homeManagerConfiguration {
  pkgs = nixpkgs.legacyPackages.${system};
  extraSpecialArgs = {
    inherit gui;
  };
  modules = [ commonModule ] ++ cliModules ++ guiModules;
}
