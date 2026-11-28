{
  description = "fiuzagr dotfiles - Home Manager configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
    }:
    let
      systems = [
        "aarch64-darwin"
        "x86_64-linux"
      ];
      forAllSystems = nixpkgs.lib.genAttrs systems;
    in
    {
      homeConfigurations = {
        "dotfiles-darwin" = import ./nix {
          inherit nixpkgs home-manager;
          system = "aarch64-darwin";
          profile = "darwin";
        };
        "dotfiles-linux-headless" = import ./nix {
          inherit nixpkgs home-manager;
          system = "x86_64-linux";
          profile = "linux-headless";
        };
        "dotfiles-linux-desktop" = import ./nix {
          inherit nixpkgs home-manager;
          system = "x86_64-linux";
          profile = "linux-desktop";
        };
      };

      apps = forAllSystems (system: {
        hm = {
          type = "app";
          program = "${home-manager.packages.${system}.home-manager}/bin/home-manager";
          meta.description = "Run home-manager";
        };
      });

      checks = {
        aarch64-darwin.dotfiles-darwin = self.homeConfigurations."dotfiles-darwin".activationPackage;
        x86_64-linux.dotfiles-linux-headless =
          self.homeConfigurations."dotfiles-linux-headless".activationPackage;
        x86_64-linux.dotfiles-linux-desktop =
          self.homeConfigurations."dotfiles-linux-desktop".activationPackage;
      };

      formatter = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        pkgs.writeShellScriptBin "formatter" ''
          if [ "$#" -eq 0 ]; then
            if [ -d .git ]; then
              set -- $(git ls-files '*.nix')
            else
              set -- $(find . -name '*.nix' -not -path './.git/*')
            fi
          fi
          exec "${pkgs.nixfmt}/bin/nixfmt" "$@"
        ''
      );
    };
}
