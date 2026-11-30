{
  pkgs,
  lib,
  ...
}:

lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
  services.ssh-agent.enable = true;

  programs.ssh = {
    enable = true;
    extraConfig = "AddKeysToAgent yes";
  };

  systemd.user.services.ssh-add-id-rsa = {
    Unit = {
      After = [ "ssh-agent.service" ];
    };
    Service = {
      Type = "oneshot";
      Environment = "SSH_AUTH_SOCK=%t/ssh-agent";
      ExecStart = "${pkgs.bash}/bin/bash -c 'for i in {1..20}; do ${pkgs.openssh}/bin/ssh-add %h/.ssh/id_rsa && exit 0; sleep 0.5; done; exit 1'";
    };
    Install = {
      WantedBy = [ "default.target" ];
    };
  };
}
