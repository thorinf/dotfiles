-- Install extra parsers explicitly with :InstallParsers, never during file open.
local extra = { "bash", "cpp", "cuda", "json", "python", "toml", "yaml" }
local supported = vim.list_extend({ "lua", "vim", "vimdoc", "query", "c", "markdown", "markdown_inline", "sh" }, extra)
vim.treesitter.language.register("bash", "sh")

vim.api.nvim_create_user_command("InstallParsers", function()
  require("nvim-treesitter").install(extra):wait(300000)
  for _, lang in ipairs(extra) do
    assert(vim.treesitter.language.add(lang), "Missing parser for " .. lang)
    assert(vim.treesitter.query.get(lang, "highlights"), "Missing highlight queries for " .. lang)
  end
end, { desc = "Install and verify configured Tree-sitter parsers" })

vim.api.nvim_create_autocmd("FileType", {
  pattern = supported,
  callback = function(args)
    pcall(vim.treesitter.start, args.buf)
  end,
})
