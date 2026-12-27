-- LaTeX: spell checking
vim.api.nvim_create_autocmd("FileType", {
  pattern = "tex",
  callback = function()
    vim.opt_local.spell = true
  end,
})

-- Wrap prose at 80 columns without affecting code buffers
vim.api.nvim_create_autocmd("FileType", {
  pattern = { "tex", "markdown", "gitcommit" },
  callback = function()
    vim.opt_local.textwidth = 80
  end,
})
