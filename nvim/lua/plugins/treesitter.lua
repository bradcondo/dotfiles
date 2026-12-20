-- nvim-treesitter's rewritten `main` branch: it only installs parsers and
-- queries; highlighting and indent are switched on per buffer below.
local ensure_installed = {
  "bash", "c", "css", "dockerfile", "elixir", "heex", "html", "http", "javascript",
  "jq", "json", "lua", "markdown", "markdown_inline", "python", "scss", "sql",
  "swift", "tsx", "typescript", "vim", "vimdoc", "yaml",
}

return {
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    config = function()
      local ts = require("nvim-treesitter")
      ts.install(ensure_installed)

      local function start(buf, lang)
        if vim.api.nvim_buf_is_valid(buf) and pcall(vim.treesitter.start, buf, lang) then
          vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        end
      end

      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("UserTreesitter", { clear = true }),
        callback = function(ev)
          local lang = vim.treesitter.language.get_lang(ev.match)
          if not lang then
            return
          end
          if vim.tbl_contains(ts.get_installed(), lang) then
            start(ev.buf, lang)
          elseif vim.tbl_contains(ts.get_available(), lang) then
            -- install parsers for new languages the first time they are opened
            ts.install(lang):await(function()
              vim.schedule(function()
                start(ev.buf, lang)
              end)
            end)
          end
        end,
      })
    end,
  },
}
