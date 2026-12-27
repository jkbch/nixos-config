{
  description = "Jakob's NixOS configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

    nixos-hardware = {
      url = "github:NixOS/nixos-hardware/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Native Wayland file manager & FileChooser portal (cachix branch, no nixpkgs.follows for binary cache hits)
    luciole.url = "github:noctalia-dev/luciole/cachix";

    # Noctalia's native wlroots/SceneFX Wayland compositor (cachix branch, no nixpkgs.follows for binary cache hits)
    umbriel.url = "github:noctalia-dev/umbriel/cachix";
  };

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      ...
    }@inputs:
    {
      formatter.x86_64-linux = nixpkgs.legacyPackages.x86_64-linux.nixfmt-tree;

      nixosModules.default = {
        imports = [ ./modules/nixos ];
      };

      homeManagerModules.default = {
        imports = [ ./modules/home-manager ];
      };

      nixosConfigurations = {
        tuxedo = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = {
            inherit inputs;
          };
          modules = [
            ./hosts/nixos/tuxedo/configuration.nix
            self.nixosModules.default
            home-manager.nixosModules.home-manager
            {
              home-manager = {
                useGlobalPkgs = true;
                useUserPackages = true;
                backupFileExtension = "hm-backup";
                extraSpecialArgs = {
                  inherit inputs;
                };
                users.jakob = {
                  imports = [
                    ./hosts/home-manager/tuxedo/home.nix
                    self.homeManagerModules.default
                  ];
                };
              };
            }
          ];
        };
      };
    };
}
