{
  pkgs,
  ...
}:

{
  home.packages = [
    pkgs.nodejs
    pkgs.deno
    pkgs.bun
  ];
}
