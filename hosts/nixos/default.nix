{
  lib,
  pkgs,
  inputs,
  ...
}:
{
  imports = [
    ./hardware-configuration.nix
  ];

  nixpkgs = {
    config.allowUnfree = true;

    hostPlatform = {
      system = "x86_64-linux";
      gcc = {
        arch = "skylake";
        tune = "skylake";
      };
    };

    /*
      overlays = [
        (final: prev:
          let
            nyxV3 = inputs.chaotic.legacyPackages.${prev.stdenv.hostPlatform.system}.pkgsx86_64_v3 or { };
          in
          lib.filterAttrs (n: _: nyxV3 ? ${n}) {
            inherit (nyxV3)
              # Đã có sẵn
              mesa
              ffmpeg
              ffmpeg-headless
              firefox
              zstd
              imagemagick
              # Bổ sung tầng hệ thống (Intel HD 620 / Wayland / PipeWire / BTRFS)
              pipewire
              wireplumber
              libdrm
              vulkan-loader
              wayland
              intel-media-driver
              btrfs-progs
              nss
              cairo
              pango
              glib
              gtk3
              gtk4
              ;
          }
        )
      ];
    */
  };

  i18n.defaultLocale = "vi_VN";
  time.timeZone = "Asia/Ho_Chi_Minh";

  i18n.inputMethod = {
    enable = true;
    type = "fcitx5";
    fcitx5.addons = [ pkgs.fcitx5-lotus ];
  };

  hardware.uinput.enable = true;

  users.groups.uinput_proxy = { };

  users.users.uinput_proxy = {
    isSystemUser = true;
    group = "uinput_proxy";
    extraGroups = [
      "uinput"
      "input"
    ];
  };

  systemd.packages = [ pkgs.fcitx5-lotus ];
  systemd.services."fcitx5-lotus-server@tdung0912" = {
    wantedBy = [ "multi-user.target" ];
    overrideStrategy = "asDropin";
  };

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  networking.hostName = "nixos";
  networking.networkmanager.enable = true;
  hardware.bluetooth.enable = true;
  services.upower.enable = true;

  programs.inir = {
    enable = true;
    desktop.enable = true;
    users = [ "tdung0912" ];
  };

  services.pipewire = {
    enable = true;
    pulse.enable = true;
  };

  security.polkit.enable = true;
  services.libinput.enable = true;
  services.xserver.enable = false;

  users.mutableUsers = false;
  users.users.tdung0912 = {
    isNormalUser = true;
    extraGroups = [
      "wheel"
      "networkmanager"
    ];
    packages = with pkgs; [ tree ];
  };

  security.sudo = {
    enable = true;
    extraConfig = ''
      Defaults lecture = never
    '';
  };

  programs.firefox.enable = true;

  programs.zalo = {
    enable = true;
    # variant = "original"; # Bỏ comment nếu muốn bản gốc không kèm ZaDark
  };

  environment.systemPackages = with pkgs; [
    vim
    wget
  ];

  environment.sessionVariables = {
    NIXOS_OZONE_WL = "1";
  };

  system.stateVersion = "26.11";
}
