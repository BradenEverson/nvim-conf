-- nvim-treesitter (main branch). Highlighting itself is built into Neovim;
-- this plugin installs parsers and queries.
local ts = require("nvim-treesitter")

-- Always-installed parsers (no-op if already installed)
ts.install({ "c", "lua", "vim", "vimdoc", "query", "rust", "python" })

-- Start highlighting on every filetype that has a parser, installing
-- missing parsers automatically (same as the old auto_install = true).
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("bradeneverson_treesitter", { clear = true }),
  callback = function(args)
    local buf = args.buf
    local lang = vim.treesitter.language.get_lang(args.match)
    if not lang then return end

    if vim.treesitter.language.add(lang) then
      pcall(vim.treesitter.start, buf, lang)
    elseif vim.tbl_contains(ts.get_available(), lang) then
      ts.install(lang):await(function()
        vim.schedule(function()
          if vim.api.nvim_buf_is_valid(buf) then
            pcall(vim.treesitter.start, buf, lang)
          end
        end)
      end)
    end
  end,
})
