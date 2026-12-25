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
      shfmt

      # Nix
      nil
      nixd
      nixfmt
      alejandra
      statix

      # Python
      pyright
      basedpyright
      ruff

      # Rust
      rust-analyzer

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

  # Link individual config files so ~/.config/nvim stays writable for lazy-lock.json
  xdg.configFile = {
    "nvim/init.lua".source = ./config/init.lua;
    "nvim/lazyvim.json".source = ./config/lazyvim.json;
    "nvim/lua/config/lazy.lua".source = ./config/lua/config/lazy.lua;
    "nvim/lua/config/options.lua".source = ./config/lua/config/options.lua;
    "nvim/lua/config/autocmds.lua".source = ./config/lua/config/autocmds.lua;
    "nvim/lua/config/keymaps.lua".source = ./config/lua/config/keymaps.lua;
    "nvim/lua/plugins/colorscheme.lua".source = ./config/lua/plugins/colorscheme.lua;
    "nvim/lua/plugins/nix.lua".source = ./config/lua/plugins/nix.lua;
    "nvim/lua/plugins/markdown.lua".source = ./config/lua/plugins/markdown.lua;
    "nvim/lua/plugins/luasnip.lua".source = ./config/lua/plugins/luasnip.lua;
  };
}
