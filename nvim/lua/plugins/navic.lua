return {
  "SmiteshP/nvim-navic",
  dependencies = "neovim/nvim-lspconfig",
  opts = {
    lsp = {
      auto_attach = true,
      preference = {
        vtsls = 1,
        graphql = 2,
      },
    },
  },
}
