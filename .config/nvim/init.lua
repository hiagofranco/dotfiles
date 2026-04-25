-- Plugins
-- Bootstrap lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  local lazyrepo = "https://github.com/folke/lazy.nvim.git"
  local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
  if vim.v.shell_error ~= 0 then
    vim.api.nvim_echo({
      { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
      { out, "WarningMsg" },
      { "\nPress any key to exit..." },
    }, true, {})
    vim.fn.getchar()
    os.exit(1)
  end
end
vim.opt.rtp:prepend(lazypath)

-- Make sure to setup `mapleader` and `maplocalleader` before
-- loading lazy.nvim so that mappings are correct.
-- This is also a good place to setup other settings (vim.opt)
vim.g.mapleader = " "
vim.g.maplocalleader = "\\"
-- User options
local options = {
  backup = false,
  cursorline = true,
  hlsearch = true,
  ignorecase = true,
  mouse = "a",
  number = true,
  relativenumber = true,
  smartcase = true,
  smartindent = true,
  swapfile = false,
  undofile = true,
  updatetime = 100,
  writebackup = false,
}

for k, v in pairs(options) do
  vim.opt[k] = v
end

require("lazy").setup({
  spec = {
    { 'numToStr/Comment.nvim', opts = {} },
    { 'lewis6991/gitsigns.nvim', opts = {} },
    {
      'nvim-telescope/telescope.nvim', version = '*',
      dependencies = {
        'nvim-lua/plenary.nvim',
        -- optional but recommended
        { 'nvim-telescope/telescope-fzf-native.nvim', build = 'make' },
      }
    },
    {
      'nvim-lualine/lualine.nvim',
      dependencies = { 'nvim-tree/nvim-web-devicons' }
    },
    { 'ellisonleao/gruvbox.nvim', priority = 1000 , config = true },
    { 'NMAC427/guess-indent.nvim' },
    { 'ntpeters/vim-better-whitespace' }
  },
})

require('lualine').setup {
  options = { theme = 'gruvbox' }
}

require('guess-indent').setup {}

vim.cmd.colorscheme('gruvbox')

-- Keymaps
-- Telescope
local builtin = require('telescope.builtin')
vim.keymap.set('n', '<leader>ff', builtin.find_files, { desc = 'Telescope find files' })
vim.keymap.set('n', '<leader>fg', builtin.live_grep, { desc = 'Telescope live grep' })
vim.keymap.set('n', '<leader>fb', builtin.buffers, { desc = 'Telescope buffers' })
vim.keymap.set('n', '<leader>fh', builtin.help_tags, { desc = 'Telescope help tags' })
