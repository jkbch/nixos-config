return {
  {
    "lervag/vimtex",
    init = function()
      -- Use zathura_simple on Wayland (avoids X11 xdotool) and skip ldd check on Nix's wrapper script
      vim.g.vimtex_view_method = "zathura_simple"
      vim.g.vimtex_view_zathura_check_libsynctex = 0
    end,
  },
}
