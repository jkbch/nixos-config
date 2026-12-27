-- Web tooling (HTML, CSS, Svelte) tailored for Nix devShells without Mason.
-- Replaces LazyVim's lang.svelte extra so vtsls doesn't query a missing Mason path
-- and .svelte files don't fail Prettier formatting when prettier-plugin-svelte is absent.
local function find_svelte_ts_plugin()
  local local_plugin = vim.fs.find("node_modules/typescript-svelte-plugin", {
    upward = true,
    type = "directory",
    path = vim.uv.cwd(),
  })[1]
  if local_plugin then
    return local_plugin
  end

  local svelte_bin = vim.fn.exepath("svelteserver")
  if svelte_bin ~= "" then
    local root = vim.fs.dirname(vim.fs.dirname(vim.uv.fs_realpath(svelte_bin) or svelte_bin))
    local nix_plugin = root .. "/lib/node_modules/svelte-language-server/packages/typescript-plugin"
    if vim.uv.fs_stat(nix_plugin .. "/dist") then
      return nix_plugin
    end
  end
end

local function has_prettier_svelte(ctx)
  return vim.fn.executable("prettier") == 1
    and #vim.fs.find("node_modules/prettier-plugin-svelte", {
      upward = true,
      type = "directory",
      path = ctx.dirname,
    }) > 0
end

return {
  {
    "nvim-treesitter/nvim-treesitter",
    opts = {
      ensure_installed = { "css", "html", "svelte" },
    },
  },
  {
    "neovim/nvim-lspconfig",
    opts = function(_, opts)
      opts.servers = opts.servers or {}
      opts.servers.html = opts.servers.html or {}
      opts.servers.cssls = opts.servers.cssls or {}
      opts.servers.svelte = opts.servers.svelte or {}

      local ts_plugin = find_svelte_ts_plugin()
      if ts_plugin and opts.servers.vtsls then
        LazyVim.extend(opts.servers.vtsls, "settings.vtsls.tsserver.globalPlugins", {
          {
            name = "typescript-svelte-plugin",
            location = ts_plugin,
            enableForWorkspaceTypeScriptVersions = true,
          },
        })
      end
    end,
  },
  {
    "stevearc/conform.nvim",
    optional = true,
    opts = function(_, opts)
      opts.formatters_by_ft = opts.formatters_by_ft or {}
      opts.formatters_by_ft.svelte = function(bufnr)
        local dirname = vim.fs.dirname(vim.api.nvim_buf_get_name(bufnr))
        if has_prettier_svelte({ dirname = dirname }) then
          return { "prettier" }
        end
        return {}
      end
    end,
  },
}
