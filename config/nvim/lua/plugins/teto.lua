-- Aparencia: preto, cinza e vermelho sangue, tudo quadrado
local sprites = vim.fn.expand("~/.config/teto/sprites")
local c = {
  tinta = "#12121a", fundo = "#0d0c12", linha = "#2a2430", osso = "#d8d0d4", cinza = "#948697", apagado = "#6d6272",
  teto = "#d9201f", claro = "#ee5a50", salmao = "#fe8b80", ouro = "#d6b978", trigo = "#b89a5e", verde = "#aab586", azul = "#9ba6c6", rosa = "#c98299", agua = "#a0babb",
}
local modos = {
  n = "NORMAL · i escreve", i = "ESCREVENDO · esc para", v = "SELECIONANDO", V = "SELECIONANDO", ["\22"] = "BLOCO",
  s = "SELECIONANDO", S = "SELECIONANDO", c = "COMANDO", R = "SUBSTITUINDO", t = "TERMINAL",
}

return {
  {
    "folke/tokyonight.nvim",
    opts = {
      style = "night",
      styles = { comments = { italic = true }, keywords = { italic = false, bold = true }, sidebars = "dark", floats = "dark" },
      on_colors = function(k)
        k.bg, k.bg_dark, k.bg_dark1, k.bg_float, k.bg_sidebar, k.bg_popup, k.bg_statusline = c.tinta, c.fundo, c.fundo, c.fundo, c.fundo, c.fundo, c.fundo
        k.bg_highlight, k.bg_visual, k.bg_search = "#1a1922", "#43202a", "#7a1a1f"
        k.fg, k.fg_dark, k.fg_float, k.fg_sidebar, k.fg_gutter = c.osso, "#bdb3bb", c.osso, "#bdb3bb", "#3d3444"
        k.dark3, k.dark5, k.comment = c.apagado, c.cinza, c.apagado
        k.blue, k.blue1, k.blue2, k.blue5, k.blue6, k.blue0, k.blue7 = c.salmao, c.ouro, c.azul, c.cinza, c.agua, "#7a1a1f", "#3a1a22"
        k.cyan, k.teal, k.green, k.green1, k.green2 = c.azul, c.agua, c.verde, c.salmao, c.agua
        k.magenta, k.magenta2, k.purple, k.red, k.red1 = c.teto, c.teto, c.rosa, c.teto, c.teto
        k.orange, k.yellow = c.ouro, c.trigo
        k.border, k.border_highlight, k.terminal_black = c.linha, c.teto, c.linha
        k.error, k.warning, k.info, k.hint, k.todo = c.teto, c.ouro, c.azul, c.agua, c.teto
        k.git = { add = c.verde, change = c.ouro, delete = c.teto, ignore = c.apagado }
      end,
      on_highlights = function(h)
        h.CursorLineNr = { fg = c.teto, bold = true }
        h.LineNr, h.LineNrAbove, h.LineNrBelow = { fg = "#4d4354" }, { fg = "#4d4354" }, { fg = "#4d4354" }
        h.WinSeparator = { fg = c.linha }
        h.FloatBorder, h.FloatTitle = { fg = c.teto, bg = c.fundo }, { fg = c.tinta, bg = c.teto, bold = true }
        h.FloatFooter = { fg = c.cinza, bg = c.fundo }
        h.Title = { fg = c.teto, bold = true }
        h.MatchParen = { fg = c.osso, bg = "#7a1a1f", bold = true }
        h.Cursor = { fg = c.tinta, bg = c.teto }
        h.SnacksDashboardHeader, h.SnacksDashboardIcon, h.SnacksDashboardKey = { fg = c.teto }, { fg = c.teto }, { fg = c.teto, bold = true }
        h.SnacksDashboardDesc, h.SnacksDashboardFooter, h.SnacksDashboardSpecial = { fg = c.osso }, { fg = c.cinza }, { fg = c.teto }
        h.SnacksPickerInputBorder, h.SnacksPickerInputTitle = { fg = c.teto, bg = c.fundo }, { fg = c.tinta, bg = c.teto, bold = true }
        h.WhichKeyDesc, h.WhichKey, h.WhichKeyGroup = { fg = c.osso }, { fg = c.teto, bold = true }, { fg = c.ouro }
        h.SnacksIndent, h.SnacksIndentScope = { fg = "#221e28" }, { fg = "#7a1a1f" }
        h.NeoTreeGitUntracked, h.NeoTreeGitModified, h.NeoTreeGitUnstaged = { fg = c.verde }, { fg = c.ouro }, { fg = c.ouro }
        h["@variable.builtin"], h["@constructor"] = { fg = c.rosa, italic = true }, { fg = c.salmao }
        h.NeoTreeDirectoryIcon, h.NeoTreeDirectoryName, h.NeoTreeRootName = { fg = c.teto }, { fg = c.osso }, { fg = c.teto, bold = true }
      end,
    },
  },
  { "LazyVim/LazyVim", opts = { colorscheme = "tokyonight-night" } },

  { -- tela inicial com a Teto
    "folke/snacks.nvim",
    opts = {
      scroll = { enabled = false },
      dashboard = {
        width = 52,
        preset = {
          keys = {
            { icon = "󰈞 ", key = "f", desc = "abrir arquivo", action = ":lua Snacks.dashboard.pick('files')" },
            { icon = "󰋚 ", key = "r", desc = "recentes", action = ":lua Snacks.dashboard.pick('oldfiles')" },
            { icon = "󰝒 ", key = "n", desc = "arquivo novo", action = ":ene | startinsert" },
            { icon = "󰍉 ", key = "g", desc = "procurar texto", action = ":lua Snacks.dashboard.pick('live_grep')" },
            { icon = "󰙅 ", key = "e", desc = "arquivos ao lado", action = ":Neotree toggle" },
            { icon = "󰌌 ", key = "a", desc = "cola de atalhos (F1)", action = ":Teto" },
            { icon = "󰒓 ", key = "c", desc = "configurar", action = ":lua Snacks.dashboard.pick('files', {cwd = vim.fn.stdpath('config')})" },
            { icon = "󰚰 ", key = "u", desc = "atualizar plugins", action = ":Lazy update" },
            { icon = "󰩈 ", key = "q", desc = "sair", action = ":qa" },
          },
        },
        sections = {
          { section = "terminal", cmd = "cat " .. sprites .. "/happy.corpo.ans; sleep .1", height = 15, indent = 11, padding = 1, ttl = math.huge },
          { text = { { "bora codar, " .. (vim.env.USER or "voce"), hl = "SnacksDashboardHeader" } }, align = "center", padding = 1 },
          { section = "keys", gap = 0, padding = 1 },
        },
      },
    },
  },

  { -- barra de baixo: diz em que modo voce esta e como sair dele
    "nvim-lualine/lualine.nvim",
    opts = function(_, o)
      local pt = { bg = c.linha, fg = c.osso }
      local function modo(cor) return { a = { bg = cor, fg = c.tinta, gui = "bold" }, b = pt, c = { bg = c.fundo, fg = c.cinza } } end
      o.options.theme = { normal = modo(c.teto), insert = modo(c.osso), visual = modo(c.ouro), replace = modo(c.salmao), command = modo(c.rosa), terminal = modo(c.verde), inactive = modo(c.linha) }
      o.options.section_separators, o.options.component_separators = "", ""
      o.sections.lualine_a = { function() return modos[vim.fn.mode()] or vim.fn.mode() end }
      o.sections.lualine_z = { function() return "F1 ajuda" end }
    end,
  },
  { "folke/which-key.nvim", opts = function(_, o)
      o.win = { border = "single" }
      for _, g in ipairs(o.spec or {}) do
        for _, x in ipairs(g) do if type(x) == "table" and x[1] == "<leader>w" then x.proxy, x.expand, x.group = nil, nil, "janelas" end end
      end
  end },
  { "akinsho/bufferline.nvim", opts = { options = { always_show_bufferline = true, separator_style = "thin", indicator = { style = "underline" }, offsets = { { filetype = "neo-tree", text = "ARQUIVOS", highlight = "NeoTreeRootName", text_align = "left" } }, show_buffer_close_icons = true } } },
  { "nvim-neo-tree/neo-tree.nvim", opts = {
      default_component_configs = { container = { enable_character_fade = false } },
      window = { width = 30, mappings = { ["<2-LeftMouse>"] = "open", ["<LeftRelease>"] = "open" } },
      filesystem = { filtered_items = { visible = true, hide_dotfiles = false, hide_gitignored = true } },
      popup_border_style = "single",
  } },
  { "Bekaboo/dropbar.nvim", event = "LazyFile", opts = {} }, -- caminho do arquivo em cima do texto
}
