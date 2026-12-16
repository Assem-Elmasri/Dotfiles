local autocmd = vim.api.nvim_create_autocmd
local function group(name)
  return vim.api.nvim_create_augroup("user_" .. name, { clear = true })
end

-- Briefly highlight yanked text so you see what you copied
autocmd("TextYankPost", {
  group = group("highlight_yank"),
  callback = function()
    vim.highlight.on_yank({ higroup = "IncSearch", timeout = 150 })
  end,
})

-- Restore cursor to where you left it in each file
autocmd("BufReadPost", {
  group = group("restore_cursor"),
  callback = function(args)
    local mark = vim.api.nvim_buf_get_mark(args.buf, '"')
    local lines = vim.api.nvim_buf_line_count(args.buf)
    if mark[1] > 0 and mark[1] <= lines then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

-- Close help, quickfix, man pages etc. with plain q
autocmd("FileType", {
  group = group("close_with_q"),
  pattern = { "help", "qf", "man", "checkhealth", "lspinfo" },
  callback = function(args)
    vim.bo[args.buf].buflisted = false
    vim.keymap.set("n", "q", "<cmd>close<CR>",
    { buffer = args.buf, silent = true, desc = "Close window" })
  end,
})

-- Keep splits equal when the terminal window is resized
autocmd("VimResized", {
  group = group("resize_splits"),
  callback = function()
    local tab = vim.fn.tabpagenr()
    vim.cmd("tabdo wincmd =")
    vim.cmd("tabnext " .. tab)
  end,
})

-- Wrap and spell-check prose filetypes
autocmd("FileType", {
  group = group("prose"),
  pattern = { "markdown", "text", "gitcommit" },
  callback = function()
    vim.opt_local.wrap = true
    vim.opt_local.spell = true
    vim.opt_local.spelllang = { "en", "ar" } -- English + Arabic
  end,
})

-- Create parent directories automatically when saving a new file path
autocmd("BufWritePre", {
  group = group("auto_mkdir"),
  callback = function(args)
  if args.match:match("^%w%w+://") then return end -- skip URLs
  local dir = vim.fn.fnamemodify(args.match, ":p:h")
  vim.fn.mkdir(dir, "p")
  end,
})
