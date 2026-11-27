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
        "fiuzagr-darwin" = import ./home {
          inherit nixpkgs home-manager;
          system = "aarch64-darwin";
          profile = "darwin";
        };
        "fiuzagr-linux-headless" = import ./home {
          inherit nixpkgs home-manager;
          system = "x86_64-linux";
          profile = "linux-headless";
        };
        "fiuzagr-linux-desktop" = import ./home {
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
        aarch64-darwin.fiuzagr-darwin = self.homeConfigurations."fiuzagr-darwin".activationPackage;
        x86_64-linux.fiuzagr-linux-headless =
          self.homeConfigurations."fiuzagr-linux-headless".activationPackage;
        x86_64-linux.fiuzagr-linux-desktop =
          self.homeConfigurations."fiuzagr-linux-desktop".activationPackage;
      };

      formatter = forAllSystems (system: nixpkgs.legacyPackages.${system}.nixfmt);
    };
}
