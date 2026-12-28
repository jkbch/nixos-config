{
  config,
  lib,
  ...
}:

let
  cfg = config.my.hardening;
in
{
  options.my.hardening = {
    enable = lib.mkEnableOption "baseline NixOS hardening defaults";
  };

  config = lib.mkIf cfg.enable {
    boot.tmp.cleanOnBoot = true;
    boot.kernel.sysctl."dev.tty.legacy_tiocsti" = 0;
    security.sudo.execWheelOnly = true;
  };
}
