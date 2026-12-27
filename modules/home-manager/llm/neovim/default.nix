{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.cetti.llm.neovim;
in
{
  options.cetti.llm.neovim = {
    enable = lib.mkEnableOption "Neovim (LazyVim) with declarative Nix LSPs";
  };

  config = lib.mkIf cfg.enable {
    programs.neovim = {
      enable = true;
      defaultEditor = true;
      viAlias = true;
      vimAlias = true;

      # Declarative LSPs, formatters, linters, and build tools (replaces Mason on NixOS)
      # Core CLI tools (git, curl, ripgrep, fd, fzf, wl-clipboard) are provided globally by nix & terminalTools
      extraPackages = with pkgs; [
        # Treesitter & LuaSnip build deps
        gcc
        gnumake
        tree-sitter

        # Lua
        lua-language-server
        stylua

        # Bash (bashls + live ShellCheck + shfmt)
        bash-language-server
        shellcheck
        shfmt

        # Nix (LazyVim lang.nix defaults: nil + nixfmt + statix)
        nil
        nixfmt
        statix

        # Python (LazyVim lang.python defaults: pyright + ruff)
        pyright
        ruff

        # TOML (project-specific LSPs like texlab, prettier, json/html/css, rust, haskell live in project devShells)
        taplo
      ];
    };

    # Link top-level entries so ~/.config/nvim stays writable for lazy-lock.json
    xdg.configFile = {
      "nvim/init.lua".source = ./config/init.lua;
      "nvim/lazyvim.json".source = ./config/lazyvim.json;
      "nvim/lua".source = ./config/lua;
    };

    # Seed a writable lazy-lock.json on fresh installs for reproducible plugin versions
    home.activation.seedLazyLock = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      if [ ! -f "$HOME/.config/nvim/lazy-lock.json" ]; then
        run install -Dm644 ${./config/lazy-lock.json} "$HOME/.config/nvim/lazy-lock.json"
      fi
    '';
  };
}
