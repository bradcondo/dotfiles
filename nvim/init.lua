-- Core options
require("core.options")

-- Leader must be set before lazy.nvim loads plugins
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Plugins (lua/plugins/*.lua)
require("config.lazy")

-- Keymaps
require("core.keymaps")
