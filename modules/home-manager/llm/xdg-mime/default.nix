{
  config,
  lib,
  ...
}:

let
  cfg = config.cetti.llm.xdgMime;
in
{
  options.cetti.llm.xdgMime = {
    enable = lib.mkEnableOption "default XDG MIME associations (Luciole, Thunderbird, Zathura, imv, mpv)";
  };

  config = lib.mkIf cfg.enable {
    xdg.mimeApps = {
      enable = true;
      defaultApplications = {
        "inode/directory" = "dev.noctalia.luciole.desktop";
        "x-scheme-handler/mailto" = "thunderbird.desktop";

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
    };
  };
}
