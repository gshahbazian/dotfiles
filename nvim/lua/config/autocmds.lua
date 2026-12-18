local backdrop = require("utils.backdrop")

-- highlight on yank
vim.api.nvim_create_autocmd("TextYankPost", {
  callback = function()
    vim.hl.hl_op()
  end,
})

-- autocomplete in the command line and search
vim.api.nvim_create_autocmd("CmdlineChanged", {
  pattern = { ":", "/", "?" },
  callback = function()
    vim.fn.wildtrigger()
  end,
})

-- no insert autocomplete in picker prompts
vim.api.nvim_create_autocmd("FileType", {
  pattern = { "snacks_picker_input", "fff_input" },
  callback = function()
    vim.opt_local.autocomplete = false
  end,
})

-- go to last loc when opening a buffer
vim.api.nvim_create_autocmd("BufReadPost", {
  callback = function(event)
    local exclude = { "gitcommit" }
    local buf = event.buf
    if vim.tbl_contains(exclude, vim.bo[buf].filetype) or vim.b[buf].pack_last_loc then
      return
    end
    vim.b[buf].pack_last_loc = true
    local mark = vim.api.nvim_buf_get_mark(buf, '"')
    local lcount = vim.api.nvim_buf_line_count(buf)
    if mark[1] > 0 and mark[1] <= lcount then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

-- close some filetypes with <q>
vim.api.nvim_create_autocmd("FileType", {
  pattern = {
    "checkhealth",
    "gitsigns-blame",
    "help",
    "qf",
    "nvim-pack",
  },
  callback = function(event)
    vim.bo[event.buf].buflisted = false
    vim.opt_local.relativenumber = false
    vim.schedule(function()
      vim.keymap.set("n", "q", function()
        vim.cmd("close")
        pcall(vim.api.nvim_buf_delete, event.buf, { force = true })
      end, { buffer = event.buf, silent = true, desc = "Quit buffer" })
    end)
  end,
})

-- wrap and no autocomplete in text filetypes
vim.api.nvim_create_autocmd("FileType", {
  pattern = { "text", "gitcommit", "markdown" },
  callback = function()
    vim.opt_local.wrap = true
    vim.opt_local.autocomplete = false
  end,
})

-- backdrop behind mini.files
vim.api.nvim_create_autocmd("User", {
  pattern = "MiniFilesExplorerOpen",
  callback = function()
    backdrop.open()
  end,
})
vim.api.nvim_create_autocmd("User", {
  pattern = "MiniFilesExplorerClose",
  callback = function()
    backdrop.close()
  end,
})

-- backdrop behind fff.nvim
vim.api.nvim_create_autocmd("FileType", {
  pattern = "fff_input",
  callback = function(event)
    backdrop.open({ zindex = 50 })

    vim.api.nvim_create_autocmd("BufWipeout", {
      buffer = event.buf,
      once = true,
      callback = function()
        backdrop.close()
      end,
    })
  end,
})
