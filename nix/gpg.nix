{
  pkgs,
  ...
}:

{
  home.packages = [
    pkgs.gnupg
    pkgs.pinentry-curses
  ];

  home.file.".gnupg/gpg-agent.conf".text = ''
    pinentry-program ${pkgs.pinentry-curses}/bin/pinentry-curses
    default-cache-ttl 43200
    max-cache-ttl 43200
  '';
}
