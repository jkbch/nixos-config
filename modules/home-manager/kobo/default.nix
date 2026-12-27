{
  pkgs,
  ...
}:

let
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
    text = builtins.readFile ./upkob.sh;
  };
in
{
  home.packages = with pkgs; [
    kepubify
    upkob
  ];
}
