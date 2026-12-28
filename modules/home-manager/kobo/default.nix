{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.my.kobo;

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
      udisks2
      util-linux
    ];
    inheritPath = false;
    text = builtins.readFile ./upkob.sh;
  };
in
{
  options.my.kobo = {
    enable = lib.mkEnableOption "Kobo eReader book sync script (`upkob` + `kepubify`)";
  };

  config = lib.mkIf cfg.enable {
    home.packages = [
      upkob
    ];
  };
}
