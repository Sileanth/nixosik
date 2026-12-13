


-- An example helper to create a Normal mode mapping
local nmap = function(lhs, rhs, desc)
  -- See `:h vim.keymap.set()`
  -- See `:h modes`
  vim.keymap.set('n', lhs, rhs, { desc = desc })
end

Config.nmap_leader = function(suffix, rhs, desc)
  vim.keymap.set('n', '<Leader>' .. suffix, rhs, { desc = desc })
end
Config.xmap_leader = function(suffix, rhs, desc)
  vim.keymap.set('x', '<Leader>' .. suffix, rhs, { desc = desc })
end
Config.vmap_leader = function(suffix, rhs, desc)
  vim.keymap.set('v', '<Leader>' .. suffix, rhs, { desc = desc })
end




Config.nmap_leader('la', '<Cmd>lua vim.lsp.buf.code_action()<CR>',     'Actions')
Config.nmap_leader('ld', '<Cmd>lua vim.diagnostic.open_float()<CR>',   'Diagnostic popup')
Config.nmap_leader('lf', '<Cmd>lua vim.lsp.buf.format()<CR>',          'Format')
Config.nmap_leader('li', '<Cmd>lua vim.lsp.buf.implementation()<CR>',  'Implementation')
Config.nmap_leader('lh', '<Cmd>lua vim.lsp.buf.hover()<CR>',           'Hover')
Config.nmap_leader('ll', '<Cmd>lua vim.lsp.codelens.run()<CR>',        'Lens')
Config.nmap_leader('lr', '<Cmd>lua vim.lsp.buf.rename()<CR>',          'Rename')
Config.nmap_leader('lR', '<Cmd>lua vim.lsp.buf.references()<CR>',      'References')
Config.nmap_leader('ls', '<Cmd>lua vim.lsp.buf.definition()<CR>',      'Source definition')
Config.nmap_leader('lt', '<Cmd>lua vim.lsp.buf.type_definition()<CR>', 'Type definition')

nmap('[d', function() vim.diagnostic.jump({ count = 1, float = true }) end,  'Next diagnostic')
nmap(']d', function() vim.diagnostic.jump({ count = -1, float = true }) end, 'Previous diagnostic')


