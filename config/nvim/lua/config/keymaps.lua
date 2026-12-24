-- Atalhos do VSCode por cima do LazyVim. Os do Vim continuam valendo. Cola: F1
local function map(modo, tecla, acao, desc, extra)
  vim.keymap.set(modo, tecla, acao, vim.tbl_extend("force", { desc = desc, silent = true }, extra or {}))
end
local todos = { "n", "i", "x", "s" }
local function lsp(nome) return function() Snacks.picker[nome]() end end

-- arquivos e telas
map(todos, "<C-p>", function() Snacks.picker.files({ cwd = LazyVim.root(), layout = "vscode" }) end, "Abrir arquivo")
map(todos, "<C-S-p>", function() Snacks.picker.commands({ layout = "vscode" }) end, "Todos os comandos")
map(todos, "<C-S-f>", function() Snacks.picker.grep({ cwd = LazyVim.root() }) end, "Procurar no projeto")
map({ "n", "x" }, "<C-f>", function() Snacks.picker.lines() end, "Procurar no arquivo")
map("i", "<C-f>", "<esc><cmd>lua Snacks.picker.lines()<cr>", "Procurar no arquivo")
map(todos, "<C-S-h>", "<cmd>GrugFar<cr>", "Substituir no projeto")
map({ "n", "i" }, "<C-b>", "<cmd>Neotree toggle<cr>", "Arquivos ao lado")
map({ "n", "i" }, "<C-S-e>", "<cmd>Neotree focus<cr>", "Ir para os arquivos")
map({ "n", "i" }, "<C-S-g>", function() Snacks.lazygit({ cwd = LazyVim.root.git() }) end, "Git")
map({ "n", "i" }, "<C-S-m>", "<cmd>Trouble diagnostics toggle<cr>", "Problemas")
for _, t in ipairs({ "<C-'>", "<C-`>", "<F4>" }) do
  map({ "n", "i", "t" }, t, function() Snacks.terminal.toggle(nil, { cwd = LazyVim.root() }) end, "Terminal")
end
map({ "n", "i" }, "<C-n>", "<cmd>enew<cr>", "Arquivo novo")
map({ "n", "i", "t" }, "<C-Tab>", "<cmd>bnext<cr>", "Proxima aba")
map({ "n", "i", "t" }, "<C-S-Tab>", "<cmd>bprevious<cr>", "Aba anterior")
map({ "n", "i" }, "<C-w>", function() Snacks.bufdelete() end, "Fechar aba", { nowait = true })
for tecla, lado in pairs({ h = "h", j = "j", k = "k", l = "l" }) do
  map("n", "<C-" .. tecla .. ">", "<cmd>wincmd " .. lado .. "<cr>", "Mudar de janela")
  map("n", "<leader>w" .. tecla, "<cmd>wincmd " .. lado .. "<cr>", "Mudar de janela")
end

-- Ctrl+W fecha a aba, entao as janelas ficam no Espaco w
for tecla, x in pairs({ v = { "vsplit", "Dividir ao lado" }, s = { "split", "Dividir embaixo" }, d = { "close", "Fechar divisao" }, o = { "only", "So esta janela" }, w = { "wincmd w", "Proxima janela" }, ["="] = { "wincmd =", "Igualar tamanhos" } }) do
  map("n", "<leader>w" .. tecla, "<cmd>" .. x[1] .. "<cr>", x[2])
end
map("n", "<leader>|", "<cmd>vsplit<cr>", "Dividir ao lado")
map("n", "<leader>-", "<cmd>split<cr>", "Dividir embaixo")

-- editar
map("n", "<C-a>", "ggVG", "Selecionar tudo")
map("i", "<C-a>", "<esc>ggVG", "Selecionar tudo")
map("x", "<C-c>", '"+y', "Copiar")
map("s", "<C-c>", '<C-g>"+y', "Copiar")
map("x", "<C-x>", '"+d', "Recortar")
map("s", "<C-x>", '<C-g>"+d', "Recortar")
map("n", "<C-v>", '"+gP', "Colar") -- selecao em bloco: Ctrl+Q
map("x", "<C-v>", '"+P', "Colar")
map("s", "<C-v>", '<C-g>"+P', "Colar")
map({ "i", "c" }, "<C-v>", "<C-r><C-o>+", "Colar", { silent = false })
map("n", "<C-z>", "u", "Desfazer")
map("i", "<C-z>", "<C-o>u", "Desfazer")
map("x", "<C-z>", "<esc>u", "Desfazer")
for _, t in ipairs({ "<C-y>", "<C-S-z>" }) do
  map("n", t, "<C-r>", "Refazer")
  map("i", t, "<C-o><C-r>", "Refazer")
end
map("n", "<C-/>", "gcc", "Comentar", { remap = true })
map("x", "<C-/>", "gc", "Comentar", { remap = true })
map("s", "<C-/>", "<C-g>gc", "Comentar", { remap = true })
map("i", "<C-/>", "<C-o>gcc", "Comentar", { remap = true })
for tecla, base in pairs({ Down = "j", Up = "k" }) do
  map({ "n", "x", "i" }, "<A-" .. tecla .. ">", "<A-" .. base .. ">", "Mover linha", { remap = true })
end
map({ "n", "i" }, "<A-S-Down>", "<cmd>t.<cr>", "Duplicar linha")
map({ "n", "i" }, "<A-S-Up>", "<cmd>t-1<cr>", "Duplicar linha")
map({ "n", "i" }, "<C-S-k>", '<cmd>delete _<cr>', "Apagar linha")
map("x", "<Tab>", ">gv", "Mais recuo")
map("x", "<S-Tab>", "<gv", "Menos recuo")
map("i", "<C-BS>", "<C-w>", "Apagar palavra")
map("i", "<C-Del>", "<C-o>dw", "Apagar palavra")

-- codigo
map({ "n", "i" }, "<F2>", vim.lsp.buf.rename, "Renomear")
map({ "n", "i" }, "<F12>", lsp("lsp_definitions"), "Ir para a definicao")
map({ "n", "i" }, "<S-F12>", lsp("lsp_references"), "Onde e usado")
map("n", "<C-LeftMouse>", "<LeftMouse><cmd>lua Snacks.picker.lsp_definitions()<cr>", "Ir para a definicao")
map({ "n", "i", "x" }, "<C-.>", vim.lsp.buf.code_action, "Correcao rapida")
map({ "n", "i" }, "<F8>", function() vim.diagnostic.jump({ count = 1, float = true }) end, "Proximo problema")
map({ "n", "i", "x" }, "<A-S-f>", function() LazyVim.format({ force = true }) end, "Formatar")

map({ "n", "i", "x", "s", "t" }, "<F1>", function() require("config.cola").abre() end, "Cola de atalhos")
