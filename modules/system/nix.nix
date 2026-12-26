{
  config,
  lib,
  inputs,
  ...
}:
let
  flakeInputs = lib.filterAttrs (_: v: lib.isType "flake" v) inputs;
in
{
  chaotic.nyx.cache.enable = false;

  nix = {
    registry = lib.mapAttrs (_: v: { flake = v; }) flakeInputs;
    nixPath = lib.mapAttrsToList (key: _: "${key}=flake:${key}") config.nix.registry;

    settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      auto-optimise-store = true;
      keep-derivations = true;
      keep-outputs = true;
      trusted-users = [
        "root"
        "@wheel"
      ];
      system-features = [
        "big-parallel"
        "gccarch-x86-64-v3"
        "gccarch-skylake"
      ];
      substituters = [
        "https://nyx-cache.chaotic.cx/?priority=10"
        "https://cache.lantian.pub/lantian?priority=15"
        "https://my-nixos-v3.cachix.org?priority=20"
        "http://localhost:37515?priority=25"
        "s3://my-nixos-v3-b2?region=us-west-004&endpoint=s3.us-west-004.backblazeb2.com&priority=30"
        "https://cache.nixos.org/?priority=40"
      ];
      trusted-public-keys = [
        "nyx-cache.chaotic.cx:dJxTrgMC3V3cFfyIiBQDQorG6k1LsqurH/srpMSq7qk="
        "lantian:WVGO7vsRMSEN+h7Lp7kv6SAmrkEXgUGbbXm7jMDjBuQ="
        "my-nixos-v3.cachix.org-1:N9p8XCfhGHu8xjREuAW8wocs90dy0gmvAutcAmT2Qnc="
        "nixcache-skylake-1:xxsw+1UL/r0mrTHUrGIAzS0kbdm5pr1CEk2MecpqWLc="
        "my-nixos-v3-b2:sdT121NIodiR1AAHK4AtSVaVQwEDL/pJKQVWwto4ZDI="
        "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
      ];
    };
  };

  programs.nh = {
    enable = true;
    clean = {
      enable = true;
      extraArgs = "--keep-since 30d";
    };
  };

  services.nixcache-proxy = {
    enable = true;
    publicKey = "nixcache-skylake-1:xxsw+1UL/r0mrTHUrGIAzS0kbdm5pr1CEk2MecpqWLc=";
  };

  systemd.services.nixcache-proxy.environment.NIXCACHE_REPO = "TDung09122010/nixcache";

  systemd.services.nix-daemon.environment.AWS_SHARED_CREDENTIALS_FILE =
    "/persistent/etc/aws/credentials";

  environment.variables.NH_FLAKE = lib.mkDefault "/etc/nixos";
}
