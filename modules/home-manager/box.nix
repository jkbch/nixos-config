{
  config,
  pkgs,
  ...
}:

let
  user = config.home.username;
  homeDir = config.home.homeDirectory;
  stateDir = "${homeDir}/.local/state/box";

  box = pkgs.writeShellApplication {
    name = "box";
    runtimeInputs = with pkgs; [
      bubblewrap
      coreutils
    ];
    text = ''
      set -euo pipefail

      usage() {
        cat >&2 <<'EOF'
      Usage: box [OPTIONS] [--] [COMMAND...]

      Run a shell or command inside a Bubblewrap sandbox with an isolated
      home directory and network disabled by default.

      Options:
        --net          Allow network access (disabled by default)
        --rw PATH      Mount PATH read-write (repeatable; refuses $HOME)
        --ro PATH      Mount PATH read-only (repeatable)
        --opencode     Expose ~/.local/share/opencode (rw) & ~/.config/opencode (ro)
        --agy          Expose ~/.gemini (rw) for antigravity-cli
        -h, --help     Show this help

      Examples:
        box                         # Offline shell, current directory read-only
        box --rw .                  # Offline shell, current directory read-write
        box --net --opencode --rw . opencode
        oc-box                      # Shorthand for the line above
      EOF
      }

      allow_net=0
      mount_opencode=0
      mount_agy=0
      rw_paths=()
      ro_paths=()
      cmd=()

      while [ $# -gt 0 ]; do
        case "$1" in
          --net)
            allow_net=1
            shift
            ;;
          --opencode)
            mount_opencode=1
            shift
            ;;
          --agy)
            mount_agy=1
            shift
            ;;
          --rw)
            [ $# -ge 2 ] || { echo "box: --rw requires a path" >&2; exit 2; }
            rw_paths+=("$2")
            shift 2
            ;;
          --ro)
            [ $# -ge 2 ] || { echo "box: --ro requires a path" >&2; exit 2; }
            ro_paths+=("$2")
            shift 2
            ;;
          -h|--help)
            usage
            exit 0
            ;;
          --)
            shift
            cmd=("$@")
            break
            ;;
          -*)
            echo "box: unknown option: $1" >&2
            usage
            exit 2
            ;;
          *)
            cmd=("$@")
            break
            ;;
        esac
      done

      pwd_real="$(realpath -e -- "$PWD")"
      home_real="$(realpath -e -- "${homeDir}")"

      # Refuse mounting all of $HOME read-write (prevents accidental secret exposure)
      for p in "''${rw_paths[@]}"; do
        resolved="$(realpath -e -- "$p")"
        if [ "$resolved" = "$home_real" ] || [ "$resolved" = "/" ]; then
          echo "box: refusing to mount '$resolved' read-write — cd into a project directory first." >&2
          exit 1
        fi
      done

      # Persistent isolated state inside ~/.local/state/box
      mkdir -p "${stateDir}/cache" "${stateDir}/state" "${stateDir}/cargo" "${stateDir}/zsh"

      bwrap_args=(
        --tmpfs /
        --proc /proc
        --dev /dev
        --dir /tmp
        --dir /var
        --symlink /tmp /var/tmp

        # Read-only Nix store & system profiles
        --ro-bind /nix/store /nix/store
        --ro-bind /run/current-system /run/current-system
        --ro-bind /etc/profiles /etc/profiles
        --ro-bind-try /etc/static /etc/static
        --ro-bind-try /etc/ssl /etc/ssl
        --ro-bind-try /etc/passwd /etc/passwd
        --ro-bind-try /etc/group /etc/group
        --ro-bind-try /etc/hosts /etc/hosts
        --ro-bind-try /etc/nsswitch.conf /etc/nsswitch.conf
        --ro-bind-try /etc/localtime /etc/localtime
        --ro-bind-try /etc/resolv.conf /etc/resolv.conf
        --ro-bind-try /run/systemd/resolve /run/systemd/resolve
        --symlink "${pkgs.bash}/bin/sh" /bin/sh
        --symlink "${pkgs.coreutils}/bin/env" /usr/bin/env

        # Empty isolated home with persistent sandbox caches
        --dir "${homeDir}"
        --dir "${homeDir}/.config"
        --dir "${homeDir}/.local"
        --dir "${homeDir}/.local/share"
        --bind "${stateDir}/cache" "${homeDir}/.cache"
        --bind "${stateDir}/state" "${homeDir}/.local/state"
        --bind "${stateDir}/cargo" "${homeDir}/.cargo"
        --bind "${stateDir}/zsh" "${homeDir}/.local/state/zsh"

        # Read-only shell & editor config for a familiar Gruvbox prompt/git identity
        --ro-bind-try "${homeDir}/.zshrc" "${homeDir}/.zshrc"
        --ro-bind-try "${homeDir}/.zshenv" "${homeDir}/.zshenv"
        --ro-bind-try "${homeDir}/.config/starship.toml" "${homeDir}/.config/starship.toml"
        --ro-bind-try "${homeDir}/.config/git" "${homeDir}/.config/git"
        --ro-bind-try "${homeDir}/.gitconfig" "${homeDir}/.gitconfig"

        # Namespace isolation & clean environment
        --unshare-ipc
        --unshare-pid
        --unshare-uts
        --unshare-cgroup
        --hostname box
        --die-with-parent
        --clearenv
        --setenv PATH "/etc/profiles/per-user/${user}/bin:/run/current-system/sw/bin"
        --setenv HOME "${homeDir}"
        --setenv USER "${user}"
        --setenv LOGNAME "${user}"
        --setenv SHELL "/run/current-system/sw/bin/zsh"
        --setenv HISTFILE "${homeDir}/.local/state/zsh/histfile"
        --setenv SSL_CERT_FILE "${pkgs.cacert}/etc/ssl/certs/ca-bundle.crt"
        --setenv NIX_SSL_CERT_FILE "${pkgs.cacert}/etc/ssl/certs/ca-bundle.crt"
        --setenv TERM "''${TERM:-foot}"
        --setenv COLORTERM "''${COLORTERM:-truecolor}"
        --setenv LANG "en_US.UTF-8"
        --setenv EDITOR "nvim"
        --setenv VISUAL "nvim"
        --setenv BOX "1"
      )

      if [ "$allow_net" -ne 1 ]; then
        bwrap_args+=(--unshare-net)
      fi

      if [ "$mount_opencode" -eq 1 ]; then
        mkdir -p "${homeDir}/.local/share/opencode"
        bwrap_args+=(
          --bind "${homeDir}/.local/share/opencode" "${homeDir}/.local/share/opencode"
          --ro-bind-try "${homeDir}/.config/opencode" "${homeDir}/.config/opencode"
        )
      fi

      if [ "$mount_agy" -eq 1 ]; then
        mkdir -p "${homeDir}/.gemini"
        bwrap_args+=(
          --bind "${homeDir}/.gemini" "${homeDir}/.gemini"
        )
      fi

      # Mount current directory read-only by default (unless it is $HOME itself)
      if [ "$pwd_real" != "$home_real" ] && [ "$pwd_real" != "/" ]; then
        bwrap_args+=(--ro-bind "$pwd_real" "$pwd_real")
        bwrap_args+=(--chdir "$pwd_real")
      else
        bwrap_args+=(--chdir "${homeDir}")
      fi

      for p in "''${ro_paths[@]}"; do
        resolved="$(realpath -e -- "$p")"
        bwrap_args+=(--ro-bind "$resolved" "$resolved")
      done

      for p in "''${rw_paths[@]}"; do
        resolved="$(realpath -e -- "$p")"
        bwrap_args+=(--bind "$resolved" "$resolved")
      done

      if [ "''${#cmd[@]}" -gt 0 ]; then
        exec bwrap "''${bwrap_args[@]}" -- "''${cmd[@]}"
      else
        exec bwrap "''${bwrap_args[@]}" -- /run/current-system/sw/bin/zsh
      fi
    '';
  };

  ocBox = pkgs.writeShellApplication {
    name = "oc-box";
    runtimeInputs = [ box ];
    text = ''
      exec box --net --opencode --rw . -- opencode "$@"
    '';
  };
in
{
  home.packages = [
    box
    ocBox
  ];
}
