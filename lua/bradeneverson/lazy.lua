-- Bootstrap lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  local out = vim.fn.system({
    "git", "clone", "--filter=blob:none", "--branch=stable",
    "https://github.com/folke/lazy.nvim.git", lazypath,
  })
  if vim.v.shell_error ~= 0 then
    vim.api.nvim_echo({
      { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
      { out, "WarningMsg" },
    }, true, {})
    return
  end
end
vim.opt.rtp:prepend(lazypath)

-- Plugin configuration lives in after/plugin/*.lua, which Neovim sources
-- after every plugin below has loaded (same as it worked with packer).
require("lazy").setup({
  spec = {
    { "nvim-telescope/telescope.nvim", tag = "0.1.8", dependencies = { "nvim-lua/plenary.nvim" } },
    { "akinsho/toggleterm.nvim", version = "*" },
    "Civitasv/cmake-tools.nvim",
    "ThePrimeagen/vim-be-good",
    { "vague2k/vague.nvim", name = "vague", priority = 1000 },
    { "nvim-treesitter/nvim-treesitter", branch = "main", build = ":TSUpdate" },
    { "ThePrimeagen/harpoon", branch = "master" }, -- harpoon v1 API
    "mbbill/undotree",
    "tpope/vim-fugitive",
    "mfussenegger/nvim-dap",
    "xiyaowong/transparent.nvim",

    -- LSP / completion
    "neovim/nvim-lspconfig",
    "mason-org/mason.nvim",
    "mason-org/mason-lspconfig.nvim",
    "mrcjkb/rustaceanvim",
    "hrsh7th/nvim-cmp",
    "hrsh7th/cmp-nvim-lsp",
    "L3MON4D3/LuaSnip",
  },
  -- Load everything at startup, like packer did
  defaults = { lazy = false },
  install = { colorscheme = { "vague" } },
  rocks = { enabled = false }, -- no plugins need luarocks
  checker = { enabled = false },
  change_detection = { notify = false },
})
