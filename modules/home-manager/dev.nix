{
  pkgs,
  ...
}:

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
      push.autoSetupRemote = true;
      branch.autoSetupMerge = "simple";
      alias = {
        tree = "log --graph --decorate --pretty=oneline --abbrev-commit";
        unstage = "restore --staged";
      };
    };
  };

  # Side-by-side Gruvbox syntax-highlighted Git diffs
  programs.delta = {
    enable = true;
    enableGitIntegration = true;
    options = {
      dark = true;
      side-by-side = true;
      line-numbers = true;
      navigate = true;
      syntax-theme = "gruvbox-dark";
      plus-style = "syntax #32361a";
      plus-emph-style = "syntax #4c5322";
      minus-style = "syntax #3c1f1e";
      minus-emph-style = "syntax #662724";
      line-numbers-left-style = "#665c54";
      line-numbers-right-style = "#665c54";
      line-numbers-plus-style = "#b8bb26";
      line-numbers-minus-style = "#fb4934";
      file-style = "bold #fabd2f";
      file-decoration-style = "#d79921 ul";
      hunk-header-decoration-style = "#504945 box";
    };
  };

  # Git TUI (`lg` wrapper with cd-on-quit, Gruvbox Dark theme)
  programs.lazygit = {
    enable = true;
    enableZshIntegration = true;
    settings = {
      git.pagers = [
        {
          colorArg = "always";
          pager = "delta --dark --paging=never";
        }
      ];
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

  # GitHub CLI (`gh`) configured to use SSH remotes
  programs.gh = {
    enable = true;
    settings = {
      git_protocol = "ssh";
    };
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

  home.packages = with pkgs; [
    antigravity-cli

    # Python (global scripting & uv)
    python3
    uv

    # Rust toolchain (paired with rust-analyzer in Neovim)
    cargo
    clippy
    rustc
    rustfmt
  ];
}
