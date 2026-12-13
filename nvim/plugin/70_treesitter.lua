

vim.pack.add({
  'https://github.com/nvim-treesitter/nvim-treesitter',
  'https://github.com/nvim-treesitter/nvim-treesitter-textobjects',
})


local ts = require('nvim-treesitter')

ts.setup({
  auto_install = true,
})



vim.treesitter.language.add("plsql", {
  path = vim.fn.stdpath("config") .. "/parser/plsql.so",
})

vim.treesitter.language.add("plsql")
