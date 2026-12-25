-- Yank the current file's path to the system clipboard.
local function yank_path(modifier)
  return function()
    local absolute = vim.fn.expand("%:p")
    if absolute == "" then
      Snacks.notify.warn("Buffer has no file on disk")
      return
    end

    local path = absolute
    if modifier == "relative" then
      path = vim.fs.relpath(LazyVim.root(), absolute) or absolute
    end

    vim.fn.setreg("+", path)
    Snacks.notify.info("Yanked `" .. path .. "`")
  end
end

vim.keymap.set("n", "<leader>fy", yank_path("relative"), { desc = "Yank path (root-relative)" })
vim.keymap.set("n", "<leader>fY", yank_path("absolute"), { desc = "Yank path (absolute)" })

-- Toggle comparing against the merge-base with the default branch (master or main) instead of the working tree
local default_base = nil
local saved_async_options = nil

local function toggle_default_base()
  local gitsigns = require("gitsigns")
  local git = require("neo-tree.git")
  local manager = require("neo-tree.sources.manager")
  local config = require("neo-tree").config
  local neotree_state = manager.get_state("filesystem")
  local root = LazyVim.root()

  if default_base then
    default_base = nil
    neotree_state.git_base_by_worktree = nil
    config.git_status_async_options = saved_async_options
    gitsigns.reset_base(true)
    Snacks.notify.info("Git base: working tree")
  else
    local branch, result
    for _, candidate in ipairs({ "master", "main" }) do
      local res = vim.system({ "git", "-C", root, "merge-base", "HEAD", candidate }, { text = true }):wait()
      if res.code == 0 then
        branch, result = candidate, res
        break
      end
    end
    if not result then
      Snacks.notify.error("git merge-base HEAD failed for both master and main")
      return
    end
    default_base = vim.trim(result.stdout)
    local worktree_root = git.find_worktree_info(root)
    neotree_state.git_base_by_worktree = { [worktree_root] = default_base }
    saved_async_options = config.git_status_async_options
    config.git_status_async_options = nil
    git.status(worktree_root, neotree_state.git_base_by_worktree, false, { ignored = "no" })
    gitsigns.change_base(default_base, true)
    Snacks.notify.info("Git base: " .. branch .. " (" .. default_base:sub(1, 8) .. ")")
  end
  manager.refresh("filesystem")
end

vim.keymap.set("n", "<leader>gm", toggle_default_base, { desc = "Toggle diff vs master/main" })
