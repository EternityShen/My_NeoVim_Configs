-- =============================================================================
-- markdown-preview.lua - Markdown 预览插件（普通模式预览，编辑模式源码）
-- =============================================================================

return {
  -- ─────────────────────────────────────────────
  -- 行内渲染：render-markdown.nvim
  -- ─────────────────────────────────────────────
  -- 普通模式：渲染标题、代码块、表格、复选框、链接图标等
  -- 插入模式：显示原始 Markdown 源码
  {
    "MeanderingProgrammer/render-markdown.nvim",
    ft = { "markdown", "Avante" },
    dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-mini/mini.icons" },
    opts = {
      -- 启用的文件类型
      file_types = { "markdown", "Avante" },

      -- 是否在普通模式启用渲染（插入模式自动禁用）
      enabled = true,

      -- 渲染模式：normal=仅普通模式，true=所有模式
      render_modes = { "n", "c", "t" },

      -- 防止过长文件卡顿
      max_file_size = 10.0,  -- MB

      -- ─────────────────────────────────────────────
      -- 标题渲染
      -- ─────────────────────────────────────────────
      heading = {
        enabled = true,
        sign = true,
        position = "overlay",  -- overlay/inline
        icons = { "󰲡 ", "󰲣 ", "󰲥 ", "󰲧 ", "󰲩 ", "󰲫 " },
        backgrounds = {
          "RenderMarkdownH1Bg", "RenderMarkdownH2Bg", "RenderMarkdownH3Bg",
          "RenderMarkdownH4Bg", "RenderMarkdownH5Bg", "RenderMarkdownH6Bg",
        },
        foregrounds = {
          "RenderMarkdownH1", "RenderMarkdownH2", "RenderMarkdownH3",
          "RenderMarkdownH4", "RenderMarkdownH5", "RenderMarkdownH6",
        },
      },

      -- ─────────────────────────────────────────────
      -- 代码块渲染
      -- ─────────────────────────────────────────────
      code = {
        enabled = true,
        sign = true,
        style = "full",  -- full/normal/language/none
        position = "left",
        language_pad = 0,
        disable_background = { "diff" },
        border = "thin",  -- none/thin/thick
        above = "▄",
        below = "▀",
        highlight = "RenderMarkdownCode",
        highlight_inline = "RenderMarkdownCodeInline",
      },

      -- ─────────────────────────────────────────────
      -- 表格渲染
      -- ─────────────────────────────────────────────
      table = {
        enabled = true,
        render_modes = { "n", "c", "t" },
        style = "full",  -- full/normal/none
        cell = "padded",  -- padded/raw
        padding = 1,
        min_width = 0,
      },

      -- ─────────────────────────────────────────────
      -- 复选框渲染
      -- ─────────────────────────────────────────────
      checkbox = {
        enabled = true,
        render_modes = { "n", "c", "t" },
        unchecked = { icon = "󰄱 ", highlight = "RenderMarkdownUnchecked" },
        checked = { icon = "󰱒 ", highlight = "RenderMarkdownChecked" },
        custom = {
          todo = { raw = "[-]", rendered = "󰥔 ", highlight = "RenderMarkdownTodo" },
          important = { raw = "[!]", rendered = "󰅾 ", highlight = "RenderMarkdownImportant" },
        },
      },

      -- ─────────────────────────────────────────────
      -- 链接/图片渲染
      -- ─────────────────────────────────────────────
      link = {
        enabled = true,
        render_modes = { "n", "c", "t" },
        footnote = { enabled = true, superscript = true, prefix = "", suffix = "" },
        image = "󰥶 ",
        email = "󰀓 ",
        hyperlink = "󰌹 ",
        highlight = "RenderMarkdownLink",
        wiki = { icon = "󱗱 ", highlight = "RenderMarkdownWikiLink" },
        custom = {
          web = { pattern = "^http", icon = "󰖟 " },
          github = { pattern = "github%.com", icon = "󰊤 " },
          youtube = { pattern = "youtube%.com", icon = "󰗃 " },
        },
      },

      -- ─────────────────────────────────────────────
      -- 列表/引用/分隔线
      -- ─────────────────────────────────────────────
      bullet = {
        enabled = true,
        render_modes = { "n", "c", "t" },
        icons = { "●", "○", "◆", "◇" },
        highlight = "RenderMarkdownBullet",
      },

      quote = {
        enabled = true,
        render_modes = { "n", "c", "t" },
        icon = "▋",
        highlight = "RenderMarkdownQuote",
      },

      dash = {
        enabled = true,
        render_modes = { "n", "c", "t" },
        icon = "─",
        highlight = "RenderMarkdownDash",
      },

      -- ─────────────────────────────────────────────
      -- 缩进/行首
      -- ─────────────────────────────────────────────
      indent = {
        enabled = true,
        render_modes = { "n", "c", "t" },
        per_level = 2,
        skip_level = 1,
        skip_heading = true,
        icon = "│",
        highlight = "RenderMarkdownIndent",
      },

      -- ─────────────────────────────────────────────
      -- HTML/LaTeX 注释
      -- ─────────────────────────────────────────────
      html = {
        enabled = true,
        render_modes = { "n", "c", "t" },
        comment = { conceal = true },
      },

      latex = {
        enabled = true,
        render_modes = { "n", "c", "t" },
        converter = "latex2text",
        highlight = "RenderMarkdownMath",
        position = "above",
        top_pad = 0,
        bottom_pad = 0,
      },
    },
    config = function(_, opts)
      require("render-markdown").setup(opts)

      -- 快捷键切换渲染开关
      vim.keymap.set("n", "<leader>mr", "<cmd>RenderMarkdown toggle<cr>", { desc = "切换 Markdown 渲染" })
      vim.keymap.set("n", "<leader>me", "<cmd>RenderMarkdown enable<cr>", { desc = "启用 Markdown 渲染" })
      vim.keymap.set("n", "<leader>md", "<cmd>RenderMarkdown disable<cr>", { desc = "禁用 Markdown 渲染" })
    end,
  },

  -- ─────────────────────────────────────────────
  -- 备选：markview.nvim（功能更丰富，配置更复杂）
  -- ─────────────────────────────────────────────
  -- {
  --   "OXY2DEV/markview.nvim",
  --   ft = { "markdown" },
  --   dependencies = { "nvim-treesitter/nvim-treesitter" },
  --   opts = {
  --     preview = {
  --       enable = true,
  --       modes = { "n", "no", "c" },     -- 普通模式预览
  --       hybrid_modes = { "i" },          -- 插入模式混合（光标行源码，其他渲染）
  --       debounce = 50,
  --     },
  --   },
  -- },
}