local plugins = vim.fn.stdpath("data") .. "/site/pack/core/opt"

return {
  settings = {
    Lua = {
      runtime = {
        version = "LuaJIT",
        path = { "lua/?.lua", "lua/?/init.lua" },
      },
      workspace = {
        checkThirdParty = false,
        library = {
          vim.env.VIMRUNTIME,
          "${3rd}/luv/library",
          plugins .. "/snacks.nvim",
          plugins .. "/mini.nvim",
        },
      },
    },
  },
}
