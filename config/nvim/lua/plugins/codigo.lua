-- Linguagens e edicao. Os programas vem do Nix (~/.config/teto/nix/nvim.nix), nao do Mason
return {
  { "mason-org/mason.nvim", enabled = false },
  { "mason-org/mason-lspconfig.nvim", enabled = false },
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = { lua_ls = {}, nil_ls = {}, bashls = {}, vtsls = {}, pyright = {}, ruff = {}, html = {}, cssls = {}, jsonls = {} },
      inlay_hints = { enabled = false },
    },
  },
  { "stevearc/conform.nvim", opts = { notify_on_error = false, formatters_by_ft = { nix = { "nixfmt" }, python = { "ruff_format" } } } },
  { "nvim-treesitter/nvim-treesitter", opts = { ensure_installed = { "nix", "css", "fish", "qmljs", "kdl" } } },
  { -- Tab e Enter aceitam a sugestao
    "saghen/blink.cmp",
    opts = { keymap = { preset = "enter", ["<Tab>"] = { "select_and_accept", "snippet_forward", "fallback" }, ["<S-Tab>"] = { "snippet_backward", "fallback" } } },
  },
  { -- Ctrl+D: mais um cursor na proxima palavra igual
    "jake-stewart/multicursor.nvim",
    event = "LazyFile",
    config = function()
      local mc = require("multicursor-nvim")
      mc.setup()
      -- o primeiro Ctrl+D seleciona a palavra, os outros somam cursores; depois c troca todas
      vim.keymap.set("n", "<C-d>", "viw", { desc = "Selecionar a palavra" })
      vim.keymap.set("x", "<C-d>", function() mc.matchAddCursor(1) end, { desc = "Mais um cursor igual" })
      vim.keymap.set({ "n", "x" }, "<C-A-Down>", function() mc.lineAddCursor(1) end, { desc = "Cursor embaixo" })
      vim.keymap.set({ "n", "x" }, "<C-A-Up>", function() mc.lineAddCursor(-1) end, { desc = "Cursor em cima" })
      vim.keymap.set("n", "<A-LeftMouse>", mc.handleMouse, { desc = "Cursor no clique" })
      mc.addKeymapLayer(function(camada)
        camada("n", "<esc>", function() if mc.cursorsEnabled() then mc.clearCursors() else mc.enableCursors() end end)
      end)
    end,
  },
}
