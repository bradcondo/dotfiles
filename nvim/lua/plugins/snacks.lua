-- Small UI pieces: input/select popups, notifications, and the terminal
-- that claudecode.nvim runs Claude Code in.
return {
  {
    "folke/snacks.nvim",
    priority = 1000,
    lazy = false,
    ---@type snacks.Config
    opts = {
      bigfile = { enabled = true },
      quickfile = { enabled = true },
      input = { enabled = true },
      notifier = { enabled = true },
      picker = { enabled = true, ui_select = true }, -- used for code actions and other pick lists
    },
  },
}
