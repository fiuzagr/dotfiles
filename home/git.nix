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
      { path = ../git/gitconfig; }
      { path = "~/.config/git/personal"; }
    ];
    settings = {
      core.excludesfile = "${../git/gitignore}";
      init.templatedir = "${../git/git_template}";
    };
  };
}
