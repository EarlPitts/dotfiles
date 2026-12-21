--LSP Config
local map = vim.keymap.set

vim.lsp.enable('pyright')

vim.lsp.enable('hls')
vim.lsp.config('hls', {
  filetypes = { 'haskell', 'lhaskell', 'cabal' },
  settings = {
    haskell = {
      formattingProvider = "fourmolu"
    }
  }
})
vim.lsp.enable('purescriptls')
vim.lsp.config('purescriptls', {
  settings = {
    purescript = {
      buildCommand = "spago build --json-errors",
    },
  },
})

vim.lsp.enable('terraformls')
vim.lsp.enable('tflint')

vim.lsp.enable('erlangls')

vim.lsp.enable('phpactor')

vim.lsp.enable('rust_analyzer')

vim.lsp.enable('nixd')

local inlayHints = {
  includeInlayParameterNameHints = "all",
  includeInlayParameterNameHintsWhenArgumentMatchesName = false,
  includeInlayFunctionParameterTypeHints = true,
  includeInlayVariableTypeHints = true,
  includeInlayVariableTypeHintsWhenTypeMatchesName = false,
  includeInlayPropertyDeclarationTypeHints = true,
  includeInlayFunctionLikeReturnTypeHints = true,
  includeInlayEnumMemberValueHints = true,
}
vim.lsp.config('vtsls', {
  settings = {
    vtsls = {
      tsserver = {
        typescript = {
          inlayHints = inlayHints,
        },
        javascript = {
          inlayHints = inlayHints,
        },
        globalPlugins = {
          {
            name = "@vue/typescript-plugin",
            location = vim.fn.stdpath('data') ..
                '/mason/packages/vue-language-server/node_modules/@vue/language-server',
            languages = { "vue" },
            configNamespace = 'typescript',
          }
        },
      },
    },
  },
  filetypes = { 'typescript', 'javascript', 'vue' },
})

vim.lsp.enable('elmls')

vim.lsp.config('angularls', {
  -- Only start in Angular projects
  root_dir = function(bufnr, on_dir)
    local root = vim.fs.root(bufnr, { 'angular.json', 'workspace.json', '.angular-cli.json' })
    if root then on_dir(root) end
  end,
})
vim.lsp.enable('angularls')
vim.lsp.enable('eslint')
vim.lsp.enable({ 'vtsls', 'vue_ls' })

vim.lsp.enable('bashls')


-- Global mappings.
-- See `:help vim.diagnostic.*` for documentation on any of the below functions
map('n', '<space>e', vim.diagnostic.open_float)
map('n', '[d', function() vim.diagnostic.jump({ count = -1 }) end)
map('n', ']d', function() vim.diagnostic.jump({ count = 1 }) end)
map('n', '<space>q', vim.diagnostic.setqflist)

-- Use LspAttach autocommand to only map the following keys
-- after the language server attaches to the current buffer
vim.api.nvim_create_autocmd('LspAttach', {
  group = vim.api.nvim_create_augroup('UserLspConfig', {}),
  callback = function(ev)
    vim.diagnostic.config({ virtual_text = true })

    -- Buffer local mappings.
    -- See `:help vim.lsp.*` for documentation on any of the below functions
    local opts = { buffer = ev.buf }
    map('n', 'gD', vim.lsp.buf.declaration, opts)
    map('n', 'gd', vim.lsp.buf.definition, opts)
    map('n', 'K', vim.lsp.buf.hover, opts)
    map('n', 'gi', vim.lsp.buf.implementation, opts)
    map('n', '<space>wa', vim.lsp.buf.add_workspace_folder, opts)
    map('n', '<space>wr', vim.lsp.buf.remove_workspace_folder, opts)
    map('n', '<space>wl', function()
      print(vim.inspect(vim.lsp.buf.list_workspace_folders()))
    end, opts)
    map('n', '<space>D', vim.lsp.buf.type_definition, opts)
    map('n', '<space>rn', vim.lsp.buf.rename, opts)
    map({ 'n', 'v' }, '<space>ca', vim.lsp.buf.code_action, opts)
    map('n', 'gr', vim.lsp.buf.references, opts)
    map('n', '<space>f', function()
      vim.lsp.buf.format { filter = function(client) return client.name ~= "volar" end }
    end, opts)
    map("n", "<space>K", function()
      vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled())
    end, opts)
  end,
})



local metals_config = require("metals").bare_config()
metals_config.init_options.statusBarProvider = "on"
metals_config.settings = {
  inlayHints = {
    hintsInPatternMatch = { enable = false },
    implicitArguments = { enable = true },
    implicitConversions = { enable = false },
    inferredTypes = { enable = false },
    typeParameters = { enable = false },
  },
  defaultBspToBuildTool = true,
}

local nvim_metals_group = vim.api.nvim_create_augroup("nvim-metals", { clear = true })
vim.api.nvim_create_autocmd("FileType", {
  pattern = { "scala", "sbt", "java", "sc" },
  callback = function()
    require("metals").initialize_or_attach(metals_config)
  end,
  group = nvim_metals_group,
})

metals_config.on_attach = function(client, bufnr)
  local opts = { buffer = bufnr }
  map("v", "K", require("metals").type_of_range, opts)
  map("n", "<leader>er", function() require("metals").hover_worksheet({ border = "single" }) end, opts)
  map('n', '<space>t', require("telescope").extensions.metals.commands, opts)
  map("n", "<C-t>", require("telescope.builtin").lsp_dynamic_workspace_symbols, opts)
  map('n', '<space>n', require("metals.tvp").toggle_tree_view, opts)
  map('n', '<space>gn', require("metals.tvp").reveal_in_tree, opts)
  -- require("metals").setup_dap()
  if vim.api.nvim_buf_get_name(bufnr):match("%.worksheet%.sc$") then
    vim.lsp.inlay_hint.enable(true, { bufnr = bufnr })
  end
end
