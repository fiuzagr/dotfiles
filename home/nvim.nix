{
  pkgs,
  ...
}:

{
  home.packages = [
    pkgs.neovim
  ];

  xdg.configFile."nvim/init.lua".source = ../nvim/lazyvim/init.lua;
  xdg.configFile."nvim/lua".source = ../nvim/lazyvim/lua;
}
