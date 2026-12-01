return{
  "nvim-lualine/lualine.nvim",
  config = function()
    require('lualine').setup({
      options = {
        theme = 'auto',
        disabled_filetypes = {
          -- lazyhg draws its own winbar titles instead of a statusline.
          statusline = { 'lazyhg-files', 'lazyhg-log', 'lazyhg-diff' },
        },
      }
    })
  end
}
