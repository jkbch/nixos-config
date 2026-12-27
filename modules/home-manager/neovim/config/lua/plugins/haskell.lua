-- Only invoke cabal_fmt when cabal-fmt is provided by the active project devShell.
return {
  {
    "stevearc/conform.nvim",
    optional = true,
    opts = function(_, opts)
      opts.formatters_by_ft = opts.formatters_by_ft or {}
      if vim.fn.executable("cabal-fmt") ~= 1 then
        opts.formatters_by_ft.cabal = {}
      end
    end,
  },
}
