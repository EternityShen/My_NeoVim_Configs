-- =============================================================================
-- lsp.lua - LSP 语言服务器配置
-- =============================================================================
-- 整体流程：
-- mason.nvim（安装管理 LSP 服务器）
--   → mason-lspconfig.nvim（桥接 mason 和 nvim-lspconfig）
--     → nvim-lspconfig（配置 LSP 服务器）

return {

  -- ─────────────────────────────────────────────
  -- 1. Mason：LSP 服务器安装管理器
  -- ─────────────────────────────────────────────
  {
    "williamboman/mason.nvim",
    cmd = "Mason",          -- 输入 :Mason 时加载
    build = ":MasonUpdate", -- 插件更新时同步更新 Mason 的包索引
    opts = {
      ui = {
        border = "rounded", -- 界面边框样式
        icons = {
          package_installed   = "✓", -- 已安装图标
          package_pending     = "➜", -- 安装中图标
          package_uninstalled = "✗", -- 未安装图标
        },
      },
    },
  },

  -- ─────────────────────────────────────────────
  -- 2. mason-lspconfig：Mason 和 lspconfig 的桥梁
  -- ─────────────────────────────────────────────
  {
    "williamboman/mason-lspconfig.nvim",
    event = { "BufReadPre", "BufNewFile" },
    dependencies = {
      "williamboman/mason.nvim",
      "neovim/nvim-lspconfig",
    },
    config = function()
      -- ── 通用 LSP 键位映射 ──────────────────────────
      -- 这些快捷键在任何有 LSP 支持的文件里都可以用
      local keymaps = require("config.keymaps")
      local on_attach = keymaps.lsp_on_attach

      -- ── 补全能力声明 ──────────────────────────────
      -- 告诉 LSP 服务器，Neovim 支持哪些补全特性
      -- 需要 nvim-cmp 的 LSP 扩展来增强这些能力
      local capabilities = vim.lsp.protocol.make_client_capabilities()
      -- 如果安装了 nvim-cmp，用它来增强能力（后面章节会装）
      local has_cmp, cmp_nvim_lsp = pcall(require, "cmp_nvim_lsp")
      if has_cmp then
        capabilities = cmp_nvim_lsp.default_capabilities(capabilities)
      end

      -- ── 诊断信息显示设置 ──────────────────────────
      vim.diagnostic.config({
        virtual_text = {
          prefix = "●", -- 错误/警告在行尾显示的前缀图标
        },
        signs = true, -- 在行号左侧显示错误/警告图标
        update_in_insert = false, -- 插入模式下不更新诊断（避免打字时闪烁）
        severity_sort = true, -- 按严重程度排序（错误 > 警告 > 提示）
        float = {
          border = "rounded", -- 悬浮诊断窗口的边框
          source = "always", -- 总是显示诊断来源（哪个 LSP 报告的）
        },
      })

      -- ── 设置诊断图标 ──────────────────────────────
      local signs = { Error = " ", Warn = " ", Hint = "󰠠 ", Info = " " }
      for type, icon in pairs(signs) do
        local hl = "DiagnosticSign" .. type
        vim.fn.sign_define(hl, { text = icon, texthl = hl, numhl = "" })
      end

      -- ── 行内类型提示（inlay hints）────────────────
      -- Neovim 0.10+ 原生支持，但默认关闭；这里全局开启
      -- 配合 rust-analyzer 就能看到变量类型等灰色提示
      vim.lsp.inlay_hint.enable(true)

      -- ── Tombi：TOML / Cargo.toml 配置项补全 ────────
      -- Taplo 已停止维护，nvim-lspconfig 3.0.0 将移除其支持，改用 Tombi。
      -- Tombi 默认启用 SchemaStore 目录，自动为 Cargo.toml / pyproject.toml
      -- 等文件关联官方 JSON Schema，提供：
      --   - [package] / [dependencies] / [profile.*] / [[bin]] 等配置键补全
      --   - 字段类型校验、悬浮文档
      -- 注意：依赖名和版本号补全仍由 crates.nvim 负责
      vim.lsp.config("tombi", {
        capabilities = capabilities,
      })
      vim.lsp.enable("tombi")

      -- ── 配置要自动安装的 LSP 服务器 ───────────────
      require("mason-lspconfig").setup({
        ensure_installed = {
          -- 根据你的需求添加
          "lua_ls", -- Lua（写 Neovim 配置必备）
          "tombi",  -- TOML / Cargo.toml 配置项补全
        },
        -- 自动安装上面列表中的服务器，但排除 rust_analyzer（由 rustaceanvim 处理）
        automatic_installation = function(server_name)
          return server_name ~= "rust_analyzer"
        end,
      })
    end,
  },
}
