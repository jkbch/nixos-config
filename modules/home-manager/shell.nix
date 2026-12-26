{
  config,
  pkgs,
  ...
}:

{
  home.sessionVariables = {
    EDITOR = "nvim";
    VISUAL = "nvim";
    TERMINAL = "foot";
  };

  home.sessionPath = [
    "$HOME/.local/bin"
  ];

  # Foot (native Wayland terminal with sixel support for Yazi previews)
  programs.foot = {
    enable = true;
    settings = {
      main = {
        font = "FiraCode Nerd Font:size=11";
        pad = "6x6";
      };
      scrollback = {
        lines = 10000;
      };
      # Gruvbox Dark palette
      colors-dark = {
        background = "282828";
        foreground = "ebdbb2";
        selection-foreground = "ebdbb2";
        selection-background = "504945";
        regular0 = "282828"; # black
        regular1 = "cc241d"; # red
        regular2 = "98971a"; # green
        regular3 = "d79921"; # yellow
        regular4 = "458588"; # blue
        regular5 = "b16286"; # magenta
        regular6 = "689d6a"; # cyan
        regular7 = "a89984"; # white
        bright0 = "928374"; # bright black
        bright1 = "fb4934"; # bright red
        bright2 = "b8bb26"; # bright green
        bright3 = "fabd2f"; # bright yellow
        bright4 = "83a598"; # bright blue
        bright5 = "d3869b"; # bright magenta
        bright6 = "8ec07c"; # bright cyan
        bright7 = "ebdbb2"; # bright white
      };
      key-bindings = {
        # Also allow zoom on zi's physical '-' (%) and '=' (@) keys
        font-increase = "Control+plus Control+equal Control+at Control+KP_Add";
        font-decrease = "Control+minus Control+percent Control+KP_Subtract";
      };
    };
  };

  # Zsh
  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
    defaultKeymap = "emacs";

    history = {
      path = "${config.home.homeDirectory}/.histfile";
      size = 100000;
      save = 100000;
    };

    shellAliases = {
      sp = "spotatui";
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
        style = "#83a598";
      };

      character = {
        success_symbol = "[❯](#d3869b)";
        error_symbol = "[❯](#fb4934)";
        vimcmd_symbol = "[❮](#b8bb26)";
      };

      git_branch = {
        format = "[$branch]($style)";
        style = "#928374";
      };

      git_status = {
        format = "[[(*$conflicted$untracked$modified$staged$renamed$deleted)](#d3869b) ($ahead_behind$stashed)]($style)";
        style = "#8ec07c";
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
        style = "#928374";
      };

      nix_shell = {
        format = "[$symbol]($style) ";
        symbol = "";
        style = "#8ec07c";
      };

      env_var.BOX = {
        format = "[\\[box\\]]($style) ";
        style = "#fe8019 bold";
      };

      cmd_duration = {
        format = "[$duration]($style) ";
        style = "#fabd2f";
      };

      python = {
        format = "[$virtualenv]($style) ";
        style = "#928374";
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
      bg = "#282828";
      "bg+" = "#3c3836";
      fg = "#ebdbb2";
      "fg+" = "#fbf1c7";
      hl = "#fabd2f";
      "hl+" = "#fe8019";
      info = "#83a598";
      prompt = "#b8bb26";
      pointer = "#fb4934";
      marker = "#d3869b";
      spinner = "#fabd2f";
      header = "#665c54";
      border = "#504945";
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

  # Tmux terminal multiplexer (Gruvbox Dark, Vi keys, Foot truecolor + Yazi Sixel passthrough)
  programs.tmux = {
    enable = true;
    terminal = "tmux-256color";
    baseIndex = 1;
    escapeTime = 0;
    historyLimit = 50000;
    mouse = true;
    keyMode = "vi";
    customPaneNavigationAndResize = true;
    clock24 = true;
    focusEvents = true;
    extraConfig = ''
      # Truecolor support for Foot & image passthrough for Yazi Sixel
      set -as terminal-features ",foot*:RGB"
      set -g allow-passthrough on
      set -ga update-environment TERM
      set -ga update-environment TERM_PROGRAM

      # Keep window numbering tidy & open splits/windows in current directory
      set -g renumber-windows on
      bind | split-window -h -c "#{pane_current_path}"
      bind - split-window -v -c "#{pane_current_path}"
      bind c new-window -c "#{pane_current_path}"

      # Vi copy-mode selection + Wayland clipboard
      bind -T copy-mode-vi v send-keys -X begin-selection
      bind -T copy-mode-vi y send-keys -X copy-pipe-and-cancel "wl-copy"

      # Gruvbox Dark status bar & pane borders
      set -g status-style "bg=#282828,fg=#ebdbb2"
      set -g status-left-length 30
      set -g status-left "#[bg=#d79921,fg=#282828,bold] #S #[bg=#282828] "
      set -g status-right "#[fg=#928374]%H:%M "
      set -g window-status-format "#[fg=#928374] #I:#W "
      set -g window-status-current-format "#[bg=#3c3836,fg=#fabd2f,bold] #I:#W "
      set -g pane-border-style "fg=#504945"
      set -g pane-active-border-style "fg=#d79921"
      set -g message-style "bg=#3c3836,fg=#ebdbb2"
    '';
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
    # Search & CLI utilities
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
