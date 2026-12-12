return {
  {
    "stevearc/conform.nvim",
    event = "BufWritePre",
    opts = require "configs.conform",
  },

  {
    "neovim/nvim-lspconfig",
    config = function()
      require "configs.lspconfig"
    end,
  },

  {
    "nvim-treesitter/nvim-treesitter",
    -- master is frozen and breaks on nvim 0.12; main doesn't support lazy loading
    branch = "main",
    lazy = false,
    opts = {
      ensure_installed = {
        "vim",
        "lua",
        "vimdoc",
        "html",
        "css",
        "tsx",
        "typescript",
        "python",
        "sql",
        "terraform",
        "yaml",
      },
    },
  },

  {
    "hrsh7th/nvim-cmp",
    opts = {
      mapping = {
        ["<A-l>"] = require("cmp").mapping.complete(),
      },
    },
  },

  {
    "nvim-telescope/telescope.nvim",
    opts = function(_, conf)
      conf.defaults.file_ignore_patterns = {
        ".git/",
        "node_modules/",
      }
      table.insert(conf.extensions, {
        ["ui-select"] = {
          require("telescope.themes").get_dropdown {},
        },
      })
      require("telescope").load_extension "ui-select"
      require("telescope").setup(conf)
    end,

    dependencies = {
      { "nvim-telescope/telescope-ui-select.nvim" },
    },
  },

  {
    "windwp/nvim-ts-autotag",
    opts = {},
    lazy = false,
  },

  {
    "nvim-tree/nvim-tree.lua",
    cmd = { "NvimTreeToggle", "NvimTreeFocus" },
    opts = function()
      return require "configs.nvimtree"
    end,
  },
}
