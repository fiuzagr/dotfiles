{
  pkgs,
  ...
}:

{
  home.packages = [
    pkgs.gnupg
  ];

  home.file.".gnupg/gpg-agent.conf".text = ''
    default-cache-ttl 43200
    max-cache-ttl 43200
  '';
}
