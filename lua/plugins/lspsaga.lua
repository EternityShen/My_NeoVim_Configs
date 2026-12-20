-- =============================================================================
-- lspsaga.lua - Lspsaga 插件配置
-- =============================================================================
-- 提供 LSP UI 增强功能，包括代码动作、诊断信息、重命名等
-- 提供更美观和易用的 LSP 交互界面

return {
  -- Lspsaga 插件仓库
  "nvimdev/lspsaga.nvim",

  -- 依赖项
  dependencies = {
    -- Material Design 文件类型图标（需 Nerd Font v3.2+）
    { "DaikyXendo/nvim-material-icon" },
  },

  -- 插件选项
  opts = {
    -- 禁用代码灯泡图标（避免闪烁）
    lightbulb = {
      enable = false,
    },
  }
}
