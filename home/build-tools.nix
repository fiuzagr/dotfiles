{
  gui,
  lib,
  pkgs,
  ...
}:

{
  home.packages = [
    pkgs.cmake
    pkgs.pkg-config
    pkgs.python3
    pkgs.stow
    pkgs.unzip
    pkgs.wget
  ]
  ++ lib.optionals (pkgs.stdenv.hostPlatform.isLinux && gui) [
    pkgs.xsel
    pkgs.xclip
  ];
}
