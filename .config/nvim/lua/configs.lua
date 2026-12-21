-- Plugin Configs

local map = vim.keymap.set

require('nvim-treesitter').install {
  'bash',
  'c',
  'comment',
  'erlang',
  'haskell',
  'lua',
  'make',
  'markdown_inline',
  'markdown',
  'nix',
  'php',
  'purescript',
  'python',
  'regex',
  'scala',
  'scheme',
  'sql',
  'vimdoc'
}

-- Undotree
vim.cmd("packadd nvim.undotree")

-- Markdown preview
vim.g.mkdp_theme = 'light'
vim.g.mkdp_command_for_global = 1 -- Make it available for all formats

-- Gitsigns
require('gitsigns').setup {
  on_attach = function(bufnr)
    local gitsigns = require('gitsigns')

    local function map(mode, l, r, opts)
      opts = opts or {}
      opts.buffer = bufnr
      vim.keymap.set(mode, l, r, opts)
    end

    -- Navigation
    map('n', ']c', function()
      if vim.wo.diff then
        vim.cmd.normal({ ']c', bang = true })
      else
        gitsigns.nav_hunk('next')
      end
    end)

    map('n', '[c', function()
      if vim.wo.diff then
        vim.cmd.normal({ '[c', bang = true })
      else
        gitsigns.nav_hunk('prev')
      end
    end)
  end
}

-- Lualine
require('lualine').setup {
  options = {
    icons_enabled = false,
    theme = 'base16',
  },
}

require('tmux').setup({
    copy_sync = {
        enable = false,
    },
})

-- Telescope
require('telescope').setup {
  defaults = {
    wrap_results = true,
    layout_strategy = 'vertical',
    layout_config = { height = 0.95 },
    mappings = {
      i = {
        ["<esc>"] = require('telescope.actions').close,
      },
    }
  },
  pickers = {
    git_files = {
      show_untracked = true,
      follow = true -- TODO seems to have no effect
    }
  }
}

-- NvimTree
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

map('n', '<C-n>', '<cmd>NvimTreeToggle<CR>')
vim.api.nvim_create_autocmd('BufEnter', { -- Close nvim-tree is last buffer
  command = "if winnr('$') == 1 && bufname() == 'NvimTree_' . tabpagenr() | quit | endif",
  nested = true,
})

-- Remove some default keymaps
local function my_on_attach(bufnr)
  local api = require('nvim-tree.api')
  api.config.mappings.default_on_attach(bufnr)
  vim.keymap.del('n', '<C-e>', { buffer = bufnr })
  vim.keymap.del('n', '<C-k>', { buffer = bufnr })
end

require('nvim-tree').setup {
  filters = { custom = { '__pycache__', '.pytest_cache' } },
  git = { enable = false },
  renderer = {
    icons = {
      symlink_arrow = ' -> ',
      show = {
        file = false,
        folder = false,
        folder_arrow = false,
        git = false
      }
    },
    add_trailing = true -- Append slash to folder names
  },
  on_attach = my_on_attach
}

-- VimWiki
vim.g.vimwiki_list = { {
  path = '~/Personal/Wiki',
  template_path = '~/Personal/Notes/templates/',
  template_default = 'default',
  index = 'index',
  syntax = 'markdown',
  ext = '.md',
  path_html = '~/notes/',
  custom_wiki2html = '~/.config/nvim/md2html.sh',
  links_space_char = '-',
  template_ext = '.tpl'
  --    \ 'auto_export': 1}]
} }
vim.g.tagbar_type_vimwiki = {
  ctagstype = 'vimwiki',
  kinds = { 'h:header' },
  sro = '&&&',
  kind2scope = { h = 'header' },
  sort = 0,
  ctagsbin = '~/.config/nvim/vwtags.py',
  ctagsargs = 'markdown',
}

-- Diffview
require 'diffview'.setup {
  use_icons = false
}

-- Tagbar Haskell
vim.g.tagbar_type_haskell = {
  ctagsbin = 'hasktags',
  ctagsargs = '-x -c -o-',
  kinds = {
    'm:modules:0:1',
    'd:data: 0:1',
    'd_gadt: data gadt:0:1',
    't:type names:0:1',
    'nt:new types:0:1',
    'c:classes:0:1',
    'cons:constructors:1:1',
    'c_gadt:constructor gadt:1:1',
    'c_a:constructor accessors:1:1',
    'ft:function types:1:1',
    'fi:function implementations:0:1',
    'i:instance:0:1',
    'o:others:0:1'
  },
  sro = '.',
  kind2scope = {
    m = 'module',
    c = 'class',
    d = 'data',
    t = 'type',
    i = 'instance'
  },
  scope2kind = {
    module   = 'm',
    class    = 'c',
    data     = 'd',
    type     = 't',
    instance = 'i'
  }
}

-- Tagbar Scala Support
vim.g.tagbar_type_scala   = {
  ctagstype = 'scala',
  kinds = {
    'p:packages:1',
    'V:values',
    'v:variables',
    'T:types',
    't:traits',
    'o:objects',
    'a:aclasses',
    'c:classes',
    'r:cclasses',
    'm:methods'
  }
}

-- CodeCompanion
require("codecompanion").setup({
  interactions = {
    chat = {
      adapter = {
        name = "copilot",
        model = "claude-opus-5.5",
      },
    },
  },
})
map('ca', 'cc', function()
  return vim.fn.getcmdtype() == ':' and vim.fn.getcmdline() == 'cc' and 'CodeCompanion' or 'cc'
end, { expr = true })

-- Blink
require('blink.cmp').setup({
  fuzzy = { implementation = 'lua', },
  completion = {
    menu = {
      auto_show = false,
      draw = {
        columns = { { 'label', 'label_description', gap = 1 }, { 'kind' }, { 'module' } },
        components = {
          module = {
            text = function(ctx)
              return ctx.item.detail or ''
            end,
          },
        },
      },
    },
    list = { selection = { preselect = false, auto_insert = true }}
  },
  signature = { enabled = true },
  sources = {
    default = {'path', 'lsp', 'buffer'},
    providers = {
      buffer = {min_keyword_length = 3},
      lsp = {
        fallbacks = {},
        transform_items = function(_, items)
          local function clean(s)
            if type(s) ~= 'string' then return s end
            return (s:gsub('%s*\r?\n%s*', ' '))
          end

          for _, item in ipairs(items) do
            item.label = clean(item.label)
            if item.detail then item.detail = clean(item.detail) end
            if item.labelDetails then
              item.labelDetails.detail = clean(item.labelDetails.detail)
              item.labelDetails.description = clean(item.labelDetails.description)
            end
          end
          return items
        end,
      },
      path = {fallbacks = {'lsp'}},
    },
  },
  keymap = {
    preset = 'default',
    ['<C-n>'] = { 
      function(cmp) 
        if cmp.is_visible() then
          cmp.select_next()
        else
          cmp.show()
        end
      end 
    },
  },
})

-- Mason
require("mason").setup()
require("mason-lspconfig").setup({
  automatic_enable = false,
})
