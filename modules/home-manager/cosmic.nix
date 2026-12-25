{
  lib,
  pkgs,
  ...
}:

{
  # rasmus-kirk/nix-config pattern: copy declarative COSMIC config files with
  # rsync so COSMIC remains able to read and write ~/.config/cosmic/ freely.
  home.activation.copyCosmicConfig = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    mkdir -p "$HOME/.config/cosmic"
    ${pkgs.rsync}/bin/rsync -r --checksum --chmod=Du+rwx,Fu+rw \
      "${./cosmic/config}/" "$HOME/.config/cosmic/"
  '';
}
