{
  imports = [
    ./box.nix
    ./desktop.nix
    ./dev.nix
    ./kobo.nix
    ./librewolf
    ./media.nix
    ./neovim
    ./shell.nix
    ./theme.nix
    ./umbriel.nix
    ./webapps.nix
    ./yazi.nix
  ];

  home = {
    username = "jakob";
    homeDirectory = "/home/jakob";
    stateVersion = "26.11";
  };

  fonts.fontconfig.enable = true;

  programs.home-manager.enable = true;
}
