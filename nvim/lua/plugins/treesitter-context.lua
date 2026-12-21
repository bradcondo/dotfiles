-- Pins the enclosing function / class / block header to the top of the window
-- when its definition has scrolled off screen.
return {
  "nvim-treesitter/nvim-treesitter-context",
  event = { "BufReadPost", "BufNewFile" },
  opts = {
    max_lines = 8, -- most lines the pinned header may take
    multiline_threshold = 8, -- show a signature that spans several lines in full
    mode = "cursor", -- follow the cursor, not the top of the window
    trim_scope = "outer", -- when over max_lines, drop the outermost scopes first
  },
}
