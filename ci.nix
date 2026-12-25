{ inputs, outputs }:
let
  inherit (inputs.nixpkgs) lib;
in
{
  hosts = lib.mapAttrs (_: cfg: cfg.config.system.build.toplevel) outputs.nixosConfigurations;
}
