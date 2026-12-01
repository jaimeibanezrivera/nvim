return{
  "nvim-lualine/lualine.nvim",
  config = function()
    require('lualine').setup({
      options = {
        theme = 'auto',
        disabled_filetypes = {
          -- hgview draws its own winbar titles instead of a statusline.
          statusline = { 'hgview-files', 'hgview-log', 'hgview-diff' },
        },
      }
    })
  end
}
