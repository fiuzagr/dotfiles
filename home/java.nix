{
  pkgs,
  ...
}:

{
  home.packages = [
    pkgs.jdk17
  ];

  home.sessionVariables.JAVA_HOME = "${pkgs.jdk17.home}";

  home.sessionPath = [ "${pkgs.jdk17.home}/bin" ];
}
