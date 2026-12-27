{
  # Enable transparent zstd compression and noatime on the Btrfs volume while
  # preserving subvol= options from hardware-configuration.nix.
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

  # Periodic integrity scrubbing (automatically deduplicates the shared device).
  services.btrfs.autoScrub = {
    enable = true;
    interval = "monthly";
  };

  # Weekly SSD TRIM for NVMe longevity.
  services.fstrim.enable = true;
}
