{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.my.terminalTools;
  gruvbox = config.my.gruvbox;
  c = gruvbox.colors;
  isDark = gruvbox.mode == "dark";

  toolsCheatsheet = pkgs.writeText "terminal-tools-help" ''
    Terminal tools installed by my.terminalTools:

      terminal-tools   Show this cheat sheet
      bat              Syntax-highlighted cat (also MANPAGER)
      btop             System monitor (CPU/RAM/GPU/disk/net)
      direnv           Auto-load project .envrc / Nix devShells
      duf              Visual df (mounted filesystems)
      dust             Visual du (disk usage)
      eza              Modern ls with icons & Git status (ls, ll, la, lt, lla)
      fd               Fast, friendly find
      fzf              Fuzzy finder (Ctrl+R history, Ctrl+T files, Alt+C cd)
      jq               JSON processor
      rg               Fast recursive grep (ripgrep)
      rsync            Incremental file copy/sync
      tldr             Quick CLI cheat sheets (tealdeer)
      trash-cli        Safe delete (auto-purged after 30 days):
                         trash-put / trash-list / trash-restore / trash-empty / trash-rm
      z                Smart frecent cd (zoxide)
      zip / unzip      Zip archive utilities

    Zsh helpers:
      help <cmd>       Syntax-highlighted `<cmd> --help`
      fif <pattern>    Fuzzy search inside file contents (rg + fzf preview)
  '';

  terminalToolsHelp = pkgs.writeShellApplication {
    name = "terminal-tools";
    runtimeInputs = [ pkgs.coreutils ];
    inheritPath = false;
    text = ''
      cat ${toolsCheatsheet}
    '';
  };
in
{
  options.my.terminalTools = {
    enable = lib.mkEnableOption "Gruvbox-themed core CLI utilities (bat, eza, fzf, zoxide, btop, direnv, tealdeer, trash-cli)";
  };

  config = lib.mkIf cfg.enable {
    programs.bat = {
      enable = true;
      config = {
        theme = if isDark then "gruvbox-dark" else "gruvbox-light";
      };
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
      fileWidget.options = [
        "--preview 'bat --color=always --style=numbers --line-range=:500 {}'"
      ];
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
        color_theme = if isDark then "gruvbox_dark_v2" else "gruvbox_light";
        theme_background = false;
      };
    };

    # Auto-updating tldr command cheat sheets
    programs.tealdeer = {
      enable = true;
      enableAutoUpdates = true;
    };

    programs.direnv = {
      enable = true;
      nix-direnv.enable = true;
      enableZshIntegration = true;
      silent = true;
    };

    home.sessionVariables = {
      MANPAGER = "sh -c 'col -bx | bat -l man -p'";
      MANROFFOPT = "-c";
    };

    programs.zsh.initContent = lib.mkIf config.programs.zsh.enable ''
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
      terminalToolsHelp
      duf
      dust
      fd
      jq
      ripgrep
      rsync
      trash-cli
      unzip
      zip
    ];
  };
}
