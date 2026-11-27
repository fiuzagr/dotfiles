{
  pkgs,
  ...
}:

{
  home.packages = [
    pkgs.opencode
  ];

  xdg.configFile = {
    "opencode/.gitignore".source = ../opencode/config/.gitignore;
    "opencode/AGENTS.md".source = ../opencode/config/AGENTS.md;
    "opencode/cli.json".source = ../opencode/config/cli.json;
    "opencode/opencode.json".source = ../opencode/config/opencode.json;
    "opencode/package-lock.json".source = ../opencode/config/package-lock.json;
    "opencode/service.json".source = ../opencode/config/service.json;
    "opencode/skills".source = ../opencode/config/skills;
  };
}
