{ ... }:
{
  imports = [
    ./cli.nix
  ];

  programs.kitty = {
    enable = true;
    settings.confirm_os_window_close = 0;
  };

  home.stateVersion = "26.05";
  programs.home-manager.enable = true;
}
