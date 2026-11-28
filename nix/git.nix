{
  pkgs,
  ...
}:

{
  home.packages = [
    pkgs.gh
    pkgs.gnupg
  ];

  programs.git = {
    enable = true;
    includes = [
      { path = ../config/gitconfig; }
      { path = "~/.config/git/personal"; }
    ];
    settings = {
      core.excludesfile = "${../config/gitignore}";
      init.templatedir = "${../config/git_template}";
    };
  };
}
