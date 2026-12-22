return {
  {
    "LmanTW/themify.nvim",
    lazy = false,
    priority = 999,
    config = function()
      require("themify").setup({

        -- 暗色系
        "catppuccin/nvim",
        "rebelot/kanagawa.nvim",
        "folke/tokyonight.nvim",
        "EdenEast/nightfox.nvim",
        "AlexvZyl/nordic.nvim",
        "Mofiqul/dracula.nvim",
        "Mofiqul/vscode.nvim",
        "marko-cerovac/material.nvim",
        "sainnhe/sonokai",
        "sainnhe/everforest",
        "sainnhe/gruvbox-material",
        "craftzdog/solarized-osaka.nvim",
        "loctvl842/monokai-pro.nvim",
        "tanvirtin/monokai.nvim",
        "ramojus/mellifluous.nvim",
        "ribru17/bamboo.nvim",
        "scottmckendry/cyberdream.nvim",
        "dasupradyumna/midnight.nvim",
        "slugbyte/lackluster.nvim",
        "olivercederborg/poimandres.nvim",
        "miikanissi/modus-themes.nvim",
        "sainnhe/edge",
        "diegoulloao/neofusion.nvim",
        "cpea2506/one_monokai.nvim",
        "eldritch-theme/eldritch.nvim",
        "savq/melange-nvim",
        "luisiacc/gruvbox-baby",
        "yorik1984/newpaper.nvim",
        "mcchrish/zenbones.nvim",
        "0xstepit/flow.nvim",
        "navarasu/onedark.nvim",
        "gbprod/nord.nvim",
        "oxfist/night-owl.nvim",
        "polirritmico/monokai-nightasty.nvim",
        "NLKNguyen/papercolor-theme",

        -- 高对比
        "ellisonleao/gruvbox.nvim",
        "olimorris/onedarkpro.nvim",

        -- 粉色系
        "rose-pine/neovim",
        "avoonix/pink-as-fox.nvim",
        "sponkurtus2/angelic.nvim",
        "daltonmenezes/aura-theme",
        "uhs-robert/oasis.nvim",
        "anAcc22/sakura.nvim", -- 低对比樱花粉（依赖 rktjmp/lush.nvim）
        "AmberLehmann/candyland.nvim", -- 粉 + 蓝可爱风
        "marekh19/meowsoot.nvim", -- 粉 / 青 / 薰衣草
        "b0o/lavi", -- 柔和甜美的粉紫
        "ankushbhagats/pastel.nvim", -- 粉彩系列（含多种粉色变体）
        "cryptomilk/nightcity.nvim", -- 赛博朋克粉 / 青
        "oonamo/ef-themes.nvim", -- 含 ef-sakura / ef-rose / ef-pink 等
        "hardhackerlabs/theme-vim", -- 粉紫霓虹（HardHacker）
        "egerhether/heatherfield.nvim", -- 石楠花粉紫，色弱友好

        activity = {
          enabled = true,
        },

        livePreview = true,
      })
    end,
  },

  -- themify 是自行 git clone 主题仓库，不会安装依赖；
  -- 这里显式提供 sakura.nvim 所需的 lush.nvim
  {
    "rktjmp/lush.nvim",
    lazy = false,
  },
}
