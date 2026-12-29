{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.my.zsh;
in
{
  options.my.zsh = {
    enable = lib.mkEnableOption "Zsh shell with XDG history, completions, and Nix helpers";
  };

  config = lib.mkIf cfg.enable {
    # EDITOR is set by programs.neovim.defaultEditor = true
    home.sessionVariables = {
      BROWSER = "librewolf";
      VISUAL = "nvim";
      TERMINAL = "foot";
      NIXOS_OZONE_WL = "1";
    };

    home.sessionPath = [
      "$HOME/.local/bin"
    ];

    home.packages = [
      pkgs.zsh-completions
    ];

    programs.zsh = {
      enable = true;
      enableCompletion = true;
      autosuggestion.enable = true;
      syntaxHighlighting.enable = true;
      defaultKeymap = "emacs";

      history = {
        path = "${config.xdg.stateHome}/zsh/history";
        size = 100000;
        save = 100000;
        ignoreAllDups = true;
        ignoreSpace = true;
        share = true;
      };

      initContent = ''
        setopt extendedglob nomatch notify
        unsetopt autocd beep

        # Press Ctrl+X Ctrl+E to edit the current command line in $EDITOR
        autoload -Uz edit-command-line
        zle -N edit-command-line
        bindkey '^X^E' edit-command-line

        # Quick ad-hoc Nix shell / run from pinned nixpkgs
        ns() {
          nix shell "nixpkgs#$1" "''${@:2}"
        }

        nr() {
          nix run "nixpkgs#$1" "''${@:2}"
        }
      '';
    };
  };
}
