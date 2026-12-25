-- NixOS integration: LSPs/formatters/linters are provided declaratively via
-- Home Manager's programs.neovim.extraPackages rather than Mason.
return {
  { "mason-org/mason.nvim", enabled = false },
  { "mason-org/mason-lspconfig.nvim", enabled = false },
  {
    "lervag/vimtex",
    init = function()
      vim.g.vimtex_view_method = "zathura"
    end,
  },
}
