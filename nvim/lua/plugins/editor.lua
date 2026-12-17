require("which-key").setup({
  preset = "helix",
  icons = {
    mappings = false,
  },
  win = {
    border = "single",
  },
  spec = {
    {
      mode = { "n", "x" },
      { "<leader>c", group = "code" },
      { "<leader>r", group = "lsp pickers" },
      { "<leader>f", group = "file" },
      { "<leader>g", group = "git" },
      { "<leader>j", group = "util" },
      { "<leader>l", group = "vim.pack" },
      { "<leader>q", group = "quit/session" },
      { "<leader>s", group = "search" },
      { "<leader>t", group = "toggle" },
      { "[", group = "prev" },
      { "]", group = "next" },
      { "g", group = "goto" },
      { "gr", group = "lsp" },
      { "z", group = "fold" },
      {
        "<leader>b",
        group = "buffer",
        expand = function()
          return require("which-key.extras").expand.buf()
        end,
      },
      {
        "<leader>w",
        group = "windows",
        proxy = "<c-w>",
        expand = function()
          return require("which-key.extras").expand.win()
        end,
      },

      -- rm jank
      { "<leader>y", hidden = true },
    },
  },
})

require("mini.files").setup({
  content = {
    filter = function(fs_entry)
      return not vim.tbl_contains({
        ".git",
        "node_modules",
        "vendor",
        "dist",
        "out",
        ".DS_Store",
        ".next",
      }, fs_entry.name)
    end,
  },
  mappings = {
    go_in = "L",
    go_in_plus = "l",
  },
  windows = {
    preview = true,
  },
})

vim.api.nvim_create_autocmd("User", {
  pattern = "MiniFilesBufferCreate",
  callback = function(event)
    vim.keymap.set("n", "<Esc>", MiniFiles.close, {
      buffer = event.data.buf_id,
      silent = true,
      desc = "Close mini.files",
    })
  end,
})

vim.api.nvim_create_autocmd("User", {
  pattern = "MiniFilesWindowUpdate",
  callback = function(event)
    vim.wo[event.data.win_id].scrolloff = 0
  end,
})

vim.api.nvim_create_autocmd("User", {
  pattern = "MiniFilesExplorerOpen",
  callback = function()
    MiniFiles.set_bookmark("w", vim.fn.getcwd, { desc = "Working directory" })
  end,
})

require("gitsigns").setup({
  signs = {
    add = { text = "▎" },
    change = { text = "▎" },
    delete = { text = "" },
    topdelete = { text = "" },
    changedelete = { text = "▎" },
    untracked = { text = "▎" },
  },
  signs_staged = {
    add = { text = "▎" },
    change = { text = "▎" },
    delete = { text = "" },
    topdelete = { text = "" },
    changedelete = { text = "▎" },
  },
  current_line_blame = true,
  current_line_blame_opts = {
    virt_text_pos = "right_align",
  },
  on_attach = function(buffer)
    local gs = package.loaded.gitsigns

    local function map(mode, l, r, desc)
      vim.keymap.set(mode, l, r, { buffer = buffer, desc = desc, silent = true })
    end

    map("n", "]h", function()
      if vim.wo.diff then
        return vim.cmd.normal({ "]c", bang = true })
      end
      gs.nav_hunk("next")
    end, "Next Hunk")
    map("n", "[h", function()
      if vim.wo.diff then
        return vim.cmd.normal({ "[c", bang = true })
      end
      gs.nav_hunk("prev")
    end, "Prev Hunk")
    map("n", "]H", function()
      gs.nav_hunk("last")
    end, "Last Hunk")
    map("n", "[H", function()
      gs.nav_hunk("first")
    end, "First Hunk")
    map({ "n", "x" }, "<leader>gr", ":Gitsigns reset_hunk<CR>", "Reset Hunk")
    map("n", "<leader>gR", gs.reset_buffer, "Reset Buffer")
    map("n", "<leader>gp", gs.preview_hunk, "Preview Hunk")
    map("n", "<leader>gb", function()
      gs.blame_line({ full = true })
    end, "Blame Line")
    map("n", "<leader>gB", function()
      gs.blame()
    end, "Blame Buffer")
    map("n", "<leader>gd", gs.diffthis, "Diff This")
    map("n", "<leader>gD", function()
      gs.diffthis("~")
    end, "Diff This ~")
    map({ "o", "x" }, "ih", ":<C-U>Gitsigns select_hunk<CR>", "GitSigns Select Hunk")
  end,
})

require("persistence").setup()

local hi = require("mini.hipatterns")
local hi_words = MiniExtra.gen_highlighter.words
local colors = require("mini.colors")

local function oklch_to_hex(match)
  local l, c, h = match:match("oklch%(%s*([%d%.]+%%?)%s+([%d%.]+%%?)%s+([%d%.]+)")
  if not l then
    return nil
  end

  local function scale(x, pct, num)
    local n = tonumber((x:gsub("%%$", "")))
    return x:sub(-1) == "%" and n * pct or n * num
  end

  return colors.convert({
    l = scale(l, 1, 100),
    c = scale(c, 0.4, 100),
    h = tonumber(h),
  }, "hex", { adjust_lightness = false, gamut_clip = "chroma" })
end

hi.setup({
  highlighters = {
    -- Highlight standalone 'FIXME', 'HACK', 'TODO', 'NOTE'
    fixme = hi_words({ "FIXME" }, "MiniHipatternsFixme"),
    hack = hi_words({ "HACK" }, "MiniHipatternsHack"),
    todo = hi_words({ "TODO" }, "MiniHipatternsTodo"),
    note = hi_words({ "NOTE" }, "MiniHipatternsNote"),

    hex_color = hi.gen_highlighter.hex_color(),

    oklch_color = {
      pattern = "oklch%([^)]+%)",
      group = function(_, match)
        local hex = oklch_to_hex(match)
        if type(hex) ~= "string" then
          return nil
        end
        return hi.compute_hex_color_group(hex, "bg")
      end,
    },
  },
})

-- fix fff preview highlighting the matches
local function fff_preview_hl()
  vim.api.nvim_set_hl(0, "FFFPreviewMatchLine", {})
end
fff_preview_hl()
vim.api.nvim_create_autocmd("ColorScheme", { callback = fff_preview_hl })

require("fff").setup({
  layout = { prompt_position = "top" },
  prompt = "> ",
  prompt_vim_mode = true,
  hl = {
    winhl = {
      preview = "Normal:NormalFloat,FloatBorder:FloatBorder,FloatTitle:Title,CursorLine:FFFPreviewMatchLine",
    },
  },
})
