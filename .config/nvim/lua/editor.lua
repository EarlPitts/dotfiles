local set = vim.opt

-- Indentation
set.expandtab = true  -- Use spaces instead of tabs
set.shiftround = true -- Round indent to multiple of shiftwidth
set.shiftwidth = 2    -- Indent size
set.tabstop = 2       -- How many columns a tab counts for
set.softtabstop = 2   -- Number of columns when you hit tab

-- Text Rendering
set.linebreak = true -- Wrap long lines between words
set.breakindent = true

-- Search
set.ignorecase = true -- Case insensitive search
set.smartcase = true

-- UI
set.cursorline = true               -- Highlight current line
set.cursorlineopt = 'line'          -- Don't underline line number
set.number = true                   -- Show line numbers
-- set.relativenumber = true           -- Relative number
set.title = true                    -- TODO
set.shortmess = set.shortmess + 'I' -- Turn off intro message
set.laststatus = 3                  -- Global statusline
set.showmode = false

-- Folding
set.foldmethod = 'expr'   -- Fold based on treesitter
set.foldexpr = 'v:lua.vim.treesitter.foldexpr()'
set.foldnestmax = 5       -- 5 nested fold max
set.foldlevelstart = 5    -- Open most folds by default

-- Colors
vim.cmd.colorscheme 'base16-eighties'

-- Misc
vim.opt.clipboard = 'unnamed'   -- System clipboard (primary)
vim.opt.mouse = ''

local colors = require('base16-colorscheme').colors

-- Diff colors
vim.api.nvim_set_hl(0, 'DiffAdd', { bg = '#424c3f' })
vim.api.nvim_set_hl(0, 'DiffDelete', { bg = '#462F2F' })
vim.api.nvim_set_hl(0, 'DiffChange', { bg = '#222f33' })
vim.api.nvim_set_hl(0, 'DiffText', { bg = '#2F4146' })

vim.opt.fillchars:append("diff:╱")
