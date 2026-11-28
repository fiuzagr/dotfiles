{
  lib,
  pkgs,
  ...
}:

{
  home.packages = [
    pkgs.ansible
    pkgs.awscli2
    pkgs.fastlane
    pkgs.ffmpeg
    pkgs.ghostscript
    pkgs.luarocks
    pkgs.tfenv
    pkgs.opentofu
    pkgs.rtk
    pkgs.tofu-ls
  ]
  ++ lib.optionals pkgs.stdenv.hostPlatform.isDarwin [
    pkgs.cocoapods
  ];
}
