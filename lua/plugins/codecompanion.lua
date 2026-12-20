-- =============================================================================
-- codecompanion.lua - CodeCompanion AI 编程助手插件配置
-- =============================================================================
-- 提供 AI 聊天、代码补全、内联编辑等功能
-- 支持 Nvidia NIM 作为模型提供商

return {
  "olimorris/codecompanion.nvim",
  enabled = false,
  dependencies = {
    "nvim-lua/plenary.nvim",
    "nvim-treesitter/nvim-treesitter",
  },
  event = "VeryLazy",
  opts = {
    -- 适配器配置：定义如何连接到不同的 LLM 服务
    -- 注意：自定义适配器需在 config() 中手动注册（见下方）
    adapters = {
      http = {
        -- 也可以配置本地 Ollama（可选）
        -- ollama = function()
        --   return require("codecompanion.adapters").extend("ollama", {
        --     env = {
        --       url = "http://127.0.0.1:11434",
        --     },
        --   })
        -- end,
      },
    },

    -- 默认策略配置
    strategies = {
      chat = {
        adapter = "nvidia_nim",
        roles = {
          llm = function(adapter)
            local model_name = "Nvidia NIM"
            if adapter.model then
              if type(adapter.model) == "table" and adapter.model.name then
                model_name = adapter.model.name
              elseif type(adapter.model) == "string" then
                model_name = adapter.model
              end
            elseif adapter.name then
              model_name = adapter.name
            end
            return "CodeCompanion ( " .. model_name .. ")"
          end,
          user = "用户",
        },
        keymaps = {
          close = { modes = { n = "q", i = "<C-c>" } },
          stop = { modes = { n = "<C-c>", i = "<C-c>" } },
          regenerate = { modes = { n = "gr", i = "<C-r>" } },
          send = { modes = { n = "<CR>", i = { "<CR>", "<C-s>" } } },
        },
        slash_commands = {
          ["file"] = {
            callback = "strategies.chat.slash_commands.file",
            description = "选择文件",
            opts = {
              provider = "telescope",
            },
          },
          ["buffer"] = {
            callback = "strategies.chat.slash_commands.buffer",
            description = "选择缓冲区",
            opts = {
              provider = "telescope",
            },
          },
        },
      },

      inline = {
        adapter = "nvidia_nim",
        keymaps = {
          accept_change = { modes = { n = "ga" }, description = "接受建议的更改" },
          reject_change = { modes = { n = "gr" }, description = "拒绝建议的更改" },
        },
      },

      cmd = {
        adapter = "nvidia_nim",
      },
    },

    -- 显示配置
    display = {
      action_palette = {
        provider = "telescope",
        opts = {
          show_default_actions = true,
          show_default_prompt_library = true,
        },
      },
      chat = {
        show_header_separator = true,
        show_settings = false,
        show_references = true,
        show_token_count = true,
        window = {
          layout = "vertical",
          width = 0.4,
          opts = {
            number = false,
            signcolumn = "no",
            wrap = true,
          },
        },
      },
      diff = {
        enabled = true,
        provider = "split",
        provider_opts = {
          split = {
            layout = "vertical",
            opts = {
              "vertical",
              "internal",
              "filler",
              "closeoff",
              "algorithm:patience",
              "linematch:120",
            },
          },
        },
      },
    },

    -- 提示库（可选）
    prompt_library = {
      ["代码审查"] = {
        strategy = "chat",
        description = "审查选中的代码",
        opts = {
          short_name = "review",
          auto_submit = true,
        },
        prompts = {
          {
            role = "system",
            content = "你是一位资深代码审查员。审查代码中的 bug、性能问题和最佳实践。",
          },
          {
            role = "user",
            content = "请审查这段代码：\n\n```\n<selected_text>\n```",
          },
        },
      },
      ["解释代码"] = {
        strategy = "chat",
        description = "解释选中的代码是如何工作的",
        opts = {
          short_name = "explain",
          auto_submit = true,
        },
        prompts = {
          {
            role = "system",
            content = "你是一位专家程序员。清晰简洁地解释代码。",
          },
          {
            role = "user",
            content = "解释这段代码：\n\n```\n<selected_text>\n```",
          },
        },
      },
      ["生成测试"] = {
        strategy = "chat",
        description = "为选中的代码生成单元测试",
        opts = {
          short_name = "tests",
          auto_submit = true,
        },
        prompts = {
          {
            role = "system",
            content = "你擅长编写单元测试。为给定代码生成全面的测试。",
          },
          {
            role = "user",
            content = "为这段代码生成单元测试：\n\n```\n<selected_text>\n```",
          },
        },
      },
    },
  },
  config = function(_, opts)
    require("codecompanion").setup(opts)

    -- 手动注册自定义适配器（因为 adapters_util.extend 只合并已存在的适配器）
    local config = require("codecompanion.config")
    local Adapter = require("codecompanion.adapters.http")
    config.adapters.http.nvidia_nim = function()
      local adapter = Adapter.extend("openai_compatible", {
        name = "nvidia_nim",
        vendor = "nvidia",
        formatted_name = "Nvidia NIM",
        roles = {
          llm = "assistant",
          user = "user",
        },
        url = "https://integrate.api.nvidia.com/v1/chat/completions",
        env = {
          api_key = "NVIDIA_API_KEY",
        },
        headers = {
          ["Content-Type"] = "application/json",
          ["Authorization"] = "Bearer ${api_key}",
        },
        opts = {
          stream = true,
          tools = true,
          vision = false,
        },
        parameters = {
          stream = true,
          stream_options = { include_usage = true },
        },
        schema = {
          model = {
            order = 1,
            mapping = "parameters",
            type = "enum",
            desc = "要使用的模型 ID",
            default = "nvidia/nemotron-3-ultra-550b-a55b",
            choices = {
              "nvidia/nemotron-3-ultra-550b-a55b",
              "nvidia/nemotron-3-nano-30b-a3b",
              "meta/llama-3.1-70b-instruct",
              "meta/llama-3.1-8b-instruct",
              "microsoft/phi-3.5-mini-instruct",
              "mistralai/mistral-nemo-12b-instruct",
              "google/gemma-2-9b-it",
              "z-ai/glm-4.5b-chat",
            },
          },
          max_tokens = {
            mapping = "parameters",
            default = 16384,
          },
          temperature = {
            mapping = "parameters",
            default = 0.7,
          },
          top_p = {
            mapping = "parameters",
            default = 1.0,
          },
        },
      })
      
      -- 确保 env 变量在 headers 中正确替换（在请求前调用）
      -- 使用 setup handler（旧格式，兼容 openai_compatible 的 handlers 结构）
      local original_setup = adapter.handlers.setup
      adapter.handlers.setup = function(self)
        -- 调用原始 setup
        if original_setup then
          original_setup(self)
        end
        -- 确保 env 变量被替换到 headers
        local utils = require("codecompanion.adapters.utils")
        utils.get_env_vars(self)
        self.headers = utils.set_env_vars(self, self.headers)
        return true
      end
      
      return adapter
    end

    -- 快捷键映射
    local keymap = vim.keymap.set
    local opts_n = { noremap = true, silent = true }

    -- 主菜单
    keymap({ "n", "v" }, "<leader>aa", "<cmd>CodeCompanionActions<cr>", vim.tbl_extend("force", opts_n, { desc = "CodeCompanion 动作面板" }))
    keymap({ "n", "v" }, "<leader>ac", "<cmd>CodeCompanionChat Toggle<cr>", vim.tbl_extend("force", opts_n, { desc = "切换 CodeCompanion 聊天" }))
    keymap({ "n", "v" }, "<leader>ai", "<cmd>CodeCompanion<cr>", vim.tbl_extend("force", opts_n, { desc = "CodeCompanion 内联助手" }))

    -- 聊天相关
    keymap({ "n", "v" }, "<leader>an", "<cmd>CodeCompanionChat<cr>", vim.tbl_extend("force", opts_n, { desc = "新建 CodeCompanion 聊天" }))
    keymap({ "n", "v" }, "<leader>ad", "<cmd>CodeCompanionChat Add<cr>", vim.tbl_extend("force", opts_n, { desc = "将选中代码添加到聊天" }))

    -- 提示库
    keymap({ "n", "v" }, "<leader>ap", "<cmd>CodeCompanionPrompt<cr>", vim.tbl_extend("force", opts_n, { desc = "CodeCompanion 提示库" }))

    -- 可视模式下的快捷键
    keymap("v", "<leader>ae", ":'<,'>CodeCompanionChat Explain<cr>", vim.tbl_extend("force", opts_n, { desc = "解释选中代码" }))
    keymap("v", "<leader>ar", ":'<,'>CodeCompanionChat Review<cr>", vim.tbl_extend("force", opts_n, { desc = "代码审查" }))
    keymap("v", "<leader>at", ":'<,'>CodeCompanionChat Tests<cr>", vim.tbl_extend("force", opts_n, { desc = "生成测试" }))
    keymap("v", "<leader>af", ":'<,'>CodeCompanionChat Fix<cr>", vim.tbl_extend("force", opts_n, { desc = "修复代码" }))
    keymap("v", "<leader>ao", ":'<,'>CodeCompanionChat Optimize<cr>", vim.tbl_extend("force", opts_n, { desc = "优化代码" }))
  end,
}