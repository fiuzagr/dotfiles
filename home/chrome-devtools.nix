{
  lib,
  pkgs,
  ...
}:

let
  binDir = ../chrome-devtools/bin;
  binFiles = lib.filterAttrs (name: type: type == "regular" && !lib.hasPrefix "." name) (
    builtins.readDir binDir
  );
in
{
  home.packages = lib.optionals pkgs.stdenv.hostPlatform.isLinux [
    pkgs.chromium
  ];

  home.file =
    lib.mapAttrs' (
      name: _:
      lib.nameValuePair ".local/bin/${name}" {
        source = "${binDir}/${name}";
      }
    ) binFiles
    // lib.optionalAttrs pkgs.stdenv.hostPlatform.isDarwin {
      ".local/bin/google-chrome" = {
        executable = true;
        text = ''
          #!/usr/bin/env sh
          chrome="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
          if [ ! -x "$chrome" ]; then
            echo "Google Chrome app not found at $chrome" >&2
            exit 1
          fi
          exec "$chrome" "$@"
        '';
      };
    };
}
