{
  # Clean /tmp on every reboot
  boot.tmp.cleanOnBoot = true;

  # Disable legacy TIOCSTI terminal input injection
  boot.kernel.sysctl."dev.tty.legacy_tiocsti" = 0;

  # Restrict sudo execution to members of the wheel group
  security.sudo.execWheelOnly = true;
}
