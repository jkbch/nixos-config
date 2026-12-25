{
  programs.git = {
    enable = true;
    lfs.enable = true;
    settings = {
      user = {
        name = "Jakob Cetti Hansen";
        email = "jkbch@coga.io";
      };
      init.defaultBranch = "main";
    };
  };

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
    enableZshIntegration = true;
  };
}
