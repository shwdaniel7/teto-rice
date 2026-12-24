-- F1: cola de atalhos
local M = {}
local texto = [[
 O BASICO DO VIM
   i          comecar a escrever        Esc      parar de escrever
   u          desfazer                  dd       recortar a linha
   yy         copiar a linha            p        colar
   w / b      pular palavra             gg / G   comeco / fim do arquivo
   ciw        trocar a palavra          Espaco   menu com tudo (espere 1 s)

 IGUAL AO VSCODE
   Ctrl+S     salvar                    Ctrl+Z / Y     desfazer / refazer
   Ctrl+P     abrir arquivo             Ctrl+Shift+P   todos os comandos
   Ctrl+B     arquivos ao lado          Ctrl+' ou F4   terminal
   Ctrl+F     procurar no arquivo       Ctrl+Shift+F   procurar no projeto
   Ctrl+C X V copiar, recortar, colar   Ctrl+A         selecionar tudo
   Ctrl+/     comentar                  Ctrl+D  Ctrl+D  c   trocar iguais
   Alt+↑ ↓    mover a linha             Alt+Shift+↑ ↓  duplicar a linha
   Ctrl+Tab   proxima aba               Ctrl+W         fechar aba

 CODIGO
   F12        ir para a definicao       Shift+F12      onde e usado
   F2         renomear                  Ctrl+.         correcao rapida
   F8         proximo problema          Alt+Shift+F    formatar
   K          explicar o que e isso     Ctrl+Shift+G   git

 SAIR:  Esc, depois  :q  Enter     (ou Espaco q q)
]]
function M.abre()
  vim.cmd.stopinsert()
  Snacks.win({
    text = texto, title = " cola da teto ", title_pos = "center", footer = " q fecha ", footer_pos = "center",
    width = 78, height = 28, border = "single", bo = { modifiable = false }, wo = { wrap = false },
    keys = { q = "close", ["<esc>"] = "close", ["<F1>"] = "close" },
    on_win = function(w)
      vim.api.nvim_buf_call(w.buf, function()
        vim.fn.matchadd("Title", [[^ [A-Z][A-Z .]\+$]])
        vim.fn.matchadd("Title", [[^ SAIR:]])
      end)
    end,
  })
end
return M
