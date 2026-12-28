{
  config,
  lib,
  osConfig ? { },
  pkgs,
  ...
}:

let
  cfg = config.my.neovim;
  flakeDir = osConfig.my.nix.flakeDir or "${config.home.homeDirectory}/Config";

  # Compile Neovim's Danish spellfile offline from Nixpkgs' Hunspell dictionary
  danishSpellFile =
    pkgs.runCommand "nvim-spell-da"
      {
        nativeBuildInputs = [ pkgs.neovim-unwrapped ];
      }
      ''
        mkdir -p "$out"
        HOME="$TMPDIR" nvim --headless -u NONE \
          -c "mkspell! $out/da ${pkgs.hunspellDicts.da_DK}/share/hunspell/da_DK" \
          -c "qall!"
      '';
in
{
  options.my.neovim = {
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

    # Link top-level entries and point lazy-lock.json straight into the repo so `:Lazy update` stays tracked in Git
    xdg.configFile = {
      "nvim/init.lua".source = ./config/init.lua;
      "nvim/lazyvim.json".source = ./config/lazyvim.json;
      "nvim/lua".source = ./config/lua;
      "nvim/lazy-lock.json".source =
        config.lib.file.mkOutOfStoreSymlink "${flakeDir}/modules/home-manager/neovim/config/lazy-lock.json";
      "nvim/spell/da.utf-8.spl".source = "${danishSpellFile}/da.utf-8.spl";
    };
  };
}
