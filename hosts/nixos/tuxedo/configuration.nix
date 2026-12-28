{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:

let
  machine = "tuxedo";
  username = "jakob";
  homeDir = "/home/${username}";

  # Sync TLP's active profile to the Pulse 14 Gen3 EC platform_profile (TLP only writes the ACPI path)
  tuxedoPlatformProfileSync = pkgs.writeShellApplication {
    name = "tuxedo-platform-profile-sync";
    inheritPath = false;
    runtimeInputs = [ ];
    text = ''
      state_file="/run/tlp/last_pwr"
      sysfs_profile="/sys/bus/platform/devices/tuxedo_platform_profile/platform_profile"

      [ -r "$state_file" ] && [ -w "$sysfs_profile" ] || exit 0

      read -r tlp_profile _ < "$state_file" || exit 0
      case "$tlp_profile" in
        0) target="performance" ;;
        1) target="balanced" ;;
        2) target="low-power" ;;
        *) exit 0 ;;
      esac

      read -r current < "$sysfs_profile" || current=""
      if [ "$current" != "$target" ]; then
        printf '%s\n' "$target" > "$sysfs_profile"
      fi
    '';
  };

  # Switch TLP to power-saver once when discharging at <= 25% without overriding manual changes
  tlpLowBatteryHook = pkgs.writeShellApplication {
    name = "tlp-low-battery-hook";
    inheritPath = false;
    runtimeInputs = [
      config.services.tlp.package
      pkgs.coreutils
    ];
    text = ''
      bat_dir="/sys/class/power_supply/BAT0"
      latch="/run/tlp/low_bat_triggered"

      [ -r "$bat_dir/status" ] && [ -r "$bat_dir/capacity" ] || exit 0
      read -r status < "$bat_dir/status" || exit 0
      read -r capacity < "$bat_dir/capacity" || exit 0
      case "$capacity" in
        "" | *[!0-9]*) exit 0 ;;
      esac

      if [ "$status" = "Discharging" ] && [ "$capacity" -le 25 ]; then
        if [ ! -e "$latch" ]; then
          mkdir -p /run/tlp
          : > "$latch"
          exec tlp power-saver
        fi
      elif [ -e "$latch" ]; then
        rm -f "$latch"
      fi
    '';
  };
in
{
  imports = [
    ./hardware-configuration.nix
    inputs.nixos-hardware.nixosModules.tuxedo-pulse-14-gen3
  ];

  my = {
    hardening.enable = true;
    locale.enable = true;
    nix = {
      enable = true;
      flakeDir = "${homeDir}/Config";
    };
    umbriel = {
      enable = true;
      greeterSyncUsers = [ username ];
    };
    xkbZi.enable = true;
  };

  # Bootloader and swap hibernation resume (cap boot menu to 5 entries)
  boot.loader.systemd-boot = {
    enable = true;
    configurationLimit = 5;
  };
  boot.loader.efi.canTouchEfiVariables = true;
  boot.resumeDevice = lib.mkIf (config.swapDevices != [ ]) (builtins.head config.swapDevices).device;

  # Btrfs transparent zstd compression, noatime, monthly scrub, and weekly TRIM
  fileSystems."/".options = [
    "compress=zstd"
    "noatime"
  ];
  fileSystems."/home".options = [
    "compress=zstd"
    "noatime"
  ];
  fileSystems."/nix".options = [
    "compress=zstd"
    "noatime"
  ];
  services.btrfs.autoScrub = {
    enable = true;
    interval = "monthly";
  };
  services.fstrim.enable = true;

  # TUXEDO Pulse 14 Gen3 drivers (charge cap via BIOS FlexiCharger) & 3-tier TLP power management
  hardware.tuxedo-drivers.enable = true;
  services.power-profiles-daemon.enable = false;
  services.tlp = {
    enable = true;
    pd.enable = true; # exposes TLP's 3 profiles to Noctalia / tlpctl
    settings = {
      TLP_AUTO_SWITCH = 1;
      CPU_ENERGY_PERF_POLICY_ON_AC = "performance";
      CPU_BOOST_ON_AC = 1;
      CPU_BOOST_ON_BAT = 1;
      CPU_BOOST_ON_SAV = 0;
    };
  };
  systemd.paths.tuxedo-platform-profile-sync = {
    description = "Watch TLP power profile state for TUXEDO EC sync";
    wantedBy = [ "multi-user.target" ];
    pathConfig.PathChanged = "/run/tlp/last_pwr";
  };
  systemd.services.tuxedo-platform-profile-sync = {
    description = "Sync TLP profile to TUXEDO EC platform_profile";
    after = [ "tlp.service" ];
    wantedBy = [ "tlp.service" ];
    unitConfig.StartLimitIntervalSec = 0;
    serviceConfig = {
      Type = "oneshot";
      ExecStart = lib.getExe tuxedoPlatformProfileSync;
    };
  };
  systemd.services.tlp-low-battery = {
    description = "Switch TLP to power-saver once when discharging at <= 25%";
    after = [ "tlp.service" ];
    wantedBy = [ "tlp.service" ];
    unitConfig.StartLimitIntervalSec = 0;
    serviceConfig = {
      Type = "oneshot";
      ExecStart = lib.getExe tlpLowBatteryHook;
    };
  };
  systemd.timers.tlp-low-battery = {
    description = "Periodically check battery level for TLP low-battery power-saver";
    wantedBy = [ "timers.target" ];
    timerConfig = {
      OnBootSec = "1min";
      OnUnitActiveSec = "2min";
      AccuracySec = "30s";
    };
  };
  services.udev.extraRules = ''
    ACTION=="change", SUBSYSTEM=="power_supply", ENV{POWER_SUPPLY_NAME}=="BAT0", RUN+="${pkgs.systemd}/bin/systemctl start --no-block tlp-low-battery.service"
  '';
  services.fwupd.enable = true;

  # Power management (1h s2idle -> hibernate to swap on battery / power button)
  services.logind.settings.Login = {
    HandleLidSwitch = "suspend-then-hibernate";
    HandleLidSwitchExternalPower = "suspend";
    HandleLidSwitchDocked = "ignore";
    HandlePowerKey = "suspend-then-hibernate";
  };
  systemd.sleep.settings.Sleep = {
    AllowSuspend = "yes";
    AllowHibernation = "yes";
    AllowSuspendThenHibernate = "yes";
    HibernateDelaySec = "1h";
    HibernateOnACPower = "no";
  };

  # Audio (PipeWire + rtkit)
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  # Networking, Bluetooth, Mullvad VPN, and Syncthing
  networking.hostName = machine;
  networking.networkmanager.enable = true;
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };
  services.mullvad-vpn = {
    enable = true;
    gui.enable = false;
  };
  services.syncthing = {
    enable = true;
    user = username;
    group = "users";
    dataDir = homeDir;
    configDir = "${homeDir}/.config/syncthing";
    openDefaultPorts = true;
    overrideDevices = false;
    overrideFolders = false;
  };

  # Gaming (Steam, Proton-GE, GameMode, Gamescope)
  programs.steam = {
    enable = true;
    extraCompatPackages = with pkgs; [
      proton-ge-bin
    ];
  };
  programs.gamemode.enable = true;
  programs.gamescope.enable = true;

  # Thunderbird with system Hunspell dictionaries (Danish + English)
  programs.thunderbird = {
    enable = true;
    preferencesStatus = "default";
    preferences = {
      "spellchecker.dictionary_path" = "/run/current-system/sw/share/hunspell";
    };
  };

  # Chromium policies for isolated web apps (does not install standalone Chromium)
  programs.chromium = {
    enable = true;
    extraOpts = {
      PasswordManagerEnabled = false;
      AutofillAddressEnabled = false;
      AutofillCreditCardEnabled = false;
      MetricsReportingEnabled = false;
      SpellcheckEnabled = true;
      SpellcheckLanguage = [
        "en-US"
        "da"
      ];
    };
  };

  # Default user shell & account
  programs.zsh.enable = true;
  users.users.${username} = {
    isNormalUser = true;
    description = "Jakob Cetti Hansen";
    shell = pkgs.zsh;
    extraGroups = [
      "networkmanager"
      "wheel"
    ];
  };

  system.stateVersion = "26.11";
}
