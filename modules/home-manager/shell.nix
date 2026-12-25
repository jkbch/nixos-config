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

    initContent = ''
      setopt extendedglob nomatch notify
      unsetopt autocd beep

      # Use bat (via batman) for syntax-highlighted man pages
      eval "$(batman --export-env)"
    '';
  };

  # Starship prompt (official pure-preset + subtle Nix devShell indicator)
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
        "$cmd_duration"
        "$line_break"
        "$python"
        "$character"
      ];

      directory = {
        style = "blue";
      };

      character = {
        success_symbol = "[❯](purple)";
        error_symbol = "[❯](red)";
        vimcmd_symbol = "[❮](green)";
      };

      git_branch = {
        format = "[$branch]($style)";
        style = "bright-black";
      };

      git_status = {
        format = "[[(*$conflicted$untracked$modified$staged$renamed$deleted)](218) ($ahead_behind$stashed)]($style)";
        style = "cyan";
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
        style = "bright-black";
      };

      nix_shell = {
        format = "[$symbol]($style) ";
        symbol = "";
        style = "cyan";
      };

      cmd_duration = {
        format = "[$duration]($style) ";
        style = "yellow";
      };

      python = {
        format = "[$virtualenv]($style) ";
        style = "bright-black";
        detect_extensions = [ ];
        detect_files = [ ];
      };
    };
  };

  # Yazi terminal file manager (cd-on-quit via `y`)
  programs.yazi = {
    enable = true;
    enableZshIntegration = true;
    shellWrapperName = "y";
  };

  # Core CLI tools (rasmus-kirk terminalTools inspired)
  programs.bat = {
    enable = true;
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
  };

  programs.btop.enable = true;

  home.packages = with pkgs; [
    # Yazi preview dependencies & search tools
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
    tealdeer
    trash-cli
    wl-clipboard
    rsync
  ];
}
