return{
  "nvim-lualine/lualine.nvim",
  config = function()
    require('lualine').setup({
      options = {
        theme = 'auto',
        disabled_filetypes = {
          -- hgdiff draws its own winbar titles instead of a statusline.
          statusline = { 'hgdiff-files', 'hgdiff-log', 'hgdiff-diff', 'hgdiff-message' },
        },
      }
    })
  end
}
