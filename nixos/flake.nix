{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";
    antigravity-nix = {
      url = "github:jacopone/antigravity-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      # The `follows` keyword in inputs is used for inheritance.
      # Here, `inputs.nixpkgs` of home-manager is kept consistent with
      # the `inputs.nixpkgs` of the current flake,
      # to avoid problems caused by different versions of nixpkgs.
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };
  outputs = { self, nixpkgs, nixpkgs-unstable, antigravity-nix, home-manager }:
  let
    overlay-unstable = final: prev: {
      unstable = import nixpkgs-unstable {
        inherit (prev.stdenv.hostPlatform) system;
        config.allowUnfree = true;
      };
    };

    mkNixosConfiguration = { system, conf }:
      nixpkgs.lib.nixosSystem {
        inherit system;
        specialArgs = {
          antigravity-nix = antigravity-nix.packages.${system};
        };
        modules = [
          ({ config, pkgs, ... }: { nixpkgs.overlays = [ overlay-unstable ]; })
          conf
          home-manager.nixosModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.users.masonm = import ./modules/home.nix;
          }
        ];
      };
  in {
    nixosConfigurations = {
      nixos = mkNixosConfiguration {
        system = "x86_64-linux";
        conf = ./hosts/desktop/configuration.nix;
      };
      motile = mkNixosConfiguration {
        system = "x86_64-linux";
        conf = ./hosts/motile/configuration.nix;
      };
      system76 = mkNixosConfiguration {
        system = "x86_64-linux";
        conf = ./hosts/system76/configuration.nix;
      };
    };
  };
}

