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
      nixos-hardware,
      home-manager,
      ...
    }@inputs:
    {
      nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = {
          inherit inputs;
        };
        modules = [
          ./hosts/nixos
          nixos-hardware.nixosModules.tuxedo-pulse-14-gen3
          home-manager.nixosModules.home-manager
        ];
      };
    };
}
