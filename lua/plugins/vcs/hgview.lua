return {
  name = "hgview",
  dir = vim.fn.stdpath("config"),
  lazy = true,
  keys = {
    {
      "<leader>hv",
      function()
        require("hgview").open()
      end,
      desc = "Mercurial view (hgview)",
    },
  },
}
