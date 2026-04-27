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
        { 'nvim-telescope/telescope-fzf-native.nvim', build = 'make' },
      }
    },
    {
      'nvim-lualine/lualine.nvim',
      dependencies = { 'nvim-tree/nvim-web-devicons' }
    },
    { 'ellisonleao/gruvbox.nvim', priority = 1000, config = true },
    { 'NMAC427/guess-indent.nvim' },
    { 'ntpeters/vim-better-whitespace' },

    -- ─── LSP ────────────────────────────────────────────────────────────────
    { 'neovim/nvim-lspconfig' },
    -- Mason: instala/atualiza LSP servers de dentro do Neovim (:Mason)
    { 'williamboman/mason.nvim', opts = {} },

    -- ─── Autocomplete ────────────────────────────────────────────────────────
    {
      'hrsh7th/nvim-cmp',
      dependencies = {
        'hrsh7th/cmp-nvim-lsp',    -- sugestões do LSP
        'hrsh7th/cmp-buffer',      -- palavras já escritas no buffer (o que você pediu)
        'hrsh7th/cmp-path',        -- paths do sistema de arquivos
      },
    },
    {
      "nvim-tree/nvim-tree.lua",
      version = "*",
      lazy = false,
      dependencies = {
        "nvim-tree/nvim-web-devicons",
      },
      config = function()
        require("nvim-tree").setup {}
      end,
    },
  },
})

-- ─── Tema e statusline ───────────────────────────────────────────────────────
vim.cmd.colorscheme('gruvbox')

require('lualine').setup {
  options = { theme = 'gruvbox' }
}

require('guess-indent').setup {}

-- ─── Autocomplete (nvim-cmp) ─────────────────────────────────────────────────
local cmp = require('cmp')

cmp.setup({
  mapping = cmp.mapping.preset.insert({
    ['<C-Space>'] = cmp.mapping.complete(),       -- abre o menu manualmente
    ['<CR>']      = cmp.mapping.confirm({ select = true }), -- confirma com Enter
    ['<Tab>']     = cmp.mapping.select_next_item(),
    ['<S-Tab>']   = cmp.mapping.select_prev_item(),
    ['<C-e>']     = cmp.mapping.abort(),          -- fecha o menu
  }),
  sources = cmp.config.sources({
    { name = 'nvim_lsp' }, -- sugestões do LSP (clangd, etc.)
    { name = 'buffer' },   -- palavras já escritas no buffer atual
    { name = 'path' },     -- paths
  }),
})

-- ─── LSP: clangd (C/C++) ─────────────────────────────────────────────────────
-- Requer: apt install clangd  /  brew install llvm  /  dnf install clang-tools-extra
-- API moderna (nvim 0.11+): vim.lsp.config em vez de require('lspconfig')
vim.lsp.config('clangd', {
  cmd          = { 'clangd', '--background-index', '--clang-tidy' },
  filetypes    = { 'c', 'cpp', 'objc', 'objcpp' },
  root_markers = { 'compile_commands.json', 'compile_flags.txt', '.git' },
  capabilities = require('cmp_nvim_lsp').default_capabilities(),
})
vim.lsp.enable('clangd')

-- Keymaps compartilhados entre todos os LSPs (ativados ao anexar um buffer)
vim.api.nvim_create_autocmd('LspAttach', {
  group = vim.api.nvim_create_augroup('UserLspConfig', {}),
  callback = function(ev)
    local opts = { buffer = ev.buf }
    vim.keymap.set('n', 'gd',         vim.lsp.buf.definition,      opts) -- vai para definição
    vim.keymap.set('n', 'gD',         vim.lsp.buf.declaration,     opts)
    vim.keymap.set('n', 'K',          vim.lsp.buf.hover,           opts) -- documentação inline
    vim.keymap.set('n', 'gi',         vim.lsp.buf.implementation,  opts)
    vim.keymap.set('n', '<leader>rn', vim.lsp.buf.rename,          opts) -- renomear símbolo
    vim.keymap.set('n', '<leader>ca', vim.lsp.buf.code_action,     opts) -- code actions
    vim.keymap.set('n', 'gr',         vim.lsp.buf.references,      opts) -- referências
    vim.keymap.set('n', '[d',         vim.diagnostic.goto_prev,    opts) -- diagnóstico anterior
    vim.keymap.set('n', ']d',         vim.diagnostic.goto_next,    opts) -- próximo diagnóstico
  end,
})

-- ─── Caracteres invisíveis ───────────────────────────────────────────────────
vim.opt.list = true
vim.opt.listchars = {
  tab      = '→ ',   -- tabs aparecem como →  (sempre)
  space    = '·',    -- todos os espaços aparecem como ·
  trail    = '•',    -- trailing whitespace com símbolo diferente para destacar
  extends  = '›',    -- linha continua além da tela (nowrap)
  precedes = '‹',
  nbsp     = '␣',    -- non-breaking space
}

-- Destaca trailing whitespace em vermelho (complementa o vim-better-whitespace)
vim.api.nvim_create_autocmd({ 'BufEnter', 'InsertLeave' }, {
  callback = function()
    vim.fn.matchadd('TrailingWhitespace', [[\s\+$]], 10, -1)
  end,
})
vim.api.nvim_set_hl(0, 'TrailingWhitespace', { bg = '#cc241d', fg = '#ebdbb2' })

-- ─── Keymaps: Telescope ──────────────────────────────────────────────────────
local builtin = require('telescope.builtin')
vim.keymap.set('n', '<leader>ff', builtin.find_files,  { desc = 'Telescope find files' })
vim.keymap.set('n', '<leader>fg', builtin.live_grep,   { desc = 'Telescope live grep' })
vim.keymap.set('n', '<leader>fb', builtin.buffers,     { desc = 'Telescope buffers' })
vim.keymap.set('n', '<leader>fh', builtin.help_tags,   { desc = 'Telescope help tags' })

vim.keymap.set('n', '<leader>e',  '<cmd>NvimTreeToggle<CR>',   { desc = 'NvimTree toggle' })
vim.keymap.set('n', '<leader>ef', '<cmd>NvimTreeFindFile<CR>', { desc = 'NvimTree localizar arquivo atual' })
vim.keymap.set('n', '<leader>ec', '<cmd>NvimTreeCollapse<CR>', { desc = 'NvimTree colapsar tudo' })
