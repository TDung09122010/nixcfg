{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:

{
  imports = [
    # Include the results of the hardware scan.
    ./hardware-configuration.nix
  ];

  nixpkgs.overlays = [
    inputs.nix-cachyos-kernel.overlays.pinned
    (final: prev:
      let
        nyxV3 = inputs.chaotic.legacyPackages.${prev.stdenv.hostPlatform.system}.pkgsx86_64_v3 or { };
      in
      lib.filterAttrs (n: _: nyxV3 ? ${n}) {
        inherit (nyxV3)
          mesa
          ffmpeg
          ffmpeg-headless
          firefox
          zstd
          imagemagick
          ;
      }
    )
  ];

  i18n.inputMethod = {
    enable = true;
    type = "fcitx5";
    fcitx5.addons = [ pkgs.fcitx5-lotus ];
  };

  users.users.uinput_proxy = {
    isSystemUser = true;
    group = "uinput_proxy";
  };
  users.groups.uinput_proxy = { };

  systemd.packages = [ pkgs.fcitx5-lotus ];
  systemd.services."fcitx5-lotus-server@tdung0912" = {
    wantedBy = [ "multi-user.target" ];
    overrideStrategy = "asDropin";
  };

  # Use the systemd-boot EFI boot loader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  networking.hostName = "nixos"; # Define your hostname.

  # Configure network connections interactively with nmcli or nmtui.
  networking.networkmanager.enable = true;
  hardware.bluetooth.enable = true;
  services.power-profiles-daemon.enable = true;
  services.upower.enable = true;

  programs.inir = {
    enable = true;
    # Niri, a login screen, PipeWire, NetworkManager and the rest of a desktop session.
    desktop.enable = true;
    # they join the groups the shell's tools need (backlight, input, monitors, typing)
    users = [ "tdung0912" ];
  };

  # Set your time zone.
  time.timeZone = "Asia/Ho_Chi_Minh";

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Select internationalisation properties.
  i18n.defaultLocale = "vi_VN";
  # console = {
  #   font = "Lat2-Terminus16";
  #   keyMap = "us";
  #   useXkbConfig = true; # use xkb.options in tty.
  # };

  # Enable the X11 windowing system.
  # services.xserver.enable = true;

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  boot.kernel.sysctl = {
    "vm.swappiness" = 150;                    # Tối ưu cho ZRAM
    "vm.vfs_cache_pressure" = 50;             # Giữ dentry/inode lâu hơn trên RAM
    "vm.dirty_bytes" = 268435456;             # 256MB
    "vm.dirty_background_bytes" = 67108864;   # 64MB
    "vm.dirty_writeback_centisecs" = 1500;
    "vm.page-cluster" = 0;                    # Tối ưu đọc trang đơn trên ZRAM
    "kernel.nmi_watchdog" = 0;                # Giảm đánh thức CPU, tiết kiệm pin i5-7200U
    "kernel.sched_autogroup_enabled" = 1;
    "net.core.netdev_max_backlog" = 4096;
    "net.ipv4.tcp_fastopen" = 3;
    "net.core.default_qdisc" = "cake";
    "net.ipv4.tcp_congestion_control" = "bbr";
  };

  # 5. Thứ tự ưu tiên Binary Cache (tắt tự động chèn của module chaotic để kiểm soát priority)
  chaotic.nyx.cache.enable = false;

  # Configure keymap in X11
  # services.xserver.xkb.layout = "us";
  # services.xserver.xkb.options = "eurosign:e,caps:escape";

  # Enable CUPS to print documents.
  # services.printing.enable = true;

  # Enable sound.
  # services.pulseaudio.enable = true;
  # OR
  services.pipewire = {
    enable = true;
    pulse.enable = true;
  };

  security.polkit.enable = true;

  # Enable touchpad support (enabled default in most desktopManager).
  services.libinput.enable = true;
  users.mutableUsers = false;
  users.users.root.initialPassword = "dung0912";

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.tdung0912 = {
    initialPassword = "dung0912";
    isNormalUser = true;
    extraGroups = [ "wheel" "networkmanager" ]; # Enable ‘sudo’ for the user.
    packages = with pkgs; [
      tree
    ];
  };

  security.sudo = {
    enable = true;
    extraConfig = ''
      Defaults lecture = never
    '';
  };

  nixpkgs.hostPlatform = {
    system = "x86_64-linux";
    gcc.arch = "x86-64-v3";
    gcc.tune = "x86-64-v3";
  };

  programs.firefox.enable = true;

  # List packages installed in system profile.
  # You can use https://search.nixos.org/ to find more packages (and options).
  environment.systemPackages = with pkgs; [
    vim # Do not forget to add an editor to edit configuration.nix! The Nano editor is also installed by default.
    wget
  ];

  # Đảm bảo bật Wayland và cổng đồ họa cần thiết
  services.xserver.enable = false; # Tùy chọn nếu bạn muốn dùng thuần Wayland

# Biến môi trường hệ thống bắt buộc giúp các app nền Chromium nhận diện tốt Wayland trên NixOS:
  environment.sessionVariables = {
    NIXOS_OZONE_WL = "1";             # Bật Wayland cho các app Chromium/Electron chuẩn của Nixpkgs
  };

  nixpkgs.config.allowUnfree = true;

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  # services.openssh.enable = true;

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # Copy the NixOS configuration file and link it from the resulting system
  # (/run/current-system/configuration.nix). This is useful in case you
  # accidentally delete configuration.nix.
  # system.copySystemConfiguration = true;

  # This option defines the first version of NixOS you have installed on this particular machine,
  # and is used to maintain compatibility with application data (e.g. databases) created on older NixOS versions.
  #
  # Most users should NEVER change this value after the initial install, for any reason,
  # even if you've upgraded your system to a new NixOS release.
  #
  # This value does NOT affect the Nixpkgs version your packages and OS are pulled from,
  # so changing it will NOT upgrade your system - see https://nixos.org/manual/nixos/stable/#sec-upgrading for how
  # to actually do that.
  #
  # This value being lower than the current NixOS release does NOT mean your system is
  # out of date, out of support, or vulnerable.
  #
  # Do NOT change this value unless you have manually inspected all the changes it would make to your configuration,
  # and migrated your data accordingly.
  #
  # For more information, see `man configuration.nix` or https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion .
  system.stateVersion = "26.05"; # Did you read the comment?

}