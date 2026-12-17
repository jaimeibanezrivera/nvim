return {
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    config = function()
      local languages = {
        "python", "lua", "vim", "vimdoc", "query", "c", "cpp", "rust", "toml", "markdown", "markdown_inline", "html", "latex", "yaml",
      }

      -- Only touch the installer when a parser is missing (a fresh machine).
      -- It needs the tree-sitter CLI, which lua/bootstrap installs through Mason,
      -- so wait for that if it isn't there yet.
      local function install_missing()
        if vim.fn.executable("tree-sitter") == 0 then
          return false
        end
        local have = {}
        for _, lang in ipairs(require("nvim-treesitter.config").get_installed("parsers")) do
          have[lang] = true
        end
        local todo = vim.tbl_filter(function(lang)
          return not have[lang]
        end, languages)
        if #todo > 0 then
          require("nvim-treesitter").install(todo)
        end
        return true
      end

      if not install_missing() then
        vim.api.nvim_create_autocmd("User", {
          group = vim.api.nvim_create_augroup("treesitter-wait-for-cli", { clear = true }),
          pattern = "BootstrapToolsReady",
          once = true,
          callback = install_missing,
        })
      end

      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("treesitter-start", { clear = true }),
        callback = function(ev)
          pcall(vim.treesitter.start, ev.buf)
        end,
      })
    end,
  },
}
