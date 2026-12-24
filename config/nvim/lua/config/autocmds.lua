-- o kitty usa Ctrl+Shift+P/F/E...; avisa que o nvim esta aberto para ele liberar essas teclas
local function kitty(valor)
  if vim.env.KITTY_WINDOW_ID then vim.api.nvim_ui_send("\027]1337;SetUserVar=IS_NVIM" .. valor .. "\007") end
end
kitty("=MQ==")
vim.api.nvim_create_autocmd("VimLeavePre", { callback = function() kitty("") end })

-- abriu o primeiro arquivo: mostra a arvore do lado, sem tirar o cursor do texto
vim.api.nvim_create_autocmd({ "BufReadPost", "BufNewFile" }, {
  callback = function(e)
    if vim.bo[e.buf].buftype ~= "" or vim.o.columns < 100 or vim.g.teto_arvore then return end
    vim.g.teto_arvore = true
    vim.schedule(function() pcall(vim.cmd, "Neotree show") end)
  end,
})

vim.api.nvim_create_user_command("Teto", function() require("config.cola").abre() end, { desc = "Cola de atalhos" })
