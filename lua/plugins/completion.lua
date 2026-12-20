-- =============================================================================
-- completion.lua - 自动补全系统
-- =============================================================================
-- nvim-cmp 是补全框架，它本身不提供补全内容
-- 补全内容来自各种"来源"（source）：
--   - LSP（代码智能补全）
--   - buffer（当前文件中已有的词）
--   - path（文件路径补全）
--   - luasnip（代码片段）

return {

  -- ─────────────────────────────────────────────
  -- 1. 代码片段引擎：LuaSnip
  -- ─────────────────────────────────────────────
  {
    "L3MON4D3/LuaSnip",
    version = "v2.*",
    build = "make install_jsregexp", -- 编译正则支持（可选）
    dependencies = {
      -- 预置的各语言代码片段集合
      "rafamadriz/friendly-snippets",
    },
    config = function()
      local luasnip = require("luasnip")
      -- 加载预置代码片段
      require("luasnip.loaders.from_vscode").lazy_load()
      -- 支持从 VSCode 格式的 snippet 文件加载（friendly-snippets 就是这种格式）

      -- LuaSnip 键映射已迁移到 keymaps.lua
    end,
  },

  -- ─────────────────────────────────────────────
  -- 2. nvim-cmp：补全框架主体
  -- ─────────────────────────────────────────────
  {
    "hrsh7th/nvim-cmp",
    event = "InsertEnter",        -- 进入插入模式时加载
    dependencies = {
      "L3MON4D3/LuaSnip",         -- 代码片段引擎
      "saadparwaiz1/cmp_luasnip", -- LuaSnip 的 cmp source
      "hrsh7th/cmp-nvim-lsp",     -- LSP 补全 source
      "hrsh7th/cmp-buffer",       -- 当前 buffer 词汇补全
      "hrsh7th/cmp-path",         -- 文件路径补全
      "hrsh7th/cmp-cmdline",      -- 命令行补全
      "onsails/lspkind.nvim",     -- 补全菜单图标（显示类型图标）
    },
    config = function()
      local cmp = require("cmp")
      local luasnip = require("luasnip")
      local lspkind = require("lspkind")

      cmp.setup({
        -- ── 代码片段扩展配置 ──────────────────────
        snippet = {
          expand = function(args)
            luasnip.lsp_expand(args.body) -- 使用 LuaSnip 展开片段
          end,
        },

        -- ── 补全窗口样式 ──────────────────────────
        window = {
          completion = cmp.config.window.bordered({
            border = "rounded",       -- 圆角边框
            winhighlight = "Normal:CmpNormal,FloatBorder:CmpBorder,CursorLine:CmpSel,Search:None",
            col_offset = -3,          -- 给左侧类型图标留出空间
            side_padding = 1,
          }), -- 带边框的补全窗口
          documentation = cmp.config.window.bordered({
            border = "rounded",
            winhighlight = "Normal:CmpDocNormal,FloatBorder:CmpDocBorder",
          }), -- 带边框的文档窗口
        },

        -- ── 键位映射 ──────────────────────────────
        mapping = require("config.keymaps").cmp_mappings(),

        -- ── 补全来源配置 ──────────────────────────
        -- 按优先级从高到低排列，排在前面的补全结果会靠前显示
        sources = cmp.config.sources({
          { name = "nvim_lsp", priority = 1000 }, -- LSP 补全（最高优先级）
          { name = "crates",   priority = 900 },  -- Cargo.toml 依赖名/版本
          { name = "luasnip",  priority = 750 },  -- 代码片段
          { name = "buffer",   priority = 500 },  -- 当前文件词汇
          { name = "path",     priority = 250 },  -- 文件路径
        }),

        -- ── 补全菜单格式化（图标、来源及模块位置）────────
        formatting = {
          fields = { "kind", "abbr", "menu" }, -- 类型图标 | 补全文字 | 来源位置
          format = lspkind.cmp_format({
            mode = "symbol_text",  -- 显示图标 + 文字
            maxwidth = 50,         -- 最大宽度
            ellipsis_char = "...", -- 超出时显示省略号
            -- 每种类型对应的不同图标（Fn 有 Fn 的图标，Mod 有 Mod 的图标……）
            symbol_map = {
              Text        = "󰉿", -- 文本
              Method      = "󰆧", -- 方法
              Function    = "󰊕", -- 函数 (Fn)
              Constructor = "", -- 构造函数
              Field       = "󰀫", -- 字段
              Variable    = "󰀫", -- 变量
              Class       = "󰠱", -- 类
              Interface   = "", -- 接口
              Module      = "󰏗", -- 模块 (Mod)
              Property    = "󰜢", -- 属性
              Unit        = "󰑭", -- 单位
              Value       = "󰎠", -- 值
              Enum        = "󰅪", -- 枚举
              Keyword     = "󰌋", -- 关键字
              Snippet     = "󰘌", -- 代码片段
              Color       = "󰏘", -- 颜色
              File        = "󰈔", -- 文件
              Reference   = "󰈇", -- 引用
              Folder      = "󰉋", -- 文件夹
              EnumMember  = "󰅪", -- 枚举成员
              Struct      = "󰆼", -- 结构体
              Event       = "", -- 事件
              Operator    = "󰆕", -- 运算符
              TypeParameter = "󰅲", -- 类型参数
            },
            -- 在每一项的前方显示类型图标（Fn 有 Fn 的图标，Mod 有 Mod 的图标……），
            -- 后方显示来源图标 + 模块位置（补项来源），右对齐显示在行尾
            before = function(entry, vim_item)
              local src = entry.source.name

              -- ──── 前方：按补全项类型显示不同图标 ────
              local kind = vim_item.kind or ""
              local kind_icon = lspkind.symbol_map[kind] or "●"
              vim_item.kind = string.format("%s %s", kind_icon, kind)

              -- ──── 后方：来源图标 + 模块位置 ────
              local source_icons = {
                nvim_lsp = "󰉿",
                crates   = "󱘗",
                luasnip  = "󰃊",
                buffer   = "󰈬",
                path     = "󰉋",
              }
              local source_paths = {
                nvim_lsp = "LSP",
                crates   = "Crates",
                luasnip  = "LuaSnip",
                buffer   = "Buffer",
                path     = "Path",
              }
              local icon = source_icons[src] or "●"
              local path_label = source_paths[src] or src or "?"
              vim_item.menu = string.format("  %s [%s]", icon, path_label)
              return vim_item
            end,
          }),
        },
      })

      -- ── 补全菜单高亮 ──────────────────────────
      -- 给“后方图标 + 模块位置”菜单文字设置统一高亮（链接到 Comment，随主题变化）
      vim.api.nvim_set_hl(0, "CmpItemMenu", { link = "Comment", default = true })
      vim.api.nvim_set_hl(0, "CmpItemKindDefault", { link = "Special", default = true })
      -- 选中项背景：链接到原生 PmenuSel，随主题（catppuccin mocha）自动变色
      vim.api.nvim_set_hl(0, "CmpSel", { link = "PmenuSel", default = true })
      vim.api.nvim_set_hl(0, "CmpNormal", { link = "NormalFloat", default = true })
      vim.api.nvim_set_hl(0, "CmpBorder", { link = "FloatBorder", default = true })

      -- ── 命令行补全 ────────────────────────────
      -- 在 : 命令行中也启用补全
      cmp.setup.cmdline(":", {
        mapping = cmp.mapping.preset.cmdline(),
        sources = cmp.config.sources({
          { name = "path" },    -- 命令行中的路径补全
          { name = "cmdline" }, -- 命令补全
        }),
      })

      -- 在 / 搜索中也启用补全
      cmp.setup.cmdline("/", {
        mapping = cmp.mapping.preset.cmdline(),
        sources = { { name = "buffer" } },
      })
    end,
  },
}
