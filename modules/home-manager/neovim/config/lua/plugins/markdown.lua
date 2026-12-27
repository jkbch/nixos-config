-- Disable marksman (.NET runtime), markdownlint-cli2, markdown-toc, and markdown-preview.nvim
-- from the lang.markdown extra (render-markdown.nvim handles inline rendering).
return {
  { "iamcco/markdown-preview.nvim", enabled = false },
  {
    "mfussenegger/nvim-lint",
    opts = function(_, opts)
      opts.linters_by_ft = opts.linters_by_ft or {}
      opts.linters_by_ft.markdown = {}
    end,
  },
  {
    "stevearc/conform.nvim",
    opts = function(_, opts)
      opts.formatters_by_ft = opts.formatters_by_ft or {}
      local md_formatters = vim.fn.executable("prettier") == 1 and { "prettier" } or {}
      opts.formatters_by_ft.markdown = md_formatters
      opts.formatters_by_ft["markdown.mdx"] = md_formatters
    end,
  },
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        marksman = { enabled = false },
      },
    },
  },
}
