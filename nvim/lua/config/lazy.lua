local plugin_root = vim.fn.stdpath("data") .. "/lazy"
local function bootstrap(name, repo, branch)
  local path = plugin_root .. "/" .. name
  if vim.uv.fs_stat(path) then
    return path
  end

  local lockfile = vim.fn.stdpath("config") .. "/lazy-lock.json"
  local locked = vim.fn.filereadable(lockfile) == 1
    and vim.json.decode(table.concat(vim.fn.readfile(lockfile), "\n"))[name]
  vim.fn.mkdir(plugin_root, "p")
  local staging = assert(vim.uv.fs_mkdtemp(path .. ".tmp.XXXXXX"))
  local clone = { "git", "clone", "--filter=blob:none", locked and "--no-checkout" or "--branch=" .. branch }
  local out = vim.fn.system(vim.list_extend(clone, { repo, staging }))
  if vim.v.shell_error == 0 and locked then
    out = vim.fn.system({ "git", "-C", staging, "checkout", "--detach", locked.commit })
  end
  if vim.v.shell_error ~= 0 then
    vim.fn.delete(staging, "rf")
    vim.api.nvim_echo({
      { "Failed to install " .. name .. ":\n", "ErrorMsg" },
      { out, "WarningMsg" },
    }, true, {})
    os.exit(1)
  end
  local moved, err = vim.uv.fs_rename(staging, path)
  if not moved then
    vim.fn.delete(staging, "rf")
    if not vim.uv.fs_stat(path) then
      error("Failed to install " .. name .. ": " .. err)
    end
  end
  return path
end

vim.opt.rtp:prepend(bootstrap("lazy.nvim", "https://github.com/folke/lazy.nvim.git", "stable"))
-- Make LazyVim's specs available before lazy.nvim first rewrites the lockfile.
bootstrap("LazyVim", "https://github.com/LazyVim/LazyVim.git", "main")

require("lazy").setup({
  spec = {
    -- add LazyVim and import its plugins
    { "LazyVim/LazyVim", import = "lazyvim.plugins" },
    -- import/override with your plugins
    { import = "plugins" },
  },
  defaults = {
    -- By default, only LazyVim plugins will be lazy-loaded. Your custom plugins will load during startup.
    -- If you know what you're doing, you can set this to `true` to have all your custom plugins lazy-loaded by default.
    lazy = false,
    -- It's recommended to leave version=false for now, since a lot the plugin that support versioning,
    -- have outdated releases, which may break your Neovim install.
    version = false, -- always use the latest git commit
    -- version = "*", -- try installing the latest stable version for plugins that support semver
  },
  install = { colorscheme = { "tokyonight", "habamax" } },
  checker = {
    enabled = true, -- check for plugin updates periodically
    notify = false, -- notify on update
  }, -- automatically check for plugin updates
  performance = {
    rtp = {
      -- disable some rtp plugins
      disabled_plugins = {
        "gzip",
        -- "matchit",
        -- "matchparen",
        -- "netrwPlugin",
        "tarPlugin",
        "tohtml",
        "tutor",
        "zipPlugin",
      },
    },
  },
})
