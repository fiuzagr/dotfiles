{
  nixpkgs,
  home-manager,
  system,
  profile,
}:

let
  lib = nixpkgs.lib;

  commonModule =
    { pkgs, ... }:
    {
      home.username = "fiuzagr";
      home.homeDirectory =
        if pkgs.stdenv.hostPlatform.isDarwin then "/Users/fiuzagr" else "/home/fiuzagr";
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
