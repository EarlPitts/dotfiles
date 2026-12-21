vim.loader.enable()

vim.g.mapleader = ","
vim.g.maplocalleader = "," -- Needed for conjure

--Plugins
require 'plugins'
require 'configs'
require 'lsp'

--Editor config
require 'editor'

--Keymaps
require 'keymaps'

--Autocmds
require 'autocmd'
