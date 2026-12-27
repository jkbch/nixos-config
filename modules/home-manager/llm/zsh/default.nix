{
  config,
  lib,
  ...
}:

let
  cfg = config.cetti.llm.zsh;
  palette = import ../../../../lib/palette.nix;
  c = palette.colors;
in
{
  options.cetti.llm.zsh = {
    enable = lib.mkEnableOption "Zsh shell and Gruvbox Starship prompt";
  };

  config = lib.mkIf cfg.enable {
    # EDITOR is set by programs.neovim.defaultEditor = true
    home.sessionVariables = {
      VISUAL = "nvim";
      TERMINAL = "foot";
      NIXOS_OZONE_WL = "1";
      MANPAGER = "sh -c 'col -bx | bat -l man -p'";
      MANROFFOPT = "-c";
    };

    home.sessionPath = [
      "$HOME/.local/bin"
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
      };

      initContent = ''
        setopt extendedglob nomatch notify
        unsetopt autocd beep

        # Syntax-highlighted `--help` output
        help() {
          "$@" --help 2>&1 | bat --plain --language=help
        }

        # Fuzzy find-in-files with ripgrep + fzf preview
        fif() {
          if [ "$#" -eq 0 ]; then
            echo "Usage: fif <pattern>" >&2
            return 1
          fi
          local query="$1"
          rg --files-with-matches --smart-case --no-messages -- "$query" \
            | FIF_QUERY="$query" fzf --preview 'rg --colors "match:bg:yellow" --smart-case --pretty --context 10 -- "$FIF_QUERY" {}'
        }
      '';
    };

    # Starship prompt (official pure-preset tuned to Gruvbox Dark + Nix indicator)
    programs.starship = {
      enable = true;
      enableZshIntegration = true;
      settings = {
        format = builtins.concatStringsSep "" [
          "$username"
          "$hostname"
          "$directory"
          "$git_branch"
          "$git_state"
          "$git_status"
          "$nix_shell"
          "\${env_var.BOX}"
          "$cmd_duration"
          "$line_break"
          "$python"
          "$character"
        ];

        directory = {
          style = c.brightBlue;
        };

        character = {
          success_symbol = "[❯](${c.brightPurple})";
          error_symbol = "[❯](${c.brightRed})";
          vimcmd_symbol = "[❮](${c.brightGreen})";
        };

        git_branch = {
          format = "[$branch]($style)";
          style = c.gray;
        };

        git_status = {
          format = "[[(*$conflicted$untracked$modified$staged$renamed$deleted)](${c.brightPurple}) ($ahead_behind$stashed)]($style)";
          style = c.brightAqua;
          conflicted = "​";
          untracked = "​";
          modified = "​";
          staged = "​";
          renamed = "​";
          deleted = "​";
          stashed = "≡";
        };

        git_state = {
          format = "\\([$state( $progress_current/$progress_total)]($style)\\) ";
          style = c.gray;
        };

        nix_shell = {
          format = "[$symbol]($style) ";
          symbol = "";
          style = c.brightAqua;
        };

        env_var.BOX = {
          format = "[\\[box\\]]($style) ";
          style = "${c.brightOrange} bold";
        };

        cmd_duration = {
          format = "[$duration]($style) ";
          style = c.brightYellow;
        };

        python = {
          format = "[$virtualenv]($style) ";
          style = c.gray;
          detect_extensions = [ ];
          detect_files = [ ];
        };
      };
    };
  };
}
