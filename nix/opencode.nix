{
  pkgs,
  ...
}:

{
  home.packages = [
    pkgs.opencode
  ];

  xdg.configFile = {
    "opencode/.gitignore".source = ../config/opencode/.gitignore;
    "opencode/AGENTS.md".source = ../config/opencode/AGENTS.md;
    "opencode/cli.json".source = ../config/opencode/cli.json;
    "opencode/opencode.json".source = ../config/opencode/opencode.json;
    "opencode/service.json".source = ../config/opencode/service.json;
    "opencode/skills".source = ../config/opencode/skills;
  };
}
