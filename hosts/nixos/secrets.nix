{ config, ... }:
{
  age = {
    identityPaths = [ "/persistent/etc/age/keys.txt" ];

    secrets = {
      root-password = {
        file = ../../secrets/root-password.age;
        mode = "0400";
      };
      tdung0912-password = {
        file = ../../secrets/tdung0912-password.age;
        mode = "0400";
      };
      wifi-env = {
        file = ../../secrets/wifi-env.age;
        mode = "0400";
      };
      gh-token = {
        file = ../../secrets/gh-token.age;
        owner = "tdung0912";
        mode = "0400";
      };
      totp-google = {
        file = ../../secrets/totp-google.age;
        owner = "tdung0912";
        mode = "0400";
      };
    };
  };

  users.users.root.hashedPasswordFile = config.age.secrets.root-password.path;
  users.users.tdung0912.hashedPasswordFile = config.age.secrets.tdung0912-password.path;

  networking.networkmanager.ensureProfiles = {
    environmentFiles = [ config.age.secrets.wifi-env.path ];
    profiles.home-wifi = {
      connection = {
        id = "home-wifi";
        type = "wifi";
        autoconnect = true;
      };
      wifi = {
        mode = "infrastructure";
        ssid = "$WIFI_SSID";
      };
      wifi-security = {
        key-mgmt = "wpa-psk";
        psk = "$WIFI_PSK";
      };
      ipv4.method = "auto";
      ipv6.method = "auto";
    };
  };
}
