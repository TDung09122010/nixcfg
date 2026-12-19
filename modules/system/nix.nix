{ config, lib, inputs, ... }:
let
  flakeInputs = lib.filterAttrs (_: v: lib.isType "flake" v) inputs;
in
{
  chaotic.nyx.cache.enable = false;

  nix = {
    registry = lib.mapAttrs (_: v: { flake = v; }) flakeInputs;
    nixPath = lib.mapAttrsToList (key: _: "${key}=flake:${key}") config.nix.registry;

    settings = {
      experimental-features = [ "nix-command" "flakes" ];
      auto-optimise-store = true;
      keep-derivations = true;
      keep-outputs = true;
      trusted-users = [ "root" "@wheel" ];
      system-features = [ "big-parallel" "gccarch-x86-64-v3" ];
      substituters = [
        "https://nyx-cache.chaotic.cx/?priority=10"
        "https://my-nixos-v3.cachix.org?priority=20"
        "https://cache.nixos.org/?priority=40"
      ];
      trusted-public-keys = [
        "nyx-cache.chaotic.cx:dJxTrgMC3V3cFfyIiBQDQorG6k1LsqurH/srpMSq7qk="
        "my-nixos-v3.cachix.org-1:N9p8XCfhGHu8xjREuAW8wocs90dy0gmvAutcAmT2Qnc="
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

  environment.variables.NH_FLAKE = lib.mkDefault "/etc/nixos";
}