{
  lib,
  ...
}:

let
  binDir = ../local/bin;
  binFiles = lib.filterAttrs (name: type: type == "regular" && !lib.hasPrefix "." name) (
    builtins.readDir binDir
  );
in
{
  home.sessionPath = [ "\$HOME/.local/bin" ];

  home.file = lib.mapAttrs' (
    name: _:
    lib.nameValuePair ".local/bin/${name}" {
      source = "${binDir}/${name}";
    }
  ) binFiles;
}
