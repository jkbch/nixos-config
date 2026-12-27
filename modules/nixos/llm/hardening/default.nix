{
  config,
  lib,
  ...
}:

let
  cfg = config.cetti.llm.hardening;
in
{
  options.cetti.llm.hardening = {
    enable = lib.mkEnableOption "baseline NixOS hardening defaults";
  };

  config = lib.mkIf cfg.enable {
    boot.tmp.cleanOnBoot = true;
    boot.kernel.sysctl."dev.tty.legacy_tiocsti" = 0;
    security.sudo.execWheelOnly = true;

    # Disable speech-dispatcher (saves ~700 MiB of mbrola-voices & flite; only needed for screen readers)
    services.speechd.enable = lib.mkForce false;
  };
}
