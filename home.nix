{
  config,
  pkgs,
  inputs,
  ...
}:
{

  imports = [
  ];

  programs.kitty = {
    enable = true;
    settings = {
      confirm_os_window_close = 0;
    };
  };

  home.packages = with pkgs; [
    ];

  # Phiên bản Home Manager tương thích
  home.stateVersion = "26.05"; # Thay bằng phiên bản NixOS bạn đang dùng

  # Tự động cập nhật Home Manager cùng hệ thống
  programs.home-manager.enable = true;
}