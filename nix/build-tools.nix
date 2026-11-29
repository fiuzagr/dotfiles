{
  gui,
  lib,
  pkgs,
  ...
}:

{
  home.packages = [
    pkgs.cmake
    pkgs.gnumake
    pkgs.pkg-config
    pkgs.python3
    pkgs.unzip
    pkgs.wget
  ]
  ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux [
    pkgs.gcc
  ]
  ++ lib.optionals (pkgs.stdenv.hostPlatform.isLinux && gui) [
    pkgs.xsel
    pkgs.xclip
  ];
}
