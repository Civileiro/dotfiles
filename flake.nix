{
  description = "Civi's flake";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    fenix = {
      # Rust toolchain manager
      url = "github:nix-community/fenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    blocklist = {
      # network blocklist
      url = "github:StevenBlack/hosts";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    disko = {
      # Declarative disk partitioning
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    agenix = {
      url = "github:ryantm/agenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    bad-idea = {
      url = "git+ssh://git@github.com/Civileiro/bad-idea";
      # url = "path:///home/civi/codes/py/bad-idea";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs@{
      self,
      nixpkgs,
      fenix,
      ...
    }:
    let
      system = "x86_64-linux";
      additionalSelf = {
        root = ./.;
      };

      overlays = lib.attrValues (lib.my.mapModules import ./overlays) ++ [ fenix.overlays.default ];

      # extend lib with my own libraries in lib.my
      lib = nixpkgs.lib.extend (final: prev: { my = import ./lib final; });

      mkHost =
        hostPath:
        lib.nixosSystem {
          inherit system;
          specialArgs = {
            inherit inputs lib;
            self = self // additionalSelf;
          };
          modules = [
            {
              nixpkgs.overlays = overlays;
              networking.hostName = lib.mkDefault (lib.removeSuffix ".nix" (builtins.baseNameOf hostPath));
            }
            inputs.home-manager.nixosModules.home-manager
            inputs.blocklist.nixosModule
            inputs.nix-index-database.nixosModules.nix-index
            inputs.disko.nixosModules.disko
            inputs.agenix.nixosModules.default
            inputs.bad-idea.nixosModules.default
            hostPath
          ]
          # All my personal modules
          ++ (lib.my.mapModulesRec' import ./modules);
        };
    in
    {
      nixosModules = lib.my.mapModulesRec import ./modules;

      nixosConfigurations = lib.my.mapModules mkHost ./hosts;
    };
}
