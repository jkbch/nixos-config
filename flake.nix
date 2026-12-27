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
      nixpkgs,
      home-manager,
      ...
    }@inputs:
    let
      constants = import ./lib/constants.nix;
    in
    {
      formatter.x86_64-linux = nixpkgs.legacyPackages.x86_64-linux.nixfmt-tree;

      nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
        specialArgs = {
          inherit inputs;
          inherit (constants) user xkb palette;
        };
        modules = [
          ./hosts/nixos
          home-manager.nixosModules.home-manager
        ];
      };
    };
}
