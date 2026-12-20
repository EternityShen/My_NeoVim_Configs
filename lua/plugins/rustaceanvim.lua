-- =============================================================================
-- rustaceanvim.lua - RustaceanVim 插件配置
-- =============================================================================
-- 提供 Rust 语言开发的增强功能，包括 LSP 集成和开发工具
-- 完全控制 Rust Analyzer 的行为，提供更好的 Rust 开发体验

return {
  -- RustaceanVim 插件仓库
  "mrcjkb/rustaceanvim",

  -- 在打开 Rust 文件时加载
  ft = { "rust" },

  -- 依赖项
  dependencies = {
    "neovim/nvim-lspconfig",     -- LSP 配置
    "nvim-lua/plenary.nvim",     -- Lua 工具库
    "mfussenegger/nvim-dap",     -- 调试适配器协议
  },

  -- 插件选项
  opts = {
    server = {
      -- rustaceanvim 默认就是独立模式（不经过 nvim-lspconfig），无需额外设置

      -- 传给 rust-analyzer 的语言服务器设置
      default_settings = {
        ["rust-analyzer"] = {
          -- 行内类型提示（灰色文字），由 Neovim 原生渲染
          inlayHints = {
            typeHints = { enable = true },      -- 变量类型
            parameterHints = { enable = true }, -- 参数名
            chainingHints = { enable = true },  -- 方法链类型
            closureReturnTypeHints = { enable = "never" }, -- 闭包返回类型（默认关，避免太吵）
          },

          -- Cargo 配置：解决第三方库识别问题
          cargo = {
            allFeatures = true,           -- 启用所有 features
            loadOutDirsFromCheck = true,  -- 从 cargo check 读取输出目录
            buildScripts = {
              enable = true,              -- 启用 build.rs 支持
            },
            features = "all",             -- 同 allFeatures
            extraEnv = {},                -- 额外环境变量（对象，不是数组）
            extraArgs = {},               -- 额外 cargo 参数（对象，不是数组）
            targetDir = true,             -- 使用 cargo 的 target 目录
          },

          -- 诊断配置
          diagnostics = {
            enable = true,
            experimental = {
              enable = true,              -- 实验性诊断
            },
            disabled = { "unresolved-proc-macro" }, -- 忽略 proc-macro 未解析警告
            enableExperimental = true,
          },

          -- 补全配置
          completion = {
            callable = {
              snippets = "add_parentheses", -- 补全函数时加括号
            },
            autoimport = {
              enable = true,              -- 自动导入
            },
            postfix = {
              enable = true,              -- 后缀补全 (.await, .unwrap 等)
            },
          },

          -- 检查配置：使用 cargo check 而非 clippy（更快）
          check = {
            command = "check",            -- check / clippy / test
            allTargets = true,            -- 检查所有 target
            allFeatures = true,           -- 检查所有 features
            extraArgs = {},               -- 额外参数（对象，不是数组）
            extraEnv = {},                -- 额外环境变量（对象，不是数组）
            features = "all",
          },

          -- 导入配置
          imports = {
            granularity = {
              group = "module",           -- 按模块分组导入
            },
            prefix = "self",              -- 使用 self:: 前缀
            merge = {
              glob = true,                -- 合并 glob 导入
            },
          },

          -- 文件监控
          files = {
            watcher = "client",           -- 使用客户端文件监控
          },

          -- Proc Macro 支持
          procMacro = {
            enable = true,                -- 启用 proc-macro 展开
            ignored = {},                 -- 忽略的 proc-macro（对象，不是数组）
          },

          -- 工作区符号搜索
          workspace = {
            symbol = {
              search = {
                kind = "all_symbols",     -- 搜索所有符号
              },
            },
          },
        },
      },
    },

    -- DAP 调试配置
    dap = {
      adapter = {
        type = "executable",
        command = "lldb-vscode",          -- 或 "codelldb"
        name = "rt_lldb",
      },
    },
  },

  -- 插件配置函数
  config = function(_, opts)
    -- 应用配置到全局变量
    vim.g.rustaceanvim = opts
  end,
}
