{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.my.nix;
in
{
  options.my.nix = {
    enable = lib.mkEnableOption "Nix flakes, nh, Noctalia Cachix, and nix-ld defaults";

    flakeDir = lib.mkOption {
      type = lib.types.str;
      default = "/home/jakob/Config";
      description = "Default flake path used by `nh`.";
    };
  };

  config = lib.mkIf cfg.enable {
    nixpkgs.config.allowUnfree = true;

    # Pin `nix shell nixpkgs#...` and `nix-shell -p ...` to the flake's exact nixpkgs
    nix = {
      channel.enable = false;
      nixPath = [ "nixpkgs=${inputs.nixpkgs}" ];
      registry.nixpkgs.flake = inputs.nixpkgs;
      optimise.automatic = true;
      settings = {
        experimental-features = [
          "nix-command"
          "flakes"
        ];
        download-buffer-size = 500000000; # 500 MB
        extra-substituters = [ "https://noctalia.cachix.org" ];
        extra-trusted-public-keys = [
          "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
        ];
      };
    };

    programs.nh = {
      enable = true;
      flake = cfg.flakeDir;
      clean = {
        enable = true;
        extraArgs = "--keep-since 7d --keep 5";
      };
    };

    # Dynamic linker shim for unpatched binaries (e.g. uv/pip Python wheels)
    programs.nix-ld.enable = true;

    environment.systemPackages = with pkgs; [
      curl
      git
    ];
  };
}
