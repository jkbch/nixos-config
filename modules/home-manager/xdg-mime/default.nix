{
  config,
  lib,
  ...
}:

let
  cfg = config.my.xdgMime;
in
{
  options.my.xdgMime = {
    enable = lib.mkEnableOption "default XDG MIME associations (LibreWolf, Luciole, Thunderbird, Zathura, imv, mpv)";
  };

  config = lib.mkIf cfg.enable {
    xdg.mimeApps = {
      enable = true;
      defaultApplications = {
        "x-scheme-handler/about" = "librewolf.desktop";
        "x-scheme-handler/http" = "librewolf.desktop";
        "x-scheme-handler/https" = "librewolf.desktop";
        "x-scheme-handler/unknown" = "librewolf.desktop";
        "text/html" = "librewolf.desktop";
        "application/xhtml+xml" = "librewolf.desktop";
        "text/xml" = "librewolf.desktop";

        "inode/directory" = "dev.noctalia.luciole.desktop";
        "x-scheme-handler/mailto" = "thunderbird.desktop";

        "application/pdf" = "org.pwmt.zathura.desktop";

        "image/bmp" = "imv-dir.desktop";
        "image/gif" = "imv-dir.desktop";
        "image/heif" = "imv-dir.desktop";
        "image/jpeg" = "imv-dir.desktop";
        "image/jxl" = "imv-dir.desktop";
        "image/png" = "imv-dir.desktop";
        "image/svg+xml" = "imv-dir.desktop";
        "image/tiff" = "imv-dir.desktop";
        "image/webp" = "imv-dir.desktop";

        "audio/flac" = "mpv.desktop";
        "audio/mp4" = "mpv.desktop";
        "audio/mpeg" = "mpv.desktop";
        "audio/ogg" = "mpv.desktop";
        "audio/wav" = "mpv.desktop";
        "audio/webm" = "mpv.desktop";
        "audio/x-vorbis+ogg" = "mpv.desktop";

        "video/mp4" = "mpv.desktop";
        "video/ogg" = "mpv.desktop";
        "video/quicktime" = "mpv.desktop";
        "video/webm" = "mpv.desktop";
        "video/x-matroska" = "mpv.desktop";
        "video/x-msvideo" = "mpv.desktop";
      };
    };
  };
}
