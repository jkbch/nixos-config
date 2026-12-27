{
  config,
  lib,
  ...
}:

let
  cfg = config.cetti.llm.git;
  palette = import ../../../../lib/palette.nix;
  c = palette.colors;
in
{
  options.cetti.llm.git = {
    enable = lib.mkEnableOption "Git, Delta, Lazygit, and GitHub CLI";

    userName = lib.mkOption {
      type = lib.types.str;
      default = "Jakob Cetti Hansen";
      description = "Git user.name.";
    };

    userEmail = lib.mkOption {
      type = lib.types.str;
      default = "jkbch@coga.io";
      description = "Git user.email.";
    };
  };

  config = lib.mkIf cfg.enable {
    programs.git = {
      enable = true;
      lfs.enable = true;
      settings = {
        user = {
          name = cfg.userName;
          email = cfg.userEmail;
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
        line-numbers-left-style = c.bg3;
        line-numbers-right-style = c.bg3;
        line-numbers-plus-style = c.brightGreen;
        line-numbers-minus-style = c.brightRed;
        file-style = "bold ${c.brightYellow}";
        file-decoration-style = "${c.yellow} ul";
        hunk-header-decoration-style = "${c.bg2} box";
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
              c.yellow
              "bold"
            ];
            inactiveBorderColor = [ c.bg3 ];
            optionsTextColor = [ c.brightBlue ];
            selectedLineBgColor = [ c.bg1 ];
            cherryPickedCommitBgColor = [ c.bg2 ];
            cherryPickedCommitFgColor = [ c.brightYellow ];
            unstagedChangesColor = [ c.brightRed ];
            defaultFgColor = [ c.fg1 ];
            searchingActiveBorderColor = [ c.brightOrange ];
          };
        };
      };
    };

    # GitHub CLI (`gh`) configured to use SSH remotes
    programs.gh = {
      enable = true;
      settings = {
        git_protocol = "ssh";
      };
    };
  };
}
