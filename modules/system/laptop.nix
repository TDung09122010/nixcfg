{ lib, ... }:
{
  services.earlyoom = {
    enable = true;
    freeMemThreshold = 5;
    freeSwapThreshold = 10;
    enableNotifications = true;
  };

  services.tlp.enable = true;
  services.power-profiles-daemon.enable = lib.mkAfter false;

  services.fstrim.enable = true;
  services.fwupd.enable = true;
  programs.nix-ld.enable = true;
}
