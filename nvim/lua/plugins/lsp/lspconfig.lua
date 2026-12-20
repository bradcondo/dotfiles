-- LSP using Neovim's built-in vim.lsp.config / vim.lsp.enable.
-- nvim-lspconfig only supplies the default server definitions.
return {
  {
    "neovim/nvim-lspconfig",
    event = { "BufReadPre", "BufNewFile" },
    dependencies = {
      "mason-org/mason.nvim",
      "mason-org/mason-lspconfig.nvim",
      { "j-hui/fidget.nvim", opts = {} },
      { "antosha417/nvim-lsp-file-operations", config = true },
      "keith/swift.vim",
    },
    config = function()
      local keymap = vim.keymap -- for conciseness

      vim.api.nvim_create_autocmd("LspAttach", {
        group = vim.api.nvim_create_augroup("UserLspConfig", {}),
        callback = function(ev)
          -- Buffer local mappings.
          local opts = { buffer = ev.buf, silent = true }

          opts.desc = "Show LSP references"
          keymap.set("n", "gR", "<cmd>Telescope lsp_references<CR>", opts)

          opts.desc = "Go to declaration"
          keymap.set("n", "gD", vim.lsp.buf.declaration, opts)

          opts.desc = "Show LSP definitions"
          keymap.set("n", "gd", "<cmd>Telescope lsp_definitions<CR>", opts)

          opts.desc = "Show LSP implementations"
          keymap.set("n", "gi", "<cmd>Telescope lsp_implementations<CR>", opts)

          opts.desc = "Show LSP type definitions"
          keymap.set("n", "gt", "<cmd>Telescope lsp_type_definitions<CR>", opts)

          opts.desc = "See available code actions"
          keymap.set({ "n", "v" }, "<leader>ca", vim.lsp.buf.code_action, opts)

          opts.desc = "Smart rename"
          keymap.set("n", "<leader>rn", vim.lsp.buf.rename, opts)

          opts.desc = "Show buffer diagnostics"
          keymap.set("n", "<leader>D", "<cmd>Telescope diagnostics bufnr=0<CR>", opts)

          opts.desc = "Show line diagnostics"
          keymap.set("n", "<leader>d", vim.diagnostic.open_float, opts)

          opts.desc = "Go to previous diagnostic"
          keymap.set("n", "[d", function()
            vim.diagnostic.jump({ count = -1 })
          end, opts)

          opts.desc = "Go to next diagnostic"
          keymap.set("n", "]d", function()
            vim.diagnostic.jump({ count = 1 })
          end, opts)

          opts.desc = "Show documentation for what is under cursor"
          keymap.set("n", "K", vim.lsp.buf.hover, opts)

          opts.desc = "Restart LSP"
          keymap.set("n", "<leader>rs", "<cmd>lsp restart<CR>", opts)
        end,
      })

      vim.diagnostic.config({
        virtual_text = { prefix = "●" },
        update_in_insert = false,
        signs = {
          text = {
            [vim.diagnostic.severity.ERROR] = "\u{f057}",
            [vim.diagnostic.severity.WARN] = "\u{f071}",
            [vim.diagnostic.severity.HINT] = "\u{f0820}",
            [vim.diagnostic.severity.INFO] = "\u{f05a}",
          },
        },
      })

      -- Swift: sourcekit ships with Xcode, so it is not managed by Mason
      vim.lsp.enable("sourcekit")

      -- TypeScript and JavaScript: vtsls wraps the same language service VS Code
      -- uses, so refactors, import handling and project settings match it.
      local ts_settings = {
        updateImportsOnFileMove = { enabled = "always" },
        suggest = { completeFunctionCalls = true },
        inlayHints = {
          parameterNames = { enabled = "literals" },
          parameterTypes = { enabled = true },
          variableTypes = { enabled = false },
          propertyDeclarationTypes = { enabled = true },
          functionLikeReturnTypes = { enabled = true },
          enumMemberValues = { enabled = true },
        },
      }
      vim.lsp.config("vtsls", {
        settings = {
          vtsls = {
            autoUseWorkspaceTsdk = true, -- use the project's own TypeScript version
            experimental = { completion = { enableServerSideFuzzyMatch = true } },
          },
          typescript = ts_settings,
          javascript = ts_settings,
        },
      })

      -- Extra TypeScript commands (no keys assigned)
      local function ts_action(kind)
        return function()
          vim.lsp.buf.code_action({ context = { only = { kind }, diagnostics = {} }, apply = true })
        end
      end
      vim.api.nvim_create_user_command("TSAddMissingImports", ts_action("source.addMissingImports.ts"), {})
      vim.api.nvim_create_user_command("TSFixAll", ts_action("source.fixAll.ts"), {})
      vim.api.nvim_create_user_command("TSRemoveUnusedImports", ts_action("source.removeUnusedImports.ts"), {})
      vim.api.nvim_create_user_command("InlayHintsToggle", function()
        vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled())
      end, { desc = "Toggle inline type hints" })

      -- Every server installed through Mason is enabled automatically, except
      -- graphql (off as before) and ts_ls (replaced by vtsls).
      require("mason-lspconfig").setup({
        ensure_installed = {
          "cssls",
          "html",
          "lua_ls",
          "prismals",
          "tailwindcss",
          "vtsls",
          "elixirls",
          "graphql",
        },
        automatic_enable = { exclude = { "graphql", "ts_ls" } },
      })
    end,
  },
  {
    "folke/lazydev.nvim", -- Neovim API completion when editing this config
    ft = "lua",
    opts = {},
  },
}
