{
  lib,
  pkgs,
  ...
}:

let
  spotatuiWithSoloist = pkgs.spotatui.overrideAttrs (old: {
    cargoBuildFeatures = (old.cargoBuildFeatures or [ ]) ++ [ "soloist" ];
    cargoCheckFeatures = (old.cargoCheckFeatures or [ ]) ++ [ "soloist" ];
  });
in
{
  # GTK & GNOME/portal dark-mode + Gruvbox + Fira Sans defaults
  gtk = {
    enable = true;
    theme = {
      name = "Gruvbox-Dark";
      package = pkgs.gruvbox-gtk-theme;
    };
    iconTheme = {
      name = "Adwaita";
      package = pkgs.adwaita-icon-theme;
    };
    font = {
      name = "Fira Sans";
      size = 10;
    };
    gtk3.extraConfig = {
      gtk-application-prefer-dark-theme = 1;
    };
    gtk4.extraConfig = {
      gtk-application-prefer-dark-theme = 1;
    };
  };

  dconf.settings."org/gnome/desktop/interface" = {
    color-scheme = "prefer-dark";
    gtk-theme = "Gruvbox-Dark";
    font-name = "Fira Sans 10";
    document-font-name = "Fira Sans 10";
    monospace-font-name = "FiraCode Nerd Font 10";
  };

  # PDF viewer for LaTeX / VimTeX (Gruvbox Dark UI; press Ctrl+R to toggle Gruvbox PDF recolor)
  programs.zathura = {
    enable = true;
    options = {
      font = "Fira Sans 10";
      selection-clipboard = "clipboard";

      default-bg = "#282828";
      default-fg = "#ebdbb2";
      statusbar-bg = "#3c3836";
      statusbar-fg = "#ebdbb2";
      inputbar-bg = "#282828";
      inputbar-fg = "#ebdbb2";

      notification-bg = "#282828";
      notification-fg = "#ebdbb2";
      notification-error-bg = "#cc241d";
      notification-error-fg = "#ebdbb2";
      notification-warning-bg = "#d79921";
      notification-warning-fg = "#282828";

      completion-bg = "#3c3836";
      completion-fg = "#ebdbb2";
      completion-group-bg = "#282828";
      completion-group-fg = "#928374";
      completion-highlight-bg = "#83a598";
      completion-highlight-fg = "#282828";

      index-bg = "#282828";
      index-fg = "#ebdbb2";
      index-active-bg = "#83a598";
      index-active-fg = "#282828";

      highlight-color = "rgba(215, 153, 33, 0.5)";
      highlight-active-color = "rgba(254, 128, 25, 0.5)";

      recolor = false;
      recolor-keephue = true;
      recolor-lightcolor = "#282828";
      recolor-darkcolor = "#ebdbb2";
    };
  };

  # Seed a writable spotatui config pointed at our Nix-installed Soloist binary
  home.activation.seedSpotatuiConfig = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    mkdir -p "$HOME/.config/spotatui"
    if [ ! -f "$HOME/.config/spotatui/config.yml" ]; then
      cat > "$HOME/.config/spotatui/config.yml" <<'EOF'
behavior:
  enable_streaming: true
  playback_engine: soloist
  soloist_path: "/etc/profiles/per-user/jakob/bin/soloist"
  soloist_audio_quality: lossless
EOF
    fi
  '';

  # Wayland image viewer (Gruvbox Dark background, default image opener)
  programs.imv = {
    enable = true;
    settings = {
      options = {
        background = "282828";
        overlay_text_color = "ebdbb2";
        overlay_background_color = "3c3836";
        overlay_font = "Fira Sans:14";
      };
    };
  };

  # Email & calendar client (follows GTK Gruvbox Dark theme)
  programs.thunderbird = {
    enable = true;
    profiles = { };
  };

  # Wayland clipboard history daemon (text + images, works with Noctalia clipboard panel)
  services.cliphist.enable = true;

  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "application/pdf" = "org.pwmt.zathura.desktop";
      "x-scheme-handler/mailto" = "thunderbird.desktop";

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

  home.packages = with pkgs; [
    qbittorrent
    soloist
    spotatuiWithSoloist
  ];
}
