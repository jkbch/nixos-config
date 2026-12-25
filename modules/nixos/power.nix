{
  # Enable hibernation resume from the 27.8 GiB swap partition (see hardware-configuration.nix)
  boot.resumeDevice = "/dev/disk/by-uuid/35e37931-8f3d-4382-a18f-55fa8bec9748";

  # Lid close & power button behavior
  services.logind.settings.Login = {
    HandleLidSwitch = "suspend-then-hibernate";
    HandleLidSwitchExternalPower = "suspend";
    HandleLidSwitchDocked = "ignore";
    HandlePowerKey = "suspend-then-hibernate";
  };

  # Fast s2idle for 1 hour, then hibernate to disk (~0 W) when on battery
  systemd.sleep.settings.Sleep = {
    AllowSuspend = "yes";
    AllowHibernation = "yes";
    AllowSuspendThenHibernate = "yes";
    HibernateDelaySec = "1h";
    HibernateOnACPower = "no";
  };
}
