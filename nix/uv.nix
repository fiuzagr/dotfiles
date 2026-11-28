{
  lib,
  pkgs,
  ...
}:

let
  uvZshCompletion = ''
    eval "$(uv generate-shell-completion zsh)"
    eval "$(uvx --generate-shell-completion zsh)"
  '';
  uvBashCompletion = ''
    eval "$(uv generate-shell-completion bash)"
    eval "$(uvx --generate-shell-completion bash)"
  '';
in
{
  home.packages = [
    pkgs.uv
  ];

  programs.bash.initExtra = lib.mkAfter uvBashCompletion;
  programs.zsh.initContent = lib.mkAfter uvZshCompletion;
}
