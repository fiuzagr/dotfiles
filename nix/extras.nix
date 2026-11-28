{
  lib,
  pkgs,
  ...
}:

{
  nixpkgs.config.allowUnfreePredicate = pkg: builtins.elem (lib.getName pkg) [ "bearer" ];

  home.packages = [
    pkgs.ast-grep
    pkgs.ansible
    pkgs.awscli2
    pkgs.bearer
    pkgs.binaryen
    pkgs.crane
    pkgs.ffmpeg
    pkgs.go
    pkgs.go-task
    pkgs.ghostscript
    pkgs.lazygit
    pkgs.luarocks
    pkgs.tfenv
    pkgs.tree-sitter
    pkgs.watchman
    pkgs.grpcurl
    pkgs.imagemagickBig
    pkgs.lima
    pkgs.lima-additional-guestagents
    pkgs.mole
    pkgs.opentofu
    pkgs.rbenv
    pkgs.rtk
    pkgs.tailscale
    pkgs.tofu-ls
    pkgs.wasm-pack
    pkgs.websocat
    pkgs.wireguard-tools
  ]
  ++ lib.optionals pkgs.stdenv.hostPlatform.isDarwin [
    pkgs.cocoapods
  ];
}
