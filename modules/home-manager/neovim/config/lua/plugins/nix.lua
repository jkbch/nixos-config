-- NixOS integration: LSPs/formatters/linters are provided declaratively via
-- Home Manager's programs.neovim.extraPackages or per-project Nix devShells.
return {
  { "mason-org/mason.nvim", enabled = false },
  { "mason-org/mason-lspconfig.nvim", enabled = false },
}
