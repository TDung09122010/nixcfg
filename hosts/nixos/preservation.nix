{
  preservation = {
    enable = true;

    preserveAt."/persistent" = {
      directories = [
        {
          directory = "/etc/nixos";
          user = "tdung0912";
          group = "users";
          mode = "0755";
        }
        "/etc/secureboot"
        "/etc/NetworkManager/system-connections"
        "/var/lib/bluetooth"
        "/var/lib/fwupd"
        "/var/lib/tlp"
        "/var/lib/upower"
        "/var/lib/systemd/coredump"
        "/var/lib/systemd/rfkill"
        "/var/lib/systemd/timers"
        {
          directory = "/var/log";
          configureParent = true;
        }
        {
          directory = "/var/lib/nixos";
          inInitrd = true;
        }
      ];

      files = [
        {
          file = "/etc/machine-id";
          inInitrd = true;
        }
        {
          file = "/var/lib/systemd/random-seed";
          how = "symlink";
          inInitrd = true;
          configureParent = true;
        }
        {
          file = "/etc/age/keys.txt";
          inInitrd = true;
          configureParent = true;
          mode = "0600";
        }
      ];

      users.tdung0912 = {
        directories = [
          # Trình duyệt & ứng dụng sẵn có
          ".config/mozilla"
          ".config/thorium"
          ".config/ZaloData"
          ".config/gh"

          # iNiR v3.3.3 (không persist .cache/inir hoặc .cache/quickshell)
          ".config/quickshell/inir"
          ".config/inir"
          ".config/niri/config.d"
          ".local/share/inir/plugins"
          ".local/share/inir/runtime"
          ".local/share/inir/accel"
          ".local/share/inir/cli"
          ".local/share/inir/yt-dlp"
          ".local/state/quickshell"
          ".local/state/inir"

          # Shell, CLI & bộ gõ tiếng Việt
          ".local/share/fish"
          ".local/share/zoxide"
          ".local/share/direnv"
          ".local/share/fcitx5"
          ".config/fcitx5"
        ];
        files = [
          ".bash_history"
        ];
      };
    };
  };

  systemd.suppressedSystemUnits = [ "systemd-machine-id-commit.service" ];
  systemd.tmpfiles.settings.preservation = {
    "/home/tdung0912/.config".d = {
      user = "tdung0912";
      group = "users";
      mode = "0755";
    };
    "/home/tdung0912/.local".d = {
      user = "tdung0912";
      group = "users";
      mode = "0755";
    };
    "/home/tdung0912/.local/share".d = {
      user = "tdung0912";
      group = "users";
      mode = "0755";
    };
    "/home/tdung0912/.local/share/inir".d = {
      user = "tdung0912";
      group = "users";
      mode = "0755";
    };
    "/home/tdung0912/.local/state".d = {
      user = "tdung0912";
      group = "users";
      mode = "0755";
    };
    "/home/tdung0912/.local/state/inir".d = {
      user = "tdung0912";
      group = "users";
      mode = "0755";
    };
  };
}
