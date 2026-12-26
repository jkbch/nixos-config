{
  inputs,
  pkgs,
  ...
}:

{
  nixpkgs.config.allowUnfree = true;

  # Pin `nix shell nixpkgs#...` and `nix-shell -p ...` to the flake's exact nixpkgs
  nix = {
    nixPath = [ "nixpkgs=${inputs.nixpkgs}" ];
    registry.nixpkgs.flake = inputs.nixpkgs;
    settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      auto-optimise-store = true;
      download-buffer-size = 500000000; # 500 MB
      extra-substituters = [ "https://noctalia.cachix.org" ];
      extra-trusted-public-keys = [
        "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
      ];
    };
  };

  programs.nh = {
    enable = true;
    flake = "/home/jakob/nixos-config";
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
    vim
  ];
}
