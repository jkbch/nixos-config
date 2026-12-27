{
  pkgs,
  ...
}:

{
  programs.neovim = {
    enable = true;
    defaultEditor = true;
    viAlias = true;
    vimAlias = true;

    # Declarative LSPs, formatters, linters, and build tools (replaces Mason on NixOS)
    extraPackages = with pkgs; [
      # Core LazyVim / Treesitter / LuaSnip deps
      gcc
      gnumake
      git
      curl
      ripgrep
      fd
      fzf
      tree-sitter
      wl-clipboard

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

      # LaTeX
      texlab

      # JSON / Markdown / TOML / Docker
      vscode-langservers-extracted
      marksman
      prettier
      taplo
      dockerfile-language-server
      docker-compose-language-service
      hadolint
    ];
  };

  # Link top-level entries so ~/.config/nvim stays writable for lazy-lock.json
  xdg.configFile = {
    "nvim/init.lua".source = ./config/init.lua;
    "nvim/lazyvim.json".source = ./config/lazyvim.json;
    "nvim/lua".source = ./config/lua;
  };
}
