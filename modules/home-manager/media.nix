{
  config,
  lib,
  palette,
  pkgs,
  ...
}:

let
  c = palette.colors;

  spotatuiWithSoloist = pkgs.spotatui.overrideAttrs (old: {
    cargoBuildFeatures = (old.cargoBuildFeatures or [ ]) ++ [ "soloist" ];
    cargoCheckFeatures = (old.cargoCheckFeatures or [ ]) ++ [ "soloist" ];
  });

  spotatuiSeed = pkgs.writeText "spotatui-config.yml" ''
    behavior:
      enable_streaming: true
      playback_engine: soloist
      soloist_path: "/etc/profiles/per-user/${config.home.username}/bin/soloist"
      soloist_audio_quality: lossless
  '';
in
{
  # PDF viewer for LaTeX / VimTeX (Gruvbox Dark UI; press Ctrl+R to toggle Gruvbox PDF recolor)
  programs.zathura = {
    enable = true;
    options = {
      font = "${palette.fonts.sans} 10";
      selection-clipboard = "clipboard";

      default-bg = c.bg0;
      default-fg = c.fg1;
      statusbar-bg = c.bg1;
      statusbar-fg = c.fg1;
      inputbar-bg = c.bg0;
      inputbar-fg = c.fg1;

      notification-bg = c.bg0;
      notification-fg = c.fg1;
      notification-error-bg = c.red;
      notification-error-fg = c.fg1;
      notification-warning-bg = c.yellow;
      notification-warning-fg = c.bg0;

      completion-bg = c.bg1;
      completion-fg = c.fg1;
      completion-group-bg = c.bg0;
      completion-group-fg = c.gray;
      completion-highlight-bg = c.brightBlue;
      completion-highlight-fg = c.bg0;

      index-bg = c.bg0;
      index-fg = c.fg1;
      index-active-bg = c.brightBlue;
      index-active-fg = c.bg0;

      highlight-color = "rgba(215, 153, 33, 0.5)";
      highlight-active-color = "rgba(254, 128, 25, 0.5)";

      recolor = false;
      recolor-keephue = true;
      recolor-lightcolor = c.bg0;
      recolor-darkcolor = c.fg1;
    };
  };

  # Wayland image viewer (Gruvbox Dark background, default image opener)
  programs.imv = {
    enable = true;
    settings = {
      options = {
        background = palette.stripHash c.bg0;
        overlay_text_color = palette.stripHash c.fg1;
        overlay_background_color = palette.stripHash c.bg1;
        overlay_font = "${palette.fonts.sans}:14";
      };
    };
  };

  # Media player (uosc modern UI, hover thumbnails, MPRIS media keys, autoload)
  programs.mpv = {
    enable = true;
    scripts = with pkgs.mpvScripts; [
      autoload
      mpris
      thumbfast
      uosc
    ];
    bindings = {
      ESC = "quit";
      ENTER = "cycle pause";
      f = "cycle fullscreen";
      h = "seek -5";
      l = "seek 5";
      j = "add chapter -1";
      k = "add chapter 1";
      a = "ab-loop";
    };
    config = {
      hwdec = "auto-safe";
      osc = "no";
      osd-bar = "no";
      border = "no";
      slang = "en,eng,da,dan";
    };
    profiles = {
      "extension.gif" = {
        cache = "no";
        loop-file = "yes";
      };
      "extension.webm" = {
        loop-file = "yes";
      };
    };
  };

  xdg.mimeApps.defaultApplications = {
    "application/pdf" = "org.pwmt.zathura.desktop";

    "image/bmp" = "imv.desktop";
    "image/gif" = "imv.desktop";
    "image/heif" = "imv.desktop";
    "image/jpeg" = "imv.desktop";
    "image/jxl" = "imv.desktop";
    "image/png" = "imv.desktop";
    "image/svg+xml" = "imv.desktop";
    "image/tiff" = "imv.desktop";
    "image/webp" = "imv.desktop";

    "video/mp4" = "mpv.desktop";
    "video/ogg" = "mpv.desktop";
    "video/quicktime" = "mpv.desktop";
    "video/webm" = "mpv.desktop";
    "video/x-matroska" = "mpv.desktop";
    "video/x-msvideo" = "mpv.desktop";
  };

  programs.zsh.shellAliases = {
    sp = "spotatui";
  };

  # Seed a writable spotatui config pointed at our Nix-installed Soloist binary
  home.activation.seedSpotatuiConfig = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    if [ ! -f "$HOME/.config/spotatui/config.yml" ]; then
      run install -Dm644 ${spotatuiSeed} "$HOME/.config/spotatui/config.yml"
    fi
  '';

  home.packages = with pkgs; [
    soloist
    spotatuiWithSoloist
  ];
}
