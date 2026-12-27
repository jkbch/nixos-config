usage() {
  cat >&2 <<'EOF'
Usage: box [OPTIONS] [COMMAND...]

Run a shell or command inside a Bubblewrap sandbox with an isolated
home directory, read-only $PWD, and network & Nix daemon disabled by default.
Option parsing stops at the first command name, forwarding all
remaining arguments verbatim.

Options:
  --net          Allow network access (disabled by default)
  --nix          Allow host Nix daemon socket (for `nix build` / `nix develop`)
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
allow_nix=0
rw_paths=()
ro_paths=()
cmd=()

while [ $# -gt 0 ]; do
  case "$1" in
    --net)
      allow_net=1
      shift
      ;;
    --nix)
      allow_nix=1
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
home_real="$(realpath -e -- "$BOX_HOME")"

# Refuse mounting /, $HOME, or any ancestor of $HOME (e.g. /home) read-write
for p in "${rw_paths[@]}"; do
  resolved="$(realpath -e -- "$p")"
  if [ "$resolved" = "/" ] || [ "$resolved" = "$home_real" ] || [[ "$home_real" == "$resolved/"* ]]; then
    echo "box: refusing to mount '$resolved' read-write — cd into a project directory first." >&2
    exit 1
  fi
done

# Persistent isolated state inside ~/.local/state/box
mkdir -p "$BOX_STATE_DIR/cache" "$BOX_STATE_DIR/nix" "$BOX_STATE_DIR/state" "$BOX_STATE_DIR/cargo" "$BOX_STATE_DIR/zsh" "$BOX_STATE_DIR/claude" "$BOX_STATE_DIR/codex"
[ -e "$BOX_STATE_DIR/claude.json" ] || printf '{}\n' > "$BOX_STATE_DIR/claude.json"
mkdir -p "$BOX_HOME/.local/share/opencode" "$BOX_HOME/.gemini"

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
  --symlink "$BOX_SH" /bin/sh
  --symlink "$BOX_ENV" /usr/bin/env

  # Empty isolated home with persistent sandbox caches
  --dir "$BOX_HOME"
  --dir "$BOX_HOME/.config"
  --dir "$BOX_HOME/.local"
  --dir "$BOX_HOME/.local/share"
  --bind "$BOX_STATE_DIR/cache" "$BOX_HOME/.cache"
  --bind "$BOX_STATE_DIR/nix" "$BOX_HOME/.cache/nix"
  --bind "$BOX_STATE_DIR/state" "$BOX_HOME/.local/state"
  --bind "$BOX_STATE_DIR/cargo" "$BOX_HOME/.cargo"
  --bind "$BOX_STATE_DIR/zsh" "$BOX_HOME/.local/state/zsh"

  # Agent auth & state (OpenCode & agy reuse host logins; Claude & Codex stay isolated in ~/.local/state/box)
  --bind "$BOX_HOME/.local/share/opencode" "$BOX_HOME/.local/share/opencode"
  --ro-bind-try "$BOX_HOME/.config/opencode" "$BOX_HOME/.config/opencode"
  --bind "$BOX_HOME/.gemini" "$BOX_HOME/.gemini"
  --bind "$BOX_STATE_DIR/claude" "$BOX_HOME/.claude"
  --bind "$BOX_STATE_DIR/claude.json" "$BOX_HOME/.claude.json"
  --bind "$BOX_STATE_DIR/codex" "$BOX_HOME/.codex"

  # Read-only shell & git config for a familiar Gruvbox prompt and git identity
  --ro-bind-try "$BOX_HOME/.zshrc" "$BOX_HOME/.zshrc"
  --ro-bind-try "$BOX_HOME/.zshenv" "$BOX_HOME/.zshenv"
  --ro-bind-try "$BOX_HOME/.config/starship.toml" "$BOX_HOME/.config/starship.toml"
  --ro-bind-try "$BOX_HOME/.config/git" "$BOX_HOME/.config/git"
  --ro-bind-try "$BOX_HOME/.gitconfig" "$BOX_HOME/.gitconfig"

  # Namespace isolation & clean environment
  --unshare-ipc
  --unshare-pid
  --unshare-uts
  --unshare-cgroup
  --hostname box
  --die-with-parent
  --clearenv
  --setenv PATH "/etc/profiles/per-user/$BOX_USER/bin:/run/current-system/sw/bin"
  --setenv HOME "$BOX_HOME"
  --setenv USER "$BOX_USER"
  --setenv LOGNAME "$BOX_USER"
  --setenv SHELL "/run/current-system/sw/bin/zsh"
  --setenv SSL_CERT_FILE "$BOX_CA_BUNDLE"
  --setenv NIX_SSL_CERT_FILE "$BOX_CA_BUNDLE"
  --setenv TERM "${TERM:-foot}"
  --setenv COLORTERM "${COLORTERM:-truecolor}"
  --setenv LANG "en_US.UTF-8"
  --setenv LOCALE_ARCHIVE "/run/current-system/sw/lib/locale/locale-archive"
  --setenv EDITOR "nvim"
  --setenv VISUAL "nvim"
  --setenv BOX "1"
)

if [ "$allow_net" -ne 1 ]; then
  bwrap_args+=(--unshare-net)
fi

if [ "$allow_nix" -eq 1 ]; then
  bwrap_args+=(
    --bind-try /nix/var/nix/daemon-socket /nix/var/nix/daemon-socket
    --setenv NIX_REMOTE "daemon"
  )
fi

# Mount current directory read-only by default (unless it is $HOME or /)
if [ "$pwd_real" != "$home_real" ] && [ "$pwd_real" != "/" ]; then
  bwrap_args+=(--ro-bind "$pwd_real" "$pwd_real")
  bwrap_args+=(--chdir "$pwd_real")
else
  bwrap_args+=(--chdir "$BOX_HOME")
fi

for p in "${ro_paths[@]}"; do
  resolved="$(realpath -e -- "$p")"
  bwrap_args+=(--ro-bind "$resolved" "$resolved")
done

for p in "${rw_paths[@]}"; do
  resolved="$(realpath -e -- "$p")"
  bwrap_args+=(--bind "$resolved" "$resolved")
done

if [ "${#cmd[@]}" -gt 0 ]; then
  exec bwrap "${bwrap_args[@]}" -- "${cmd[@]}"
else
  exec bwrap "${bwrap_args[@]}" -- /run/current-system/sw/bin/zsh
fi
