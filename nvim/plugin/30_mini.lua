vim.pack.add({
  'https://github.com/nvim-mini/mini.nvim',
})

require('mini.pick').setup()

Config.nmap_leader('ff', '<Cmd>Pick files<CR>',     'Find files')
Config.nmap_leader('fg', '<Cmd>Pick grep_live<CR>', 'Live grep')
Config.nmap_leader('fb', '<Cmd>Pick buffers<CR>',   'Find buffers')
Config.nmap_leader('fh', '<Cmd>Pick help<CR>',      'Find help')
Config.nmap_leader('fr', '<Cmd>Pick resume<CR>',    'Resume picker')
