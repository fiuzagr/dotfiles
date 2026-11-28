{
  lib,
  pkgs,
  ...
}:

let
  isLinux = pkgs.stdenv.hostPlatform.isLinux;
in
{
  home.packages = lib.optionals isLinux [
    pkgs.jdk17
  ];

  home.sessionVariables = lib.optionalAttrs isLinux {
    JAVA_HOME = "${pkgs.jdk17.home}";
  };

  home.sessionPath = lib.optionals isLinux [ "${pkgs.jdk17.home}/bin" ];
}
