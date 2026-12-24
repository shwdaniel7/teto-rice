local o = vim.opt
o.relativenumber = false -- numeros normais
o.wrap = false
o.mousemodel = "popup_setpos" -- botao direito abre menu
o.keymodel = "startsel,stopsel" -- Shift+setas seleciona
o.selectmode = "mouse,key" -- digitar troca o que esta selecionado
o.whichwrap:append("<,>,[,]") -- setas passam de uma linha para outra
o.winborder = "single"
o.selection = "exclusive" -- a selecao para no cursor
vim.g.autoformat = false -- formatar so quando pedir: Alt+Shift+F
vim.g.lazyvim_python_lsp = "pyright"
