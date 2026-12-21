local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  local lazyrepo = "https://github.com/folke/lazy.nvim.git"
  local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
  if vim.v.shell_error ~= 0 then
    vim.api.nvim_echo({
      { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
      { out,                            "WarningMsg" },
      { "\nPress any key to exit..." },
    }, true, {})
    vim.fn.getchar()
    os.exit(1)
  end
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
  -- Navigation
  'nvim-tree/nvim-tree.lua',
  'preservim/tagbar',
  { 'nvim-telescope/telescope.nvim', dependencies = { 'nvim-lua/plenary.nvim' } },

  -- Editing
  'tpope/vim-surround',

  -- Writing
  { 'junegunn/goyo.vim',      ft = 'markdown' },
  { 'junegunn/limelight.vim', ft = 'markdown' },

  -- Analysis
  'neovim/nvim-lspconfig',
  {
    'nvim-treesitter/nvim-treesitter',
    lazy = false,
    build = ':TSUpdate'
  },
  { 'scalameta/nvim-metals', dependencies = { 'nvim-lua/plenary.nvim' } },
  { 'saghen/blink.cmp',      branch = 'v1' },
  {
    'mason-org/mason-lspconfig.nvim',
    dependencies = {
      'mason-org/mason.nvim',
      'neovim/nvim-lspconfig',
    },
  },

  -- Notes
  'vimwiki/vimwiki',
  {
    'iamcco/markdown-preview.nvim',
    build = function() vim.fn['mkdp#util#install']() end,
    ft = { 'markdown' }
  },

  -- Git TODO load these only if in git repo
  'tpope/vim-fugitive',
  -- 'airblade/vim-gitgutter',
  'lewis6991/gitsigns.nvim',
  'tpope/vim-rhubarb',
  'sindrets/diffview.nvim',

  -- Looks
  'RRethy/base16-nvim',
  'nvim-lualine/lualine.nvim',

  -- Misc
  'aserowy/tmux.nvim',
  'metakirby5/codi.vim', -- TODO ft python, codi zsh func
  { 'Olical/conjure',         ft = { 'scheme', 'racket', 'python' } },
  { 'wlangstroth/vim-racket', ft = 'scheme' },
  'chrisbra/Recover.vim',
  {
    'olimorris/codecompanion.nvim',
    dependencies = {
      'nvim-lua/plenary.nvim',
      'nvim-treesitter/nvim-treesitter',
    },
  },
})
