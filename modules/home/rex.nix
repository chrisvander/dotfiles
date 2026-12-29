{
  config,
  lib,
  pkgs,
  ...
}:

{
  programs.rex = {
    enable = true;
    sshGuard = lib.mkDefault config.programs.ssh.enable;
  };

  services.rex.enable = lib.mkDefault pkgs.stdenv.hostPlatform.isLinux;
}
