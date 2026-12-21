vim.g.mapleader = " "
vim.g.maplocalleader = " "

vim.keymap.set({ "n", "x" }, "<Space>", "<Nop>", {
  silent = true,
  desc = "Leader",
})

vim.g.have_nerd_font = true
vim.opt.termguicolors = true

vim.opt.number = true
vim.opt.relativenumber = true

vim.opt.mouse = "a"

vim.opt.showmode = false

vim.opt.clipboard = "unnamedplus"
vim.opt.report = 0 -- Show feedback even for single-line yanks.

vim.opt.breakindent = true

vim.opt.undofile = true

vim.opt.ignorecase = true
vim.opt.smartcase = true

vim.opt.signcolumn = "yes"

vim.opt.updatetime = 250
vim.opt.timeout = true
vim.opt.timeoutlen = 500

vim.opt.splitright = true
vim.opt.splitbelow = true

vim.opt.scrolloff = 10

vim.opt.wrap = true

vim.opt.cmdheight = 0

-- Rounded border on all floating windows (LSP hover, signature, diagnostics, etc).
vim.opt.winborder = "rounded"

vim.api.nvim_create_autocmd("VimResized", {
  pattern = "*",
  command = "wincmd =",
})

-- Global keymaps
vim.keymap.set("n", "<leader>E", "<cmd>Explore<CR>", { desc = "Open netrw (backup)" })

-- Zen mode: hide warnings, only show errors.
local saved_diagnostics
vim.keymap.set("n", "<leader>z", function()
  if saved_diagnostics then
    vim.diagnostic.config(saved_diagnostics)
    saved_diagnostics = nil
  else
    local current = vim.diagnostic.config()
    saved_diagnostics = { virtual_text = current.virtual_text, underline = current.underline }
    vim.diagnostic.config({
      virtual_text = { severity = { min = vim.diagnostic.severity.ERROR } },
      underline = { severity = { min = vim.diagnostic.severity.ERROR } },
    })
  end
end, { desc = "Toggle zen mode" })
