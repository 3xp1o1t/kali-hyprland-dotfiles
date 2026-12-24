local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable", -- latest stable release
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({ { import = "shellvik.plugins" }, { import = "shellvik.plugins.lsp" } }, {
  checker = {
    enabled = true,
    notify = false,
  },
  change_detection = {
    notify = false,
  },
  performance = {
    rtp = {
      -- lazy reinicia el runtimepath y dejaba fuera /usr/lib/nvim, donde Debian/Kali
      -- instala los parsers de treesitter (sin ellos, abrir un .md daba error)
      paths = { "/usr/lib/nvim" },
    },
  },
})
