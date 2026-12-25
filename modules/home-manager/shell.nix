{
  config,
  pkgs,
  ...
}:

let
  # Interactive Bitwarden (`rbw`) + Gruvbox `fzf` picker for Wayland (`bwp`, avoids colliding with bitwarden-cli `bw`)
  bwPicker = pkgs.writeShellApplication {
    name = "bwp";
    runtimeInputs = with pkgs; [
      cliphist
      coreutils
      fzf
      gnused
      rbw
      wl-clipboard
    ];
    text = ''
      copy_secret() {
        local secret="$1"
        printf '%s' "$secret" | wl-copy
        (
          sleep 0.3
          latest="$(cliphist list 2>/dev/null | head -n 1 || true)"
          if [ -n "$latest" ] && [ "$(printf '%s\n' "$latest" | cliphist decode 2>/dev/null || true)" = "$secret" ]; then
            printf '%s\n' "$latest" | cliphist delete 2>/dev/null || true
          fi
          sleep 30
          if [ "$(wl-paste --no-newline 2>/dev/null || true)" = "$secret" ]; then
            wl-copy --clear 2>/dev/null || true
          fi
        ) >/dev/null 2>&1 &
      }

      entries="$(rbw list --fields id,name,user,folder)"
      if [ -z "$entries" ]; then
        echo "No Bitwarden entries found (try: rbw login && rbw sync)" >&2
        exit 1
      fi

      selection="$(
        printf '%s\n' "$entries" | fzf \
          --delimiter=$'\t' \
          --with-nth=2.. \
          --expect=ctrl-u,ctrl-t \
          --prompt="Bitwarden > " \
          --header="Enter: password | Ctrl+U: username | Ctrl+T: 2FA code"
      )" || exit 0

      key="$(printf '%s\n' "$selection" | sed -n '1p')"
      line="$(printf '%s\n' "$selection" | sed -n '2p')"
      [ -n "$line" ] || exit 0

      IFS=$'\t' read -r id name user _folder <<< "$line"

      case "$key" in
        ctrl-u)
          if [ -z "$user" ]; then
            echo "No username stored for $name" >&2
            exit 1
          fi
          printf '%s' "$user" | wl-copy
          echo "Copied username for $name"
          ;;
        ctrl-t)
          code="$(rbw code "$id")"
          copy_secret "$code"
          echo "Copied 2FA code for $name (clears in 30s)"
          ;;
        *)
          password="$(rbw get "$id")"
          copy_secret "$password"
          echo "Copied password for $name (clears in 30s)"
          ;;
      esac
    '';
  };
in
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
        rg --files-with-matches --no-messages "$1" \
          | fzf --preview "rg --colors 'match:bg:yellow' --ignore-case --pretty --context 10 '$1' {}"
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

  # Yazi terminal file manager (cd-on-quit via `y`, Gruvbox Dark + plugins)
  programs.yazi = {
    enable = true;
    enableZshIntegration = true;
    shellWrapperName = "y";
    initLua = ''
      require("git"):setup()
      require("full-border"):setup()
    '';
    plugins = {
      chmod = pkgs.yaziPlugins.chmod;
      full-border = pkgs.yaziPlugins.full-border;
      git = pkgs.yaziPlugins.git;
      smart-filter = pkgs.yaziPlugins.smart-filter;
      toggle-pane = pkgs.yaziPlugins.toggle-pane;
    };
    settings = {
      preview = {
        max_width = 2880;
        max_height = 1800;
      };
      plugin.prepend_fetchers = [
        {
          id = "git";
          url = "*";
          run = "git";
        }
        {
          id = "git";
          url = "*/";
          run = "git";
        }
      ];
    };
    keymap.mgr.prepend_keymap = [
      {
        on = "e";
        run = "shell --block -- $EDITOR %s";
        desc = "Open selected files in Neovim";
      }
      {
        on = [ "a" "d" ];
        run = "shell -- dragon-drop -x -i -T %h";
        desc = "Drag and drop file(s)";
      }
      {
        on = "'";
        run = "plugin smart-filter";
        desc = "Smart filter";
      }
      {
        on = [ "c" "m" ];
        run = "plugin chmod";
        desc = "Chmod selected files";
      }
      {
        on = "t";
        run = "plugin toggle-pane min-preview";
        desc = "Toggle preview pane";
      }
      {
        on = "T";
        run = "plugin toggle-pane max-preview";
        desc = "Maximize/restore preview pane";
      }
    ];
    theme = {
      mgr = {
        cwd = { fg = "#8ec07c"; };
        hovered = { reversed = true; };
        preview_hovered = { underline = true; };
        find_keyword = { fg = "#fabd2f"; bold = true; italic = true; underline = true; };
        find_position = { fg = "#fe8019"; bg = "reset"; bold = true; italic = true; };
        marker_copied = { fg = "#b8bb26"; bg = "#b8bb26"; };
        marker_cut = { fg = "#fb4934"; bg = "#fb4934"; };
        marker_marked = { fg = "#83a598"; bg = "#83a598"; };
        marker_selected = { fg = "#fabd2f"; bg = "#fabd2f"; };
        count_copied = { fg = "#282828"; bg = "#b8bb26"; };
        count_cut = { fg = "#282828"; bg = "#fb4934"; };
        count_selected = { fg = "#282828"; bg = "#fabd2f"; };
        border_symbol = "│";
        border_style = { fg = "#665c54"; };
      };
      tabs = {
        active = { fg = "#282828"; bg = "#d79921"; bold = true; };
        inactive = { fg = "#a89984"; bg = "#3c3836"; };
      };
      mode = {
        normal_main = { fg = "#282828"; bg = "#a89984"; bold = true; };
        normal_alt = { fg = "#ebdbb2"; bg = "#504945"; };
        select_main = { fg = "#282828"; bg = "#fe8019"; bold = true; };
        select_alt = { fg = "#ebdbb2"; bg = "#504945"; };
        unset_main = { fg = "#282828"; bg = "#b8bb26"; bold = true; };
        unset_alt = { fg = "#ebdbb2"; bg = "#504945"; };
      };
      status = {
        overall = { fg = "#ebdbb2"; bg = "#3c3836"; };
        perm_type = { fg = "#83a598"; };
        perm_read = { fg = "#fabd2f"; };
        perm_write = { fg = "#fb4934"; };
        perm_exec = { fg = "#b8bb26"; };
        perm_sep = { fg = "#665c54"; };
      };
      input = {
        border = { fg = "#d79921"; };
        title = { fg = "#ebdbb2"; };
        value = { fg = "#ebdbb2"; };
        selected = { reversed = true; };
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

  # Bitwarden CLI (`rbw`) with terminal pinentry + `bw` Gruvbox fzf picker
  programs.rbw = {
    enable = true;
    settings = {
      email = "jkbch@coga.io";
      lock_timeout = 3600;
      pinentry = pkgs.pinentry-curses;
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
    bwPicker

    # Yazi preview dependencies, drag-and-drop & search tools
    _7zz-rar
    dragon-drop
    ffmpegthumbnailer
    poppler-utils
    imagemagick
    exiftool
    jq
    fd
    ripgrep

    # Additional CLI tools
    dust
    duf
    trash-cli
    unzip
    zip
    wl-clipboard
    rsync
  ];
}
