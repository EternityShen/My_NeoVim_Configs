-- =============================================================================
-- minimap.lua - 代码小地图插件
-- =============================================================================
-- 使用 mini.map（mini.nvim 套件）提供右侧代码缩略图
-- 无硬性 Treesitter 依赖，开箱即用

return {
  -- ─────────────────────────────────────────────
  -- 代码小地图：mini.map
  -- ─────────────────────────────────────────────
  {
    "echasnovski/mini.map",
    event = "BufReadPost",
    version = "*",
    config = function()
      local minimap = require("mini.map")

      -- 初始状态
      vim.g.minimap_open = false

      minimap.setup({
        -- 基础配置
        window = {
          side = "right",           -- 显示在右侧
          width = 20,               -- 宽度（字符数）
          winblend = 0,             -- 窗口透明度
          show_integration_count = false,
        },

        -- 集成配置
        integrations = {
          minimap.gen_integration.builtin_search(),   -- 搜索高亮
          minimap.gen_integration.diagnostic(),       -- LSP 诊断
          minimap.gen_integration.gitsigns(),         -- Git 变更（需 gitsigns）
        },

        -- 符号配置
        symbols = {
          encode = minimap.gen_encode_symbols.dot("4x2"), -- 点阵编码
        },

        -- 高亮组
        highlight = {
          line = "CursorLine",        -- 当前行
          range = "Visual",           -- 视野范围
        },
      })

      -- ─────────────────────────────────────────────
      -- 快捷键映射
      -- ─────────────────────────────────────────────
      local map = vim.keymap.set

      -- 切换小地图开关
      map("n", "<leader>mm", function()
        if vim.b.minimap_disable then
          vim.b.minimap_disable = false
          minimap.open()
          vim.g.minimap_open = true
        else
          minimap.close()
          vim.b.minimap_disable = true
          vim.g.minimap_open = false
        end
      end, { desc = "切换代码小地图" })

      -- 关闭小地图
      map("n", "<leader>mc", function()
        minimap.close()
        vim.b.minimap_disable = true
        vim.g.minimap_open = false
      end, { desc = "关闭代码小地图" })

      -- 聚焦小地图
      map("n", "<leader>mf", function()
        minimap.focus()
      end, { desc = "聚焦代码小地图" })

      -- 打开小地图
      map("n", "<leader>mo", function()
        vim.b.minimap_disable = false
        minimap.open()
        vim.g.minimap_open = true
      end, { desc = "打开代码小地图" })

      -- ─────────────────────────────────────────────
      -- 自动命令
      -- ─────────────────────────────────────────────
      local augroup = vim.api.nvim_create_augroup("MiniMapAuto", { clear = true })

      -- 进入普通文件时自动打开
      vim.api.nvim_create_autocmd("BufEnter", {
        group = augroup,
        callback = function()
          local ft = vim.bo.filetype
          local bt = vim.bo.buftype
          local excluded = { "help", "dashboard", "NvimTree", "neo-tree", "Trouble", "lazy", "mason", "notify", "noice", "TelescopePrompt", "TelescopeResults", "alpha", "terminal" }
          if bt == "" and not vim.tbl_contains(excluded, ft) and not vim.b.minimap_disable then
            minimap.open()
            vim.g.minimap_open = true
          end
        end,
      })

      -- 退出缓冲区时关闭小地图
      vim.api.nvim_create_autocmd("BufLeave", {
        group = augroup,
        callback = function()
          minimap.close()
          vim.g.minimap_open = false
        end,
      })

      -- 窗口大小改变时重绘
      vim.api.nvim_create_autocmd("VimResized", {
        group = augroup,
        callback = function()
          -- mini.map 没有 is_open()，用全局变量或状态检查
          if vim.g.minimap_open then
            minimap.refresh()
          end
        end,
      })
    end,
  },

  -- ─────────────────────────────────────────────
  -- 可选：增强 Git 变更显示
  -- ─────────────────────────────────────────────
  {
    "lewis6991/gitsigns.nvim",
    optional = true,
    opts = {
      current_line_blame = true,
      current_line_blame_opts = { delay = 300 },
    },
  },
}