{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.my.git;
  gruvbox = config.my.gruvbox;
  c = gruvbox.colors;
  isDark = gruvbox.mode == "dark";
in
{
  options.my.git = {
    enable = lib.mkEnableOption "Git, Delta, Lazygit, and GitHub CLI";

    userName = lib.mkOption {
      type = lib.types.str;
      description = "Git user.name.";
    };

    userEmail = lib.mkOption {
      type = lib.types.str;
      description = "Git user.email.";
    };

    signKey = lib.mkOption {
      type = lib.types.nullOr (lib.types.either lib.types.path lib.types.str);
      default = null;
      description = "Optional SSH key path used by Git to sign commits (`gpg.format = ssh`).";
    };

    signPubKey = lib.mkOption {
      type = lib.types.nullOr lib.types.path;
      default = null;
      description = "Optional SSH public key file used to build `gpg.ssh.allowedSignersFile`.";
    };

    signByDefault = lib.mkOption {
      type = lib.types.bool;
      default = cfg.signKey != null;
      defaultText = lib.literalExpression "config.my.git.signKey != null";
      description = "Sign commits by default when `signKey` is configured.";
    };
  };

  config = lib.mkIf cfg.enable {
    programs.git = {
      enable = true;
      lfs.enable = true;
      ignores = [ ".direnv/" ];
      signing = lib.mkIf (cfg.signKey != null) {
        key = cfg.signKey;
        format = "ssh";
        inherit (cfg) signByDefault;
      };
      settings = {
        user = {
          name = cfg.userName;
          email = cfg.userEmail;
        };
        gpg.ssh.allowedSignersFile = lib.mkIf (cfg.signPubKey != null) (
          toString (pkgs.writeText "allowed_signers" "${cfg.userEmail} ${builtins.readFile cfg.signPubKey}")
        );
        init.defaultBranch = "main";
        commit.verbose = true;
        fetch.prune = true;
        pull.rebase = false;
        push.autoSetupRemote = true;
        branch.autoSetupMerge = "simple";
        diff.algorithm = "histogram";
        merge.conflictStyle = "zdiff3";
        rerere.enabled = true;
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
        dark = isDark;
        light = !isDark;
        side-by-side = true;
        line-numbers = true;
        navigate = true;
        syntax-theme = if isDark then "gruvbox-dark" else "gruvbox-light";
        plus-style = if isDark then "syntax #32361a" else "syntax #e3e8b5";
        plus-emph-style = if isDark then "syntax #4c5322" else "syntax #c7d484";
        minus-style = if isDark then "syntax #3c1f1e" else "syntax #f7d2c8";
        minus-emph-style = if isDark then "syntax #662724" else "syntax #f2a99b";
        line-numbers-left-style = c.bg3;
        line-numbers-right-style = c.bg3;
        line-numbers-plus-style = c.brightGreen;
        line-numbers-minus-style = c.brightRed;
        file-style = "bold ${c.brightYellow}";
        file-decoration-style = "${c.yellow} ul";
        hunk-header-decoration-style = "${c.bg2} box";
      };
    };

    # Git TUI (`lg` wrapper with cd-on-quit, Gruvbox theme)
    programs.lazygit = {
      enable = true;
      enableZshIntegration = true;
      settings = {
        git.pagers = [
          {
            colorArg = "always";
            pager = "delta --${gruvbox.mode} --paging=never";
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
