return {
  {
    "catppuccin/nvim",
    name = "catppuccin",
    lazy = false,
    priority = 1000,
    opts = {
      flavour = "mocha",
      transparent = true,
      transparent_background = true,
      styles = {
        sidebars = "transparent",
        floats = "transparent",
      },
      integrations = {
        bufferline = true, -- << aqui ativa o bufferline automaticamente
        aerial = true,
        alpha = true,
        cmp = true,
        dashboard = true,
        flash = true,
        fzf = true,
        grug_far = true,
        gitsigns = true,
        headlines = true,
        illuminate = true,
        indent_blankline = { enabled = true },
        leap = true,
        lsp_trouble = true,
        mason = true,
        markdown = true,
        mini = true,
        native_lsp = {
          enabled = true,
          underlines = {
            errors = { "undercurl" },
            hints = { "undercurl" },
            warnings = { "undercurl" },
            information = { "undercurl" },
          },
        },
        navic = { enabled = true, custom_bg = "lualine" },
        neotest = true,
        neotree = true,
        noice = true,
        notify = true,
        semantic_tokens = true,
        snacks = true,
        telescope = true,
        treesitter = true,
        treesitter_context = true,
        which_key = true,
      },
    },
  },
  {
    "LazyVim/LazyVim",
    opts = {
      -- Noctalia palette: lua/matugen.lua is a module, not a :colorscheme,
      -- so apply it with a function. It reloads itself on SIGUSR1.
      -- Background cleared afterwards so kitty's 0.65 opacity shows through
      -- (lua/config/transparency.lua, also re-applied on palette reload).
      colorscheme = function()
        require("matugen").setup()
        require("config.transparency").apply()
      end,
    },
  },
}
