




vim.pack.add({ 'https://github.com/neovim/nvim-lspconfig' })

vim.lsp.config('*', {
  capabilities = require('blink.cmp').get_lsp_capabilities(),
})

vim.lsp.config('clangd', {
  cmd = {
    'clangd',
    '--background-index',
    '--clang-tidy',
    '--header-insertion=iwyu',
    '--completion-style=detailed',
  },
})

local nixosik_flake = '(builtins.getFlake "' .. vim.fn.expand('~/Projects/nix/nixosik') .. '")'
local hostname = vim.uv.os_gethostname()
if hostname ~= 'helios' and hostname ~= 'feather' then
  hostname = 'helios'
end

vim.lsp.config('nixd', {
  settings = {
    nixd = {
      nixpkgs = {
        expr = 'import ' .. nixosik_flake .. '.inputs.nixpkgs { }',
      },
      formatting = {
        command = { 'nixfmt' },
      },
      options = {
        nixos = {
          expr = nixosik_flake .. '.nixosConfigurations.' .. hostname .. '.options',
        },
        home_manager = {
          expr = nixosik_flake .. '.nixosConfigurations.' .. hostname .. '.options.home-manager.users.type.getSubOptions []',
        },
      },
    },
  },
})

-- enable lsp
vim.lsp.enable({
  'ty',
  'clangd',
  'rust-analyzer',
  'ols',
  'nixd',
})
