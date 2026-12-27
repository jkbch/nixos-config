{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.cetti.llm.terminalTools;
  palette = import ../../../../lib/palette.nix;
  c = palette.colors;
in
{
  options.cetti.llm.terminalTools = {
    enable = lib.mkEnableOption "Gruvbox-themed core CLI utilities (bat, eza, fzf, zoxide, btop, direnv, tealdeer, trash-cli)";
  };

  config = lib.mkIf cfg.enable {
    programs.bat = {
      enable = true;
      config = {
        theme = "gruvbox-dark";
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

    programs.direnv = {
      enable = true;
      nix-direnv.enable = true;
      enableZshIntegration = true;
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
      zip
    ];
  };
}
