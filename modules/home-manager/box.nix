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
      Usage: box [OPTIONS] [COMMAND...]

      Run a shell or command inside a Bubblewrap sandbox with an isolated
      home directory, read-only $PWD, and network disabled by default.
      Option parsing stops at the first command name, forwarding all
      remaining arguments verbatim.

      Options:
        --net          Allow network access (disabled by default)
        --rw PATH      Mount PATH read-write (repeatable; refuses $HOME and /)
        --ro PATH      Mount PATH read-only (repeatable)
        -h, --help     Show this help

      Examples:
        box                                   # Offline shell, $PWD read-only
        box --rw .                            # Offline shell, $PWD read-write
        box --net --rw . opencode --session X # Sandboxed OpenCode
        box --net --rw . agy -c               # Sandboxed Antigravity CLI
        box --net --rw . claude --resume      # Sandboxed Claude Code
        box --net --rw . codex                # Sandboxed Codex
      EOF
      }

      allow_net=0
      rw_paths=()
      ro_paths=()
      cmd=()

      while [ $# -gt 0 ]; do
        case "$1" in
          --net)
            allow_net=1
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

      # Refuse mounting /, $HOME, or any ancestor of $HOME (e.g. /home) read-write
      for p in "''${rw_paths[@]}"; do
        resolved="$(realpath -e -- "$p")"
        if [ "$resolved" = "/" ] || [ "$resolved" = "$home_real" ] || [[ "$home_real" == "$resolved/"* ]]; then
          echo "box: refusing to mount '$resolved' read-write — cd into a project directory first." >&2
          exit 1
        fi
      done

      # Persistent isolated state inside ~/.local/state/box
      mkdir -p "${stateDir}/cache" "${stateDir}/nix" "${stateDir}/state" "${stateDir}/cargo" "${stateDir}/zsh" "${stateDir}/claude" "${stateDir}/codex"
      [ -e "${stateDir}/claude.json" ] || printf '{}\n' > "${stateDir}/claude.json"
      mkdir -p "${homeDir}/.local/share/opencode" "${homeDir}/.gemini"

      bwrap_args=(
        --tmpfs /
        --proc /proc
        --dev /dev
        --dir /tmp
        --dir /var
        --symlink /tmp /var/tmp

        # Read-only Nix store, system profiles & Nix daemon socket (for `nix build` / `nix develop`)
        --ro-bind /nix/store /nix/store
        --bind-try /nix/var/nix/daemon-socket /nix/var/nix/daemon-socket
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
        --bind "${stateDir}/nix" "${homeDir}/.cache/nix"
        --bind "${stateDir}/state" "${homeDir}/.local/state"
        --bind "${stateDir}/cargo" "${homeDir}/.cargo"
        --bind "${stateDir}/zsh" "${homeDir}/.local/state/zsh"

        # Agent auth & state (OpenCode & agy reuse host logins; Claude & Codex stay isolated in ~/.local/state/box)
        --bind "${homeDir}/.local/share/opencode" "${homeDir}/.local/share/opencode"
        --ro-bind-try "${homeDir}/.config/opencode" "${homeDir}/.config/opencode"
        --bind "${homeDir}/.gemini" "${homeDir}/.gemini"
        --bind "${stateDir}/claude" "${homeDir}/.claude"
        --bind "${stateDir}/claude.json" "${homeDir}/.claude.json"
        --bind "${stateDir}/codex" "${homeDir}/.codex"

        # Read-only shell & git config for a familiar Gruvbox prompt and git identity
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
        --setenv NIX_REMOTE "daemon"
        --setenv SSL_CERT_FILE "${pkgs.cacert}/etc/ssl/certs/ca-bundle.crt"
        --setenv NIX_SSL_CERT_FILE "${pkgs.cacert}/etc/ssl/certs/ca-bundle.crt"
        --setenv TERM "''${TERM:-foot}"
        --setenv COLORTERM "''${COLORTERM:-truecolor}"
        --setenv LANG "en_US.UTF-8"
        --setenv LOCALE_ARCHIVE "/run/current-system/sw/lib/locale/locale-archive"
        --setenv EDITOR "nvim"
        --setenv VISUAL "nvim"
        --setenv BOX "1"
      )

      if [ "$allow_net" -ne 1 ]; then
        bwrap_args+=(--unshare-net)
      fi

      # Mount current directory read-only by default (unless it is $HOME or /)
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
in
{
  home.packages = [
    box
  ];
}
