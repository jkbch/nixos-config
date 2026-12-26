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
    text = ''
      set -euo pipefail

      if [ "$EUID" -eq 0 ]; then
        echo "Run upkob as your normal user (it mounts via udisksctl without sudo)." >&2
        exit 1
      fi

      book_dir="''${1:-$HOME/Books}"
      if [ ! -d "$book_dir" ]; then
        echo "Books directory not found: $book_dir" >&2
        echo "Create it (mkdir -p ~/Books) or pass a path: upkob /path/to/books" >&2
        exit 1
      fi
      book_dir="$(realpath -e -- "$book_dir")"

      staging_dir="''${XDG_CACHE_HOME:-$HOME/.cache}/upkob-staging"
      mkdir -p "$staging_dir"

      echo "Preparing books from $book_dir..."

      # 1. Incrementally convert .epub -> .kepub.epub (skips already-converted books)
      if find "$book_dir" -type f -iname '*.epub' ! -iname '*.kepub.epub' -print -quit | grep -q .; then
        kepubify --update --inplace --output "$staging_dir" "$book_dir"
      fi

      # 2. Copy non-EPUB formats (.pdf, .cbz, etc.) and pre-converted .kepub.epub
      rsync -a --exclude='.*' --include='*/' --include='*.kepub.epub' --exclude='*.epub' \
        "$book_dir/" "$staging_dir/"

      # 3. Prune staged books that were removed from $book_dir
      while IFS= read -r -d "" staged; do
        rel="''${staged#"$staging_dir"/}"
        keep=0
        if [ -f "$book_dir/$rel" ]; then
          keep=1
        elif [[ "$rel" == *.kepub.epub ]]; then
          orig="''${rel%.kepub.epub}.epub"
          [ -f "$book_dir/$orig" ] && keep=1
        fi
        if [ "$keep" -eq 0 ]; then
          rm -f "$staged"
        fi
      done < <(find "$staging_dir" -type f -print0)
      find "$staging_dir" -mindepth 1 -type d -empty -delete

      # 4. Locate USB Kobo partition labeled KOBOeReader
      dev="$(lsblk -rnpo NAME,LABEL | awk '$2 == "KOBOeReader" { print $1; exit }')"
      if [ -z "$dev" ]; then
        echo "Kobo not detected (no drive labeled KOBOeReader). Plug it in and tap 'Connect' on the Kobo." >&2
        exit 1
      fi

      mounted=0
      cleanup() {
        if [ "$mounted" -eq 1 ]; then
          sync
          udisksctl unmount --no-user-interaction -b "$dev" >/dev/null || true
        fi
      }
      trap cleanup EXIT

      mnt="$(lsblk -rnpo MOUNTPOINT "$dev" | head -n 1)"
      if [ -z "$mnt" ]; then
        echo "Mounting $dev..."
        udisksctl mount --no-user-interaction -b "$dev" >/dev/null
        mnt="$(lsblk -rnpo MOUNTPOINT "$dev" | head -n 1)"
      fi
      if [ -z "$mnt" ]; then
        echo "Failed to determine mountpoint for $dev." >&2
        exit 1
      fi
      mounted=1

      mkdir -p "$mnt/Books"
      echo "Syncing to Kobo ($mnt/Books)..."
      rsync -trv --modify-window=1 --delete "$staging_dir/" "$mnt/Books/"

      echo ""
      df -h --output=used,size,pcent "$mnt" | tail -n 1 | awk '{ printf "Kobo storage used: %s / %s (%s)\n", $1, $2, $3 }'
      echo "Unmounting Kobo..."
      sync
      udisksctl unmount --no-user-interaction -b "$dev" >/dev/null
      mounted=0
      echo "Done! Safe to unplug your Kobo."
    '';
  };
in
{
  home.packages = with pkgs; [
    kepubify
    upkob
  ];
}
