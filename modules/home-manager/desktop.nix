{
  inputs,
  lib,
  pkgs,
  ...
}:

let
  spotatuiWithSoloist = pkgs.spotatui.overrideAttrs (old: {
    cargoBuildFeatures = (old.cargoBuildFeatures or [ ]) ++ [ "soloist" ];
    cargoCheckFeatures = (old.cargoCheckFeatures or [ ]) ++ [ "soloist" ];
  });

  # Sync ~/Books (or given dir) to a stock Kobo eReader (auto-converts .epub -> .kepub.epub)
  upkob = pkgs.writeShellApplication {
    name = "upkob";
    runtimeInputs = with pkgs; [
      coreutils
      findutils
      gawk
      gnugrep
      kepubify
      rsync
      util-linux
    ];
    text = ''
      set -euo pipefail

      if [ "$EUID" -eq 0 ]; then
        echo "Run upkob as your normal user (it calls sudo only for mount/umount)." >&2
        exit 1
      fi

      book_dir="''${1:-$HOME/Books}"
      if [ ! -d "$book_dir" ]; then
        echo "Books directory not found: $book_dir" >&2
        echo "Create it (mkdir -p ~/Books) or pass a path: upkob /path/to/books" >&2
        exit 1
      fi
      book_dir="$(realpath -e -- "$book_dir")"

      staging_dir="''${XDG_CACHE_HOME:-$HOME/.cache}/upkob-staging"
      mkdir -p "$staging_dir"

      echo "Preparing books from $book_dir..."

      # 1. Incrementally convert .epub -> .kepub.epub (skips already-converted books)
      if find "$book_dir" -type f -iname '*.epub' ! -iname '*.kepub.epub' -print -quit | grep -q .; then
        kepubify --update --inplace --output "$staging_dir" "$book_dir"
      fi

      # 2. Copy non-EPUB formats (.pdf, .cbz, etc.) and pre-converted .kepub.epub
      rsync -a --include='*/' --include='*.kepub.epub' --exclude='*.epub' --exclude='.*' \
        "$book_dir/" "$staging_dir/"

      # 3. Prune staged books that were removed from $book_dir
      while IFS= read -r -d "" staged; do
        rel="''${staged#"$staging_dir"/}"
        keep=0
        if [ -f "$book_dir/$rel" ]; then
          keep=1
        elif [[ "$rel" == *.kepub.epub ]]; then
          orig="''${rel%.kepub.epub}.epub"
          [ -f "$book_dir/$orig" ] && keep=1
        fi
        if [ "$keep" -eq 0 ]; then
          rm -f "$staged"
        fi
      done < <(find "$staging_dir" -type f -print0)
      find "$staging_dir" -mindepth 1 -type d -empty -delete

      # 4. Locate USB Kobo partition labeled KOBOeReader
      dev="$(lsblk -rnpo NAME,LABEL | awk '$2 == "KOBOeReader" { print $1; exit }')"
      if [ -z "$dev" ]; then
        echo "Kobo not detected (no drive labeled KOBOeReader). Plug it in and tap 'Connect' on the Kobo." >&2
        exit 1
      fi

      mnt="$(mktemp -d)"
      mounted=0
      cleanup() {
        if [ "$mounted" -eq 1 ]; then
          sync
          /run/wrappers/bin/sudo umount "$mnt" || true
        fi
        rmdir "$mnt" 2>/dev/null || true
      }
      trap cleanup EXIT

      # Unmount if auto-mounted elsewhere
      existing_mnt="$(lsblk -rnpo MOUNTPOINT "$dev" | head -n 1)"
      if [ -n "$existing_mnt" ]; then
        /run/wrappers/bin/sudo umount "$dev"
      fi

      echo "Mounting $dev..."
      /run/wrappers/bin/sudo mount -t vfat -o "shortname=mixed,utf8,uid=$(id -u),gid=$(id -g)" "$dev" "$mnt"
      mounted=1

      mkdir -p "$mnt/Books"
      echo "Syncing to Kobo ($mnt/Books)..."
      rsync -trv --modify-window=1 --delete "$staging_dir/" "$mnt/Books/"

      echo ""
      df -h --output=used,size,pcent "$mnt" | tail -n 1 | awk '{ printf "Kobo storage used: %s / %s (%s)\n", $1, $2, $3 }'
      echo "Unmounting Kobo..."
      sync
      /run/wrappers/bin/sudo umount "$mnt"
      mounted=0
      echo "Done! Safe to unplug your Kobo."
    '';
  };
in
{
  imports = [
    inputs.luciole.homeModules.default
  ];

  # Native Wayland/OpenGL ES GUI file manager & FileChooser portal (Gruvbox Dark)
  programs.luciole = {
    enable = true;
    settings = {
      browser = {
        color_scheme = "auto";
        terminal_command = "foot";
      };
    };
  };

  # Declarative Gruvbox Dark palette for Luciole (matches Noctalia's built-in Gruvbox scheme)
  xdg.configFile."luciole/colors.toml".text = ''
    [colors]
    primary = "#b8bb26"
    on_primary = "#282828"
    primary_container = "#535427"
    on_primary_container = "#c7cb3c"
    secondary = "#fabd2f"
    on_secondary = "#282828"
    secondary_container = "#67542a"
    on_secondary_container = "#ffc236"
    tertiary = "#83a598"
    on_tertiary = "#282828"
    tertiary_container = "#434d49"
    on_tertiary_container = "#9fc2b4"
    error = "#fb4934"
    on_error = "#282828"
    error_container = "#67312b"
    on_error_container = "#ff8c79"
    surface = "#282828"
    on_surface = "#fbf1c7"
    on_surface_variant = "#ebdbb2"
    surface_container_low = "#32302f"
    surface_container = "#3c3836"
    surface_container_high = "#474240"
    surface_container_highest = "#514c49"
    outline_variant = "#57514e"
    shadow = "#282828"
    scrim = "#000000"
    hover = "#83a598"
    on_hover = "#282828"
  '';

  # Crisp HiDPI cursor across Wayland, GTK, dconf, and XWayland
  home.pointerCursor = {
    enable = true;
    name = "Bibata-Modern-Classic";
    package = pkgs.bibata-cursors;
    size = 28;
    gtk.enable = true;
    x11.enable = true;
  };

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
    cursor-theme = "Bibata-Modern-Classic";
    cursor-size = 28;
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

  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "inode/directory" = "dev.noctalia.luciole.desktop";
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
    kepubify
    qbittorrent
    soloist
    spotatuiWithSoloist
    upkob
  ];
}
