-- =============================================================================
-- copilot.lua - GitHub Copilot 内联代码补全配置
-- =============================================================================
-- 提供类似 VS Code 的 AI 代码补全功能
-- 与 CodeCompanion 互补：Copilot 负责实时补全，CodeCompanion 负责聊天/重构

return {
  "zbirenbaum/copilot.lua",
  cmd = "Copilot",
  event = "InsertEnter",
  config = function()
    require("copilot").setup({
      -- 面板设置
      panel = {
        enabled = true,
        auto_refresh = true,
        keymap = {
          jump_prev = "[[",
          jump_next = "]]",
          accept = "<CR>",
          refresh = "gr",
          open = "<M-CR>",
        },
        layout = {
          position = "bottom",
          ratio = 0.4,
        },
      },

      -- 建议设置（内联补全）
      -- 默认关闭 ghost text 建议，如需使用可手动开启：:Copilot enable
      suggestion = {
        enabled = false,
        auto_trigger = false,
        debounce = 75,
        keymap = {
          accept = "<M-l>",      -- 接受建议
          accept_word = "<M-w>", -- 接受单词
          accept_line = "<M-S-l>", -- 接受整行
          next = "<M-]>",        -- 下一个建议
          prev = "<M-[>",        -- 上一个建议
          dismiss = "<C-]>",     -- 关闭建议
        },
      },

      -- 文件类型控制
      filetypes = {
        yaml = true,
        markdown = true,
        help = false,
        gitcommit = false,
        gitrebase = false,
        hgcommit = false,
        svn = false,
        cvs = false,
        ["."] = false,
      },

      -- Copilot Node 命令路径（如需自定义）
      -- copilot_node_command = "node",

      -- 服务器配置
      server_opts_overrides = {
        settings = {
          advanced = {
            listCount = 10,        -- 建议数量
            inlineSuggestCount = 3, -- 内联建议数量
          },
        },
      },
    })

    -- 快捷键：切换 Copilot 启用/禁用（使用命令）
    vim.keymap.set("n", "<leader>at", function()
      local is_disabled = vim.g.copilot_disabled == true
      if is_disabled then
        vim.cmd("Copilot enable")
        vim.g.copilot_disabled = false
        vim.notify("Copilot 已启用", vim.log.levels.INFO)
      else
        vim.cmd("Copilot disable")
        vim.g.copilot_disabled = true
        vim.notify("Copilot 已禁用", vim.log.levels.INFO)
      end
    end, { desc = "切换 Copilot 启用状态" })
  end,
}