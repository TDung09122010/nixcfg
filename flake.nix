{
  description = "NixOS flake (i5-7200U / x86-64-v3 / CachyOS / Preservation)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    chaotic.url = "github:chaotic-cx/nyx/nyxpkgs-unstable";

    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    preservation.url = "github:nix-community/preservation";

    agenix = {
      url = "github:ryantm/agenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    inir = {
      url = "github:snowarch/inir";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    lanzaboote = {
      url = "github:nix-community/lanzaboote";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    zalo-for-linux = {
      url = "github:VN-Linux-Family/zalo-for-linux";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-cachyos-kernel.url = "github:xddxdd/nix-cachyos-kernel/release";

    nixcache = {
      url = "github:TDung09122010/nixcache";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      chaotic,
      disko,
      preservation,
      agenix,
      home-manager,
      inir,
      zalo-for-linux,
      nix-cachyos-kernel,
      nixcache,
      ...
    }@inputs:
    let
      system = "x86_64-linux";
    in
    {
      # Gõ `nix fmt` để format toàn bộ file .nix
      formatter.${system} = nixpkgs.legacyPackages.${system}.nixfmt-rfc-style;

      nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
        inherit system;
        specialArgs = { inherit inputs; };
        modules = [
          chaotic.nixosModules.default
          disko.nixosModules.disko
          preservation.nixosModules.default
          agenix.nixosModules.default
          home-manager.nixosModules.home-manager
          inir.nixosModules.default
          zalo-for-linux.nixosModules.default
          {
            nixpkgs.overlays = [
              nix-cachyos-kernel.overlays.pinned
              (import ./overlays/skylake-fixes.nix)
            ];
          }
          nixcache.nixosModules.default

          ./hosts/nixos
          ./hosts/nixos/disko.nix
          ./hosts/nixos/preservation.nix
          # ./hosts/nixos/preservation-rollback.nix # Bỏ comment nếu muốn rollback BTRFS mỗi lần boot
          ./hosts/nixos/secrets.nix

          ./modules/system/cachyos.nix
          ./modules/system/nix.nix
          ./modules/system/laptop.nix
          # ./modules/system/secureboot.nix # Chỉ bật SAU KHI đã tạo khóa bằng `sudo sbctl create-keys`

          {
            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;
              backupFileExtension = "backup";
              extraSpecialArgs = { inherit inputs; };
              users.tdung0912 = ./home;
            };
          }
        ];
      };
    };
}
