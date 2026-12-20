-- Claude Code inside Neovim. All keys live under <leader>c ("c" for Claude);
-- <leader>ca remains LSP code actions.
return {
  {
    "coder/claudecode.nvim",
    dependencies = { "folke/snacks.nvim" },
    init = function()
      -- In the Claude pane keys go to Claude, so window navigation needs its own
      -- mapping there. Only <C-h> is taken: Claude uses <C-j> (new line),
      -- <C-k> (delete to end of line) and <C-l> (redraw) itself.
      vim.api.nvim_create_autocmd("FileType", {
        pattern = "claudecode",
        callback = function(args)
          vim.keymap.set("t", "<C-h>", "<C-\\><C-n><Cmd>TmuxNavigateLeft<CR>", {
            buffer = args.buf,
            desc = "Leave Claude and move to the window on the left",
          })
        end,
      })
    end,
    opts = {
      terminal = {
        -- Claude runs in a split inside Neovim. "auto" would instead open a
        -- separate Ghostty pane when Neovim is not inside tmux.
        provider = "snacks",
        split_side = "right",
        split_width_percentage = 0.35,
      },
    },
    keys = {
      { "<leader>cc", "<cmd>ClaudeCode<cr>", desc = "Claude: toggle" },
      { "<leader>cf", "<cmd>ClaudeCodeFocus<cr>", desc = "Claude: focus" },
      { "<leader>cr", "<cmd>ClaudeCode --resume<cr>", desc = "Claude: resume a session" },
      { "<leader>cC", "<cmd>ClaudeCode --continue<cr>", desc = "Claude: continue last session" },
      { "<leader>cm", "<cmd>ClaudeCodeSelectModel<cr>", desc = "Claude: select model" },
      { "<leader>cb", "<cmd>ClaudeCodeAdd %<cr>", desc = "Claude: add current buffer" },
      { "<leader>cs", "<cmd>ClaudeCodeSend<cr>", mode = "v", desc = "Claude: send selection" },
      {
        "<leader>cs",
        "<cmd>ClaudeCodeTreeAdd<cr>",
        desc = "Claude: add file from tree",
        ft = { "NvimTree" },
      },
      { "<leader>cy", "<cmd>ClaudeCodeDiffAccept<cr>", desc = "Claude: accept diff" },
      { "<leader>cn", "<cmd>ClaudeCodeDiffDeny<cr>", desc = "Claude: reject diff" },
    },
  },
}
