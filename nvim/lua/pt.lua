-- Adaptações para teclado PT-PT. Teclas difíceis:
--   [ ] { } = AltGr+8/9/7/0    @ = AltGr+2    ` ~ ^ = teclas mortas
local map = vim.keymap.set

-- ç = ':' (sem Shift)
map({ 'n', 'x' }, 'ç', ':', { desc = 'Linha de comandos' })

-- jk sai do insert (além de Caps -> Esc)
map('i', 'jk', '<Esc>', { desc = 'Sair do insert' })

-- ^ é tecla morta: H/L = início/fim de linha
map({ 'n', 'x', 'o' }, 'H', '^', { desc = 'Início da linha' })
map({ 'n', 'x', 'o' }, 'L', '$', { desc = 'Fim da linha' })

-- { } (parágrafo) -> ( ), que são só Shift+8/9; raramente usas frases
map({ 'n', 'x', 'o' }, '(', '{', { desc = 'Parágrafo anterior' })
map({ 'n', 'x', 'o' }, ')', '}', { desc = 'Parágrafo seguinte' })

-- Macros: gravar com qq, repetir com Q (em vez de @q)
map('n', 'Q', '@q', { desc = 'Repetir macro q' })

-- Diagnósticos (substitui [d e ]d)
map('n', '<leader>dn', function() vim.diagnostic.jump { count = 1, float = true } end,  { desc = 'Diagnóstico seguinte' })
map('n', '<leader>dp', function() vim.diagnostic.jump { count = -1, float = true } end, { desc = 'Diagnóstico anterior' })
map('n', '<leader>dd', vim.diagnostic.open_float, { desc = 'Ver diagnóstico' })
map('n', '<leader>dl', vim.diagnostic.setloclist, { desc = 'Lista de diagnósticos' })

-- Quickfix (substitui [q e ]q)
map('n', '<leader>co', '<cmd>copen<CR>',  { desc = 'Abrir quickfix' })
map('n', '<leader>cn', '<cmd>cnext<CR>',  { desc = 'Quickfix seguinte' })
map('n', '<leader>cp', '<cmd>cprev<CR>',  { desc = 'Quickfix anterior' })

-- Buffers (substitui [b e ]b)
map('n', '<leader>bn', '<cmd>bnext<CR>',     { desc = 'Buffer seguinte' })
map('n', '<leader>bp', '<cmd>bprevious<CR>', { desc = 'Buffer anterior' })
map('n', '<leader>bd', '<cmd>bdelete<CR>',   { desc = 'Fechar buffer' })

-- Splits (<leader>s já é do Telescope no kickstart, por isso uso w)
map('n', '<leader>wv', '<cmd>vsplit<CR>', { desc = 'Split vertical' })
map('n', '<leader>ws', '<cmd>split<CR>',  { desc = 'Split horizontal' })
map('n', '<leader>wc', '<cmd>close<CR>',  { desc = 'Fechar split' })

-- Guardar / sair
map('n', '<leader>w<leader>', '<cmd>write<CR>', { desc = 'Guardar' })

-- Mover linhas selecionadas
map('x', 'J', ":m '>+1<CR>gv=gv", { desc = 'Mover linhas para baixo' })
map('x', 'K', ":m '<-2<CR>gv=gv", { desc = 'Mover linhas para cima' })

-- Opções
vim.opt.scrolloff = 8
vim.opt.relativenumber = true
vim.opt.shiftwidth = 2
vim.opt.tabstop = 2
vim.opt.expandtab = true


require('mini.files').setup()

-- Abrir no ficheiro atual (ou fechar se já estiver aberto)
vim.keymap.set('n', '<leader>e', function()
  local mf = require 'mini.files'
  if mf.close() then return end
  local path = vim.api.nvim_buf_get_name(0)
  mf.open(path ~= '' and path or nil, false)
end, { desc = 'Explorador de ficheiros' })

-- Abrir na raiz do projeto (pasta onde abriste o nvim)
vim.keymap.set('n', '<leader>E', function()
  require('mini.files').open(nil, false)
end, { desc = 'Explorador na raiz' })

vim.opt.autowriteall = true
vim.opt.autoread = true

local autosave = vim.api.nvim_create_augroup('AutoSave', { clear = true })

vim.api.nvim_create_autocmd({ 'InsertLeave', 'TextChanged', 'FocusLost', 'BufLeave' }, {
  group = autosave,
  desc = 'Gravar automaticamente',
  callback = function()
    if vim.g.autosave_off then return end
    if vim.bo.buftype == '' and vim.api.nvim_buf_get_name(0) ~= ''
        and vim.bo.modifiable and not vim.bo.readonly then
      vim.cmd 'silent! update'
    end
  end,
})


vim.api.nvim_create_autocmd({ 'FocusGained', 'BufEnter' }, {
  group = autosave,
  command = 'silent! checktime',
})


vim.keymap.set('n', '<leader>ta', function()
  vim.g.autosave_off = not vim.g.autosave_off
  print('Auto-save: ' .. (vim.g.autosave_off and 'desligado' or 'ligado'))
end, { desc = 'Alternar auto-save' })









