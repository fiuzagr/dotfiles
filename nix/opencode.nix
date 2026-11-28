{
  pkgs,
  ...
}:

{
  home.packages = [
    pkgs.opencode
  ];

  xdg.configFile."opencode" = {
    source = ../config/opencode;
    recursive = true;
  };
}
