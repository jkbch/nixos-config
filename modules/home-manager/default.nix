{
  imports = [
    ./cosmic.nix
    ./desktop.nix
    ./dev.nix
    ./librewolf.nix
    ./neovim
    ./niri.nix
    ./shell.nix
  ];

  home = {
    username = "jakob";
    homeDirectory = "/home/jakob";
    stateVersion = "26.11";
  };

  fonts.fontconfig.enable = true;

  programs.home-manager.enable = true;
}
