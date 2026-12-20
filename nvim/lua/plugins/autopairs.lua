return {
  {
    "windwp/nvim-autopairs", -- Autoclose non-tags
    event = "InsertEnter",
    opts = {
      map_cr = false, -- <CR> is mapped below instead
      check_ts = true, -- enable treesitter
      ts_config = {
        lua = { "string" }, -- don't add pairs in lua string treesitter nodes
        javascript = { "template_string" }, -- don't add pairs in javscript template_string treesitter nodes
        java = false, -- don't check treesitter on java
      },
    },
    config = function(_, opts)
      local autopairs = require("nvim-autopairs")
      autopairs.setup(opts)

      -- Global <CR>: accept the completion if blink's menu is open, otherwise
      -- autopairs' newline. blink normally handles <CR> with a buffer-local
      -- mapping; this is the safety net for buffers where that mapping is missing.
      vim.keymap.set("i", "<CR>", function()
        local ok, blink = pcall(require, "blink.cmp")
        if ok and blink.is_visible() and blink.select_and_accept() then
          return ""
        end
        return autopairs.autopairs_cr()
      end, { expr = true, replace_keycodes = false, desc = "Accept completion or newline" })
    end,
  },
}
