{
  pkgs,
  ...
}:

{
  home.packages = [
    pkgs.neovim
    pkgs.tree-sitter
  ];

  xdg.configFile."nvim/init.lua".source = ../config/nvim/init.lua;
  xdg.configFile."nvim/lua".source = ../config/nvim/lua;
}
