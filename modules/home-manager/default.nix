{
  user,
  ...
}:

{
  imports = [
    ./box
    ./desktop.nix
    ./dev.nix
    ./kobo
    ./librewolf
    ./media.nix
    ./neovim
    ./shell.nix
    ./terminal.nix
    ./theme.nix
    ./umbriel
    ./webapps.nix
    ./yazi.nix
  ];

  home = {
    username = user.name;
    homeDirectory = user.homeDirectory;
    stateVersion = "26.11";
  };

  fonts.fontconfig.enable = true;

  programs.home-manager.enable = true;
}
