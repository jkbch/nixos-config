{
  config,
  pkgs,
  ...
}:

let
  c = (import ./palette.nix).colors;
in
{
  # EDITOR is set by programs.neovim.defaultEditor = true
  home.sessionVariables = {
    VISUAL = "nvim";
    TERMINAL = "foot";
  };

  home.sessionPath = [
    "$HOME/.local/bin"
  ];

  # Zsh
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
      # Inside `box`, keep sandbox history in its persistent isolated state dir
      [[ -n "''${BOX:-}" ]] && HISTFILE="$HOME/.local/state/zsh/histfile"

      setopt extendedglob nomatch notify
      unsetopt autocd beep

      # Use bat (via batman) for syntax-highlighted man pages
      eval "$(batman --export-env)"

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

  # Core CLI tools (Gruvbox Dark themed)
  programs.bat = {
    enable = true;
    config = {
      theme = "gruvbox-dark";
    };
    extraPackages = with pkgs.bat-extras; [
      batman
    ];
  };

  programs.eza = {
    enable = true;
    enableZshIntegration = true;
    icons = "auto";
    git = true;
  };

  programs.fzf = {
    enable = true;
    enableZshIntegration = true;
    colors = {
      bg = c.bg0;
      "bg+" = c.bg1;
      fg = c.fg1;
      "fg+" = c.fg0;
      hl = c.brightYellow;
      "hl+" = c.brightOrange;
      info = c.brightBlue;
      prompt = c.brightGreen;
      pointer = c.brightRed;
      marker = c.brightPurple;
      spinner = c.brightYellow;
      header = c.bg3;
      border = c.bg2;
    };
  };

  # Smart cd (`z`) + powers Yazi's `z` frecent-directory jump
  programs.zoxide = {
    enable = true;
    enableZshIntegration = true;
  };

  programs.btop = {
    enable = true;
    settings = {
      color_theme = "gruvbox_dark_v2";
      theme_background = false;
    };
  };

  # Auto-updating tldr command cheat sheets
  programs.tealdeer = {
    enable = true;
    enableAutoUpdates = true;
  };

  # Automatically empty trash-cli items older than 30 days
  systemd.user.services.trash-cleaner = {
    Unit.Description = "Empty trash-cli items older than 30 days";
    Service = {
      Type = "oneshot";
      ExecStart = "${pkgs.trash-cli}/bin/trash-empty -f 30";
    };
  };

  systemd.user.timers.trash-cleaner = {
    Unit.Description = "Daily trash-cli cleanup timer";
    Timer = {
      OnCalendar = "daily";
      Persistent = true;
      RandomizedDelaySec = "1h";
    };
    Install.WantedBy = [ "timers.target" ];
  };

  home.packages = with pkgs; [
    duf
    dust
    fd
    ripgrep
    rsync
    trash-cli
    unzip
    wl-clipboard
    zip
  ];
}
