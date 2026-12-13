vim.pack.add({
  { src = 'https://github.com/Saghen/blink.cmp', version = vim.version.range('^1') },
})

require('blink.cmp').setup({
  keymap = { preset = 'default' },
  completion = {
    documentation = { auto_show = true },
  },
  signature = { enabled = true },
  sources = {
    default = { 'lsp', 'path', 'snippets', 'buffer' },
  },
  fuzzy = {
    implementation = 'lua',
  },
})
