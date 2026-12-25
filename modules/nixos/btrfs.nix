{
  # Enable transparent zstd compression on the Btrfs volume while preserving
  # subvol= options from hardware-configuration.nix.
  fileSystems."/".options = [ "compress=zstd" ];
  fileSystems."/home".options = [ "compress=zstd" ];
  fileSystems."/nix".options = [ "compress=zstd" ];

  # Periodic integrity scrubbing (automatically deduplicates the shared device).
  services.btrfs.autoScrub = {
    enable = true;
    interval = "monthly";
  };

  # Weekly SSD TRIM for NVMe longevity.
  services.fstrim.enable = true;
}
