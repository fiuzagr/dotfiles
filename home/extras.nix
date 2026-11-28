{
  lib,
  pkgs,
  ...
}:

{
  nixpkgs.config.allowUnfreePredicate = pkg: builtins.elem (lib.getName pkg) [ "bearer" ];

  home.packages = [
    pkgs.ast-grep
    pkgs.awscli2
    pkgs.bearer
    pkgs.ffmpeg
    pkgs.go
    pkgs.go-task
    pkgs.ghostscript
    pkgs.lazygit
    pkgs.luarocks
    pkgs.tfenv
    pkgs.tree-sitter
    pkgs.watchman
  ];
}
