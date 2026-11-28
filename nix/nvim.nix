{
  pkgs,
  ...
}:

{
  home.packages = [
    pkgs.neovim
  ];

  xdg.configFile."nvim/init.lua".source = ../config/nvim/init.lua;
  xdg.configFile."nvim/lua".source = ../config/nvim/lua;
}
