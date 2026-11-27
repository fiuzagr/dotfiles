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

  cliModules = [
    ./local.nix
    ./shell.nix
    ./terminal-tools.nix
  ];

  guiModules = lib.optionals (profile != "linux-headless") [ ];
in
home-manager.lib.homeManagerConfiguration {
  pkgs = nixpkgs.legacyPackages.${system};
  modules = [ commonModule ] ++ cliModules ++ guiModules;
}
