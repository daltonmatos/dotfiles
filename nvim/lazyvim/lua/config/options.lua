-- Inicia com as animações do Snacks desligadas (mesmo efeito do <leader>ua)
vim.g.snacks_animate = false

local options = vim.opt

options.showtabline = 0
options.guicursor = "i:block-blinkon500-blinkoff500"
options.wrap = true
