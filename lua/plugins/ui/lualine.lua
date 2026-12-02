return{
  "nvim-lualine/lualine.nvim",
  config = function()
    require('lualine').setup({
      options = {
        theme = 'auto',
        disabled_filetypes = {
          -- hg-diff draws its own winbar titles instead of a statusline.
          statusline = { 'hg-diff-files', 'hg-diff-log', 'hg-diff-diff', 'hg-diff-message' },
        },
      }
    })
  end
}
