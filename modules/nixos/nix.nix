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

  environment.systemPackages = with pkgs; [
    antigravity-cli
    curl
    git
    vim
  ];
}
