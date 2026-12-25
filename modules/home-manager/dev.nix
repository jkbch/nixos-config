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

  # Git TUI (`lg` wrapper with cd-on-quit, Gruvbox Dark theme)
  programs.lazygit = {
    enable = true;
    enableZshIntegration = true;
    settings = {
      gui = {
        nerdFontsVersion = "3";
        theme = {
          activeBorderColor = [
            "#d79921"
            "bold"
          ];
          inactiveBorderColor = [ "#665c54" ];
          optionsTextColor = [ "#83a598" ];
          selectedLineBgColor = [ "#3c3836" ];
          cherryPickedCommitBgColor = [ "#504945" ];
          cherryPickedCommitFgColor = [ "#fabd2f" ];
          unstagedChangesColor = [ "#fb4934" ];
          defaultFgColor = [ "#ebdbb2" ];
          searchingActiveBorderColor = [ "#fe8019" ];
        };
      };
    };
  };

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
    enableZshIntegration = true;
  };

  # OpenCode terminal AI coding agent (Gruvbox Dark; run `/connect` -> OpenRouter)
  programs.opencode = {
    enable = true;
    cli = {
      theme = {
        name = "gruvbox";
        mode = "dark";
      };
    };
    validateFiles = {
      cli = true;
    };
  };
}
