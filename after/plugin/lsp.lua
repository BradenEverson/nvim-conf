-- Native Neovim 0.11+ LSP setup (replaces lsp-zero)

local border = "rounded"

vim.opt.signcolumn = "yes"
vim.diagnostic.config({
  severity_sort = true,
  float = { border = border },
})

-- Completion capabilities for every server
vim.lsp.config("*", {
  capabilities = require("cmp_nvim_lsp").default_capabilities(),
})

-- Servers installed through :Mason are enabled automatically.
-- rust_analyzer is excluded because rustaceanvim manages it.
require("mason").setup()
require("mason-lspconfig").setup({
  -- ada: mason maps it to "ada_language_server", but lspconfig names it ada_ls (enabled below)
  automatic_enable = { exclude = { "rust_analyzer", "ada_language_server" } },
})

vim.lsp.config("zls", {})
vim.lsp.config("ada_ls", {})
vim.lsp.enable({ "zls", "ada_ls" })

-- Rust (rustaceanvim starts rust-analyzer itself)
vim.g.rustaceanvim = {
  server = {
    default_settings = {
      ["rust-analyzer"] = {
        check = {
          allTargets = false,
        },
      },
    },
  },
}

-- Keymaps for any buffer with an LSP attached
vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(ev)
    local bufnr = ev.buf
    local opts = { buffer = bufnr, remap = false }
    local map = vim.keymap.set

    -- Defaults that lsp-zero's "recommended" preset used to set
    map("n", "gd", vim.lsp.buf.definition, opts)
    map("n", "gD", vim.lsp.buf.declaration, opts)
    map("n", "gi", vim.lsp.buf.implementation, opts)
    map("n", "go", vim.lsp.buf.type_definition, opts)
    map("n", "gr", vim.lsp.buf.references, opts)
    map("n", "gs", function() vim.lsp.buf.signature_help({ border = border }) end, opts)
    map("n", "gl", vim.diagnostic.open_float, opts)
    map("n", "[d", function() vim.diagnostic.jump({ count = -1, float = true }) end, opts)
    map("n", "]d", function() vim.diagnostic.jump({ count = 1, float = true }) end, opts)
    map("n", "<F2>", vim.lsp.buf.rename, opts)
    map({ "n", "x" }, "<F3>", function() vim.lsp.buf.format({ async = true }) end, opts)
    map({ "n", "x" }, "<F4>", vim.lsp.buf.code_action, opts)

    -- Your mappings
    map("n", "K", function() vim.lsp.buf.hover({ border = border }) end, opts)
    map("n", "<leader>vws", vim.lsp.buf.workspace_symbol, opts)
    map("n", "<leader>vd", vim.diagnostic.open_float, opts)
    map("n", "<leader>p", function() vim.diagnostic.jump({ count = -1, float = true }) end, opts)
    map("n", "<leader>n", function() vim.diagnostic.jump({ count = 1, float = true }) end, opts)
    map("n", "<leader>vca", vim.lsp.buf.code_action, opts)
    map("n", "<leader>vrr", vim.lsp.buf.references, opts)
    map("n", "<leader>vrn", vim.lsp.buf.rename, opts)
    map("i", "<C-h>", function() vim.lsp.buf.signature_help({ border = border }) end, opts)

    -- Rust hover actions
    local client = vim.lsp.get_client_by_id(ev.data.client_id)
    if client and client.name == "rust-analyzer" then
      map("n", "<C-space>", function() vim.cmd.RustLsp({ "hover", "actions" }) end, opts)
    end
  end,
})

-- Completion (same mappings lsp-zero gave you, plus your overrides)
local cmp = require("cmp")
local luasnip = require("luasnip")
local cmp_select = { behavior = cmp.SelectBehavior.Select }

cmp.setup({
  snippet = {
    expand = function(args) luasnip.lsp_expand(args.body) end,
  },
  sources = {
    { name = "nvim_lsp" },
  },
  window = {
    documentation = { max_height = 15, max_width = 60 },
  },
  formatting = {
    fields = { "abbr", "menu", "kind" },
    format = function(entry, item)
      item.menu = entry.source.name == "nvim_lsp" and "[LSP]" or ("[" .. entry.source.name .. "]")
      return item
    end,
  },
  mapping = {
    ["<C-k>"] = cmp.mapping.select_prev_item(cmp_select),
    ["<C-j>"] = cmp.mapping.select_next_item(cmp_select),
    ["<C-y>"] = cmp.mapping.confirm({ select = true }),
    ["<C-Space>"] = cmp.mapping.complete(),
    ["<C-d>"] = cmp.mapping.scroll_docs(4),
    ["<C-u>"] = cmp.mapping.scroll_docs(-4),
    ["<Up>"] = cmp.mapping.select_prev_item(cmp_select),
    ["<Down>"] = cmp.mapping.select_next_item(cmp_select),
    ["<C-p>"] = cmp.mapping(function()
      if cmp.visible() then cmp.select_prev_item(cmp_select) else cmp.complete() end
    end),
    ["<C-n>"] = cmp.mapping(function()
      if cmp.visible() then cmp.select_next_item(cmp_select) else cmp.complete() end
    end),
    ["<C-e>"] = cmp.mapping(function()
      if cmp.visible() then cmp.abort() else cmp.complete() end
    end),
    ["<Tab>"] = cmp.mapping(function(fallback)
      local col = vim.fn.col(".") - 1
      if cmp.visible() then
        cmp.select_next_item(cmp_select)
      elseif col == 0 or vim.fn.getline("."):sub(col, col):match("%s") then
        fallback()
      else
        cmp.complete()
      end
    end, { "i", "s" }),
    ["<S-Tab>"] = cmp.mapping(function(fallback)
      if cmp.visible() then cmp.select_prev_item(cmp_select) else fallback() end
    end, { "i", "s" }),
    ["<C-f>"] = cmp.mapping(function(fallback)
      if luasnip.jumpable(1) then luasnip.jump(1) else fallback() end
    end, { "i", "s" }),
    ["<C-b>"] = cmp.mapping(function(fallback)
      if luasnip.jumpable(-1) then luasnip.jump(-1) else fallback() end
    end, { "i", "s" }),
  },
})
